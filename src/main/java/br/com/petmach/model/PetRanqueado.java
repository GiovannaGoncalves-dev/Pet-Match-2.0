package br.com.petmach.model;

/**
 * DTO que une o Pet ao resultado calculado pelo método TOPSIS
 * (distâncias d+/d-, proximidade relativa Pr/Ci, % de Match e posição no ranking),
 * espelhando a tabela historico_ranking_topsis.
 */
public class PetRanqueado {

    private Pet pet;
    private double distanciaPositiva;     // d+ (distância até A+)
    private double distanciaNegativa;     // d- (distância até A-)
    private double proximidadeRelativa;   // Pr / Ci = d- / (d+ + d-), entre 0 e 1
    private double percentualMatch;       // Ci * 100 (ex.: 72.84%)
    private int posicaoRanking;           // 1, 2, 3...

    public PetRanqueado() {
    }

    public PetRanqueado(
        Pet pet,
        double distanciaPositiva,
        double distanciaNegativa,
        double proximidadeRelativa
    ) {
        this.pet = pet;
        this.distanciaPositiva = distanciaPositiva;
        this.distanciaNegativa = distanciaNegativa;
        this.proximidadeRelativa = proximidadeRelativa;
        this.percentualMatch = Math.round(proximidadeRelativa * 10000.0) / 100.0;
    }

    public Pet getPet() {
        return pet;
    }

    public void setPet(Pet pet) {
        this.pet = pet;
    }

    public double getDistanciaPositiva() {
        return distanciaPositiva;
    }

    public void setDistanciaPositiva(double distanciaPositiva) {
        this.distanciaPositiva = distanciaPositiva;
    }

    public double getDistanciaNegativa() {
        return distanciaNegativa;
    }

    public void setDistanciaNegativa(double distanciaNegativa) {
        this.distanciaNegativa = distanciaNegativa;
    }

    public double getProximidadeRelativa() {
        return proximidadeRelativa;
    }

    public void setProximidadeRelativa(double proximidadeRelativa) {
        this.proximidadeRelativa = proximidadeRelativa;
        this.percentualMatch = Math.round(proximidadeRelativa * 10000.0) / 100.0;
    }

    public double getPercentualMatch() {
        return percentualMatch;
    }

    public void setPercentualMatch(double percentualMatch) {
        this.percentualMatch = percentualMatch;
    }

    public int getPosicaoRanking() {
        return posicaoRanking;
    }

    public void setPosicaoRanking(int posicaoRanking) {
        this.posicaoRanking = posicaoRanking;
    }
}
