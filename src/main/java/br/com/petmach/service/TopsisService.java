package br.com.petmach.service;

import br.com.petmach.model.PerfilPreferencia;
import br.com.petmach.model.Pet;
import br.com.petmach.model.PetRanqueado;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

/**
 * Implementação do método multicritério TOPSIS
 * (Technique for Order of Preference by Similarity to Ideal Solution)
 * para ranqueamento de pets compatíveis com o perfil do adotante.
 */
public class TopsisService {

    private static final int NUM_CRITERIOS = 6;
    // true = Critério de Benefício (CB); false = Critério de Custo (CC)
    // Ordem: [0] Porte, [1] Energia, [2] Sociabilidade, [3] Independência, [4] Custo, [5] Saúde
    private static final boolean[] CRITERIO_BENEFICIO = {
        true, true, true, true, false, true
    };

    /**
     * Filtra os pets compatíveis com as restrições do adotante e retorna
     * o ranking ordenado pelo coeficiente de proximidade relativa (Ci).
     */
    public List<PetRanqueado> ranquear(List<Pet> candidatos, PerfilPreferencia perfil) {
        if (candidatos == null || candidatos.isEmpty() || perfil == null) {
            return List.of();
        }

        List<Pet> elegiveis = filtrarElegiveis(candidatos, perfil);
        if (elegiveis.isEmpty()) {
            return List.of();
        }

        int m = elegiveis.size();
        double[][] matriz = montarMatrizDecisao(elegiveis, perfil);
        double[][] normalizada = normalizarVetorial(matriz, m);
        double[][] ponderada = ponderarMatriz(normalizada, perfil.getVetorPesosNormalizado(), m);

        double[] idealPositivo = calcularIdealPositivo(ponderada, m);
        double[] idealNegativo = calcularIdealNegativo(ponderada, m);

        List<PetRanqueado> resultado = new ArrayList<>(m);
        for (int i = 0; i < m; i++) {
            double sPos = distanciaEuclidiana(ponderada[i], idealPositivo);
            double sNeg = distanciaEuclidiana(ponderada[i], idealNegativo);
            double soma = sPos + sNeg;
            double ci = (soma == 0.0) ? 1.0 : (sNeg / soma);

            resultado.add(new PetRanqueado(elegiveis.get(i), sPos, sNeg, ci));
        }

        resultado.sort(
            Comparator.comparingDouble(PetRanqueado::getProximidadeRelativa).reversed()
                .thenComparingDouble(PetRanqueado::getDistanciaPositiva)
                .thenComparingInt(r -> r.getPet().getIdPet())
        );

        for (int i = 0; i < resultado.size(); i++) {
            resultado.get(i).setPosicaoRanking(i + 1);
        }

        return resultado;
    }

    /**
     * Monta a vitrine completa mantendo TODOS os pets visíveis:
     * primeiro os elegíveis ordenados pelo score TOPSIS, seguidos pelos demais pets.
     */
    public List<PetRanqueado> ranquearVitrineCompleta(List<Pet> todosPets, PerfilPreferencia perfil) {
        if (todosPets == null || todosPets.isEmpty()) {
            return List.of();
        }
        if (perfil == null) {
            List<PetRanqueado> semPerfil = new ArrayList<>(todosPets.size());
            for (Pet pet : todosPets) {
                PetRanqueado item = new PetRanqueado(pet, 0.0, 0.0, 0.0);
                item.setPosicaoRanking(0);
                semPerfil.add(item);
            }
            return semPerfil;
        }

        List<PetRanqueado> ranqueados = ranquear(todosPets, perfil);
        Set<Integer> idsRanqueados = new HashSet<>();
        for (PetRanqueado item : ranqueados) {
            idsRanqueados.add(item.getPet().getIdPet());
        }

        List<PetRanqueado> vitrine = new ArrayList<>(ranqueados);
        for (Pet pet : todosPets) {
            if (!idsRanqueados.contains(pet.getIdPet())) {
                PetRanqueado restante = new PetRanqueado(pet, 0.0, 0.0, 0.0);
                restante.setPosicaoRanking(0);
                vitrine.add(restante);
            }
        }
        return vitrine;
    }

