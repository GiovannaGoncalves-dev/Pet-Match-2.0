package br.com.petmach.service;

import br.com.petmach.model.PerfilPreferencia;
import br.com.petmach.model.Pet;
import br.com.petmach.model.PetRanqueado;
import java.util.List;

/**
 * Testes unitários puros do algoritmo TOPSIS com valores simulados.
 * Execute com assertions habilitadas (-ea).
 */
public class TopsisServiceTest {

    public static void main(String[] args) {
        TopsisService service = new TopsisService();

        testarRanqueamentoTresPetsContrastantes(service);
        testarCriteroDeCustoMenorMelhor(service);
        testarFiltrosEliminatorios(service);
        testarCasosDeBorda(service);

        System.out.println("Todos os testes do TopsisService passaram com sucesso!");
    }

    private static void testarRanqueamentoTresPetsContrastantes(TopsisService service) {
        PerfilPreferencia perfil = new PerfilPreferencia();
        perfil.setEspeciePreferida("Cachorro");
        perfil.setPreferenciaPorte(2);
        perfil.setPreferenciaEnergia(2);
        perfil.setPesoPorte(0.25);
        perfil.setPesoEnergia(0.25);
        perfil.setPesoSociabilidade(0.20);
        perfil.setPesoIndependencia(0.10);
        perfil.setPesoCusto(0.10);
        perfil.setPesoSaude(0.10);

        Pet ideal = criarPet(1, "Luna", "Cachorro", 2, 2, 5, 4, 1, 5);
        Pet medio = criarPet(2, "Bidu", "Cachorro", 3, 3, 3, 3, 3, 3);
        Pet oposto = criarPet(3, "Thor", "Cachorro", 5, 5, 2, 2, 5, 2);

        List<PetRanqueado> ranking = service.ranquear(List.of(oposto, medio, ideal), perfil);

        assert ranking.size() == 3 : "Esperava 3 pets no ranking";
        assert ranking.get(0).getPet().getNome().equals("Luna") : "1º deveria ser Luna";
        assert ranking.get(1).getPet().getNome().equals("Bidu") : "2º deveria ser Bidu";
        assert ranking.get(2).getPet().getNome().equals("Thor") : "3º deveria ser Thor";
        assert ranking.get(0).getPosicaoRanking() == 1 : "Posição do 1º deve ser 1";
        assert ranking.get(2).getPosicaoRanking() == 3 : "Posição do 3º deve ser 3";

        for (PetRanqueado item : ranking) {
            assert item.getProximidadeRelativa() >= 0.0 && item.getProximidadeRelativa() <= 1.0
                : "Ci deve estar entre 0 e 1";
        }
        assert ranking.get(0).getPercentualMatch() > ranking.get(1).getPercentualMatch();
        assert ranking.get(1).getPercentualMatch() > ranking.get(2).getPercentualMatch();
    }

    private static void testarCriteroDeCustoMenorMelhor(TopsisService service) {
        PerfilPreferencia perfil = new PerfilPreferencia();
        perfil.setPesoPorte(0.0);
        perfil.setPesoEnergia(0.0);
        perfil.setPesoSociabilidade(0.0);
        perfil.setPesoIndependencia(0.0);
        perfil.setPesoCusto(1.0);
        perfil.setPesoSaude(0.0);

        Pet barato = criarPet(10, "Econômico", "Gato", 3, 3, 3, 3, 1, 3);
        Pet caro = criarPet(11, "Caro", "Gato", 3, 3, 3, 3, 5, 3);

        List<PetRanqueado> ranking = service.ranquear(List.of(caro, barato), perfil);

        assert ranking.get(0).getPet().getNome().equals("Econômico") : "Custo menor deve vencer";
        assert ranking.get(0).getProximidadeRelativa() == 1.0 : "Ideal positivo puro deve ter Ci = 1.0";
        assert ranking.get(1).getProximidadeRelativa() == 0.0 : "Ideal negativo puro deve ter Ci = 0.0";
    }

    private static void testarFiltrosEliminatorios(TopsisService service) {
        PerfilPreferencia perfil = new PerfilPreferencia();
        perfil.setEspeciePreferida("Gato");
        perfil.setAceitaNecessidadesEspeciais(false);

        Pet gatoSaudavel = criarPet(1, "Mimi", "Gato", 2, 2, 4, 4, 2, 5);
        Pet cachorro = criarPet(2, "Rex", "Cachorro", 2, 2, 5, 4, 2, 5);
        Pet gatoEspecial = criarPet(3, "Nina", "Gato", 2, 2, 5, 4, 2, 5);
        gatoEspecial.setNecessidadesEspeciais("Dieta renal");
        Pet gatoAdotado = criarPet(4, "Mel", "Gato", 2, 2, 5, 4, 2, 5);
        gatoAdotado.setStatus("Adotado");

        List<PetRanqueado> ranking = service.ranquear(
            List.of(gatoSaudavel, cachorro, gatoEspecial, gatoAdotado),
            perfil
        );

        assert ranking.size() == 1 : "Apenas Mimi deve passar nos filtros eliminatórios";
        assert ranking.get(0).getPet().getNome().equals("Mimi");
    }

    private static void testarCasosDeBorda(TopsisService service) {
        PerfilPreferencia perfil = new PerfilPreferencia();
        assert service.ranquear(List.of(), perfil).isEmpty() : "Lista vazia deve retornar vazio";
        assert service.ranquear(null, perfil).isEmpty() : "Lista nula deve retornar vazio";

        Pet unico = criarPet(1, "Pipoca", "Cachorro", 3, 3, 3, 3, 3, 3);
        List<PetRanqueado> rankingUnico = service.ranquear(List.of(unico), perfil);
        assert rankingUnico.size() == 1;
        assert rankingUnico.get(0).getProximidadeRelativa() == 1.0 : "Pet único deve ter Ci = 1.0";
        assert rankingUnico.get(0).getPercentualMatch() == 100.0;
    }

    private static Pet criarPet(
        int id, String nome, String especie,
        int porte, int energia, int soc, int indep, int custo, int saude
    ) {
        Pet pet = new Pet();
        pet.setIdPet(id);
        pet.setNome(nome);
        pet.setEspecie(especie);
        pet.setEscalaPorte(porte);
        pet.setNivelEnergia(energia);
        pet.setSociabilidade(soc);
        pet.setIndependencia(indep);
        pet.setCustoManutencao(custo);
        pet.setIndiceSaude(saude);
        return pet;
    }
}
