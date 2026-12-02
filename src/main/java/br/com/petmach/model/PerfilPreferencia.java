package br.com.petmach.model;

/**
 * Perfil de preferências, restrições e vetor de pesos (W) do adotante
 * para o cálculo do método TOPSIS (tabela perfil_preferencias).
 */
public class PerfilPreferencia {

    private int idPreferencia;
    private int idAdotante;

    // Restrições / filtros eliminatórios
    private String especiePreferida;
    private String tipoMoradia = "Apartamento";
    private boolean possuiOutrosAnimais;
    private boolean possuiCriancas;
    private boolean aceitaNecessidadesEspeciais = true;

    // Alvos de preferência (escala 1 a 5)
    private int preferenciaPorte = 3;
    private int preferenciaEnergia = 3;

    // Vetor de Pesos W (soma padrão = 1.00)
    private double pesoPorte = 0.20;
    private double pesoEnergia = 0.20;
    private double pesoSociabilidade = 0.20;
    private double pesoIndependencia = 0.15;
    private double pesoCusto = 0.15;
    private double pesoSaude = 0.10;

    public PerfilPreferencia() {
    }

    /**
     * Retorna o vetor de pesos W normalizado (soma = 1.0) na ordem dos 6 critérios:
     * [0] Porte, [1] Energia, [2] Sociabilidade, [3] Independência, [4] Custo, [5] Saúde.
     */
    public double[] getVetorPesosNormalizado() {
        double[] brutos = {
            pesoPorte, pesoEnergia, pesoSociabilidade,
            pesoIndependencia, pesoCusto, pesoSaude
        };
        double soma = 0.0;
        for (double w : brutos) {
            soma += Math.max(0.0, w);
        }
        double[] normalizados = new double[brutos.length];
        if (soma <= 0.0) {
            double igual = 1.0 / brutos.length;
            for (int i = 0; i < brutos.length; i++) {
                normalizados[i] = igual;
            }
            return normalizados;
        }
        for (int i = 0; i < brutos.length; i++) {
            normalizados[i] = Math.max(0.0, brutos[i]) / soma;
        }
        return normalizados;
    }

    public int getIdPreferencia() {
        return idPreferencia;
    }

    public void setIdPreferencia(int idPreferencia) {
        this.idPreferencia = idPreferencia;
    }

    public int getIdAdotante() {
        return idAdotante;
    }

    public void setIdAdotante(int idAdotante) {
        this.idAdotante = idAdotante;
    }

    public String getEspeciePreferida() {
        return especiePreferida;
    }

    public void setEspeciePreferida(String especiePreferida) {
        this.especiePreferida = especiePreferida;
    }

    public String getTipoMoradia() {
        return tipoMoradia;
    }

    public void setTipoMoradia(String tipoMoradia) {
        this.tipoMoradia = tipoMoradia;
    }

    public boolean isPossuiOutrosAnimais() {
        return possuiOutrosAnimais;
    }

    public void setPossuiOutrosAnimais(boolean possuiOutrosAnimais) {
        this.possuiOutrosAnimais = possuiOutrosAnimais;
    }

    public boolean isPossuiCriancas() {
        return possuiCriancas;
    }

    public void setPossuiCriancas(boolean possuiCriancas) {
        this.possuiCriancas = possuiCriancas;
    }

    public boolean isAceitaNecessidadesEspeciais() {
        return aceitaNecessidadesEspeciais;
    }

    public void setAceitaNecessidadesEspeciais(boolean aceitaNecessidadesEspeciais) {
        this.aceitaNecessidadesEspeciais = aceitaNecessidadesEspeciais;
    }

    public int getPreferenciaPorte() {
        return preferenciaPorte;
    }

    public void setPreferenciaPorte(int preferenciaPorte) {
        this.preferenciaPorte = preferenciaPorte;
    }

    public int getPreferenciaEnergia() {
        return preferenciaEnergia;
    }

    public void setPreferenciaEnergia(int preferenciaEnergia) {
        this.preferenciaEnergia = preferenciaEnergia;
    }

    public double getPesoPorte() {
        return pesoPorte;
    }

    public void setPesoPorte(double pesoPorte) {
        this.pesoPorte = pesoPorte;
    }

    public double getPesoEnergia() {
        return pesoEnergia;
    }

    public void setPesoEnergia(double pesoEnergia) {
        this.pesoEnergia = pesoEnergia;
    }

    public double getPesoSociabilidade() {
        return pesoSociabilidade;
    }

    public void setPesoSociabilidade(double pesoSociabilidade) {
        this.pesoSociabilidade = pesoSociabilidade;
    }

    public double getPesoIndependencia() {
        return pesoIndependencia;
    }

    public void setPesoIndependencia(double pesoIndependencia) {
        this.pesoIndependencia = pesoIndependencia;
    }

    public double getPesoCusto() {
        return pesoCusto;
    }

    public void setPesoCusto(double pesoCusto) {
        this.pesoCusto = pesoCusto;
    }

    public double getPesoSaude() {
        return pesoSaude;
    }

    public void setPesoSaude(double pesoSaude) {
        this.pesoSaude = pesoSaude;
    }
}