    /**
     * Aplica os filtros eliminatórios (status, espécie preferida e necessidades especiais).
     */
    private List<Pet> filtrarElegiveis(List<Pet> candidatos, PerfilPreferencia perfil) {
        List<Pet> elegiveis = new ArrayList<>();
        String especiePref = perfil.getEspeciePreferida();
        boolean filtrarEspecie = (especiePref != null && !especiePref.isBlank());

        for (Pet pet : candidatos) {
            if (pet == null) {
                continue;
            }
            if (pet.getStatus() != null && "Adotado".equalsIgnoreCase(pet.getStatus())) {
                continue;
            }
            if (filtrarEspecie && !especiePref.equalsIgnoreCase(pet.getEspecie())) {
                continue;
            }
            boolean temNecEspeciais = pet.getNecessidadesEspeciais() != null
                && !pet.getNecessidadesEspeciais().isBlank();
            if (!perfil.isAceitaNecessidadesEspeciais() && temNecEspeciais) {
                continue;
            }
            elegiveis.add(pet);
        }
        return elegiveis;
    }

    /**
     * Constrói a matriz de decisão [m x 6]:
     * Porte e Energia são convertidos em aderência ao alvo do adotante (5 - |pet - alvo|, de 1 a 5).
     */
    private double[][] montarMatrizDecisao(List<Pet> elegiveis, PerfilPreferencia perfil) {
        int m = elegiveis.size();
        double[][] matriz = new double[m][NUM_CRITERIOS];

        for (int i = 0; i < m; i++) {
            Pet pet = elegiveis.get(i);
            matriz[i][0] = compatibilidadeAlvo(pet.getEscalaPorte(), perfil.getPreferenciaPorte());
            matriz[i][1] = compatibilidadeAlvo(pet.getNivelEnergia(), perfil.getPreferenciaEnergia());
            matriz[i][2] = pet.getSociabilidade();
            matriz[i][3] = pet.getIndependencia();
            matriz[i][4] = pet.getCustoManutencao();
            matriz[i][5] = pet.getIndiceSaude();
        }
        return matriz;
    }

    private double compatibilidadeAlvo(int valorPet, int alvoAdotante) {
        return Math.max(1, 5 - Math.abs(valorPet - alvoAdotante));
    }

    private double[][] normalizarVetorial(double[][] matriz, int m) {
        double[][] norm = new double[m][NUM_CRITERIOS];

        for (int j = 0; j < NUM_CRITERIOS; j++) {
            double somaQuadrados = 0.0;
            for (int i = 0; i < m; i++) {
                somaQuadrados += matriz[i][j] * matriz[i][j];
            }
            double raiz = Math.sqrt(somaQuadrados);
            for (int i = 0; i < m; i++) {
                norm[i][j] = (raiz == 0.0) ? 0.0 : (matriz[i][j] / raiz);
            }
        }
        return norm;
    }

    private double[][] ponderarMatriz(double[][] norm, double[] pesos, int m) {
        double[][] ponderada = new double[m][NUM_CRITERIOS];
        for (int i = 0; i < m; i++) {
            for (int j = 0; j < NUM_CRITERIOS; j++) {
                ponderada[i][j] = norm[i][j] * pesos[j];
            }
        }
        return ponderada;
    }

    private double[] calcularIdealPositivo(double[][] ponderada, int m) {
        double[] aPos = new double[NUM_CRITERIOS];
        for (int j = 0; j < NUM_CRITERIOS; j++) {
            double extremo = ponderada[0][j];
            for (int i = 1; i < m; i++) {
                extremo = CRITERIO_BENEFICIO[j]
                    ? Math.max(extremo, ponderada[i][j])
                    : Math.min(extremo, ponderada[i][j]);
            }
            aPos[j] = extremo;
        }
        return aPos;
    }

    private double[] calcularIdealNegativo(double[][] ponderada, int m) {
        double[] aNeg = new double[NUM_CRITERIOS];
        for (int j = 0; j < NUM_CRITERIOS; j++) {
            double extremo = ponderada[0][j];
            for (int i = 1; i < m; i++) {
                extremo = CRITERIO_BENEFICIO[j]
                    ? Math.min(extremo, ponderada[i][j])
                    : Math.max(extremo, ponderada[i][j]);
            }
            aNeg[j] = extremo;
        }
        return aNeg;
    }

    private double distanciaEuclidiana(double[] linha, double[] ideal) {
        double soma = 0.0;
        for (int j = 0; j < NUM_CRITERIOS; j++) {
            double diff = linha[j] - ideal[j];
            soma += diff * diff;
        }
        return Math.sqrt(soma);
    }
}
