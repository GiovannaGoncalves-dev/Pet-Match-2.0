package br.com.petmach.model;

/**
 * Modelo do animal cadastrado para adoção (tabela pets),
 * incluindo os 6 atributos quantitativos (escala 1 a 5) usados no método TOPSIS.
 */
public class Pet {

    private int idPet;
    private int idAnunciante;
    private String nome;
    private String especie;
    private String porte;
    private String sexo;
    private String idade;
    private String temperamento;
    private String cidade;
    private String fotoUrl;
    private String historiaResgate;
    private boolean vacinado;
    private boolean castrado;
    private boolean vermifugado;
    private String necessidadesEspeciais;
    private String status = "Disponível";

    // Atributos quantitativos (1 a 5) para a Matriz de Decisão do TOPSIS
    private int escalaPorte = 3;         // 1=Muito pequeno .. 5=Grande/Gigante
    private int nivelEnergia = 3;        // 1=Muito calmo .. 5=Muito agitado
    private int sociabilidade = 3;       // 1=Reservado .. 5=Muito sociável (CB)
    private int independencia = 3;       // 1=Dependente .. 5=Independente (CB)
    private int custoManutencao = 3;     // 1=Baixo custo .. 5=Alto custo (CC)
    private int indiceSaude = 1;         // 1=Sem protocolo .. 5=Completo (CB)

    // Campos auxiliares preenchidos por JOIN com anunciantes / solicitacoes_adocao
    private String nomeAnunciante;
    private String whatsappAnunciante;
    private int totalSolicitacoes;

    public Pet() {
    }

    /**
     * Calcula automaticamente o índice de saúde (1 a 5) a partir dos booleanos clínicos.
     */
    public int calcularIndiceSaudeAutomatico() {
        int marcados = (vacinado ? 1 : 0) + (castrado ? 1 : 0) + (vermifugado ? 1 : 0);
        return switch (marcados) {
            case 3 -> 5;
            case 2 -> 3;
            case 1 -> 2;
            default -> 1;
        };
    }

    public int getIdPet() {
        return idPet;
    }

    public void setIdPet(int idPet) {
        this.idPet = idPet;
    }

    public int getIdAnunciante() {
        return idAnunciante;
    }

    public void setIdAnunciante(int idAnunciante) {
        this.idAnunciante = idAnunciante;
    }

    public String getNome() {
        return nome;
    }

    public void setNome(String nome) {
        this.nome = nome;
    }

    public String getEspecie() {
        return especie;
    }

    public void setEspecie(String especie) {
        this.especie = especie;
    }

    public String getPorte() {
        return porte;
    }

    public void setPorte(String porte) {
        this.porte = porte;
    }

    public String getSexo() {
        return sexo;
    }

    public void setSexo(String sexo) {
        this.sexo = sexo;
    }

    public String getIdade() {
        return idade;
    }

    public void setIdade(String idade) {
        this.idade = idade;
    }

    public String getTemperamento() {
        return temperamento;
    }

    public void setTemperamento(String temperamento) {
        this.temperamento = temperamento;
    }

    public String getCidade() {
        return cidade;
    }

    public void setCidade(String cidade) {
        this.cidade = cidade;
    }

    public String getFotoUrl() {
        return fotoUrl;
    }

    public void setFotoUrl(String fotoUrl) {
        this.fotoUrl = fotoUrl;
    }

    public String getHistoriaResgate() {
        return historiaResgate;
    }

    public void setHistoriaResgate(String historiaResgate) {
        this.historiaResgate = historiaResgate;
    }

    public boolean isVacinado() {
        return vacinado;
    }

    public void setVacinado(boolean vacinado) {
        this.vacinado = vacinado;
    }

    public boolean isCastrado() {
        return castrado;
    }

    public void setCastrado(boolean castrado) {
        this.castrado = castrado;
    }

    public boolean isVermifugado() {
        return vermifugado;
    }

    public void setVermifugado(boolean vermifugado) {
        this.vermifugado = vermifugado;
    }

    public String getNecessidadesEspeciais() {
        return necessidadesEspeciais;
    }

    public void setNecessidadesEspeciais(String necessidadesEspeciais) {
        this.necessidadesEspeciais = necessidadesEspeciais;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public int getEscalaPorte() {
        return escalaPorte;
    }

    public void setEscalaPorte(int escalaPorte) {
        this.escalaPorte = escalaPorte;
    }

    public int getNivelEnergia() {
        return nivelEnergia;
    }

    public void setNivelEnergia(int nivelEnergia) {
        this.nivelEnergia = nivelEnergia;
    }

    public int getSociabilidade() {
        return sociabilidade;
    }

    public void setSociabilidade(int sociabilidade) {
        this.sociabilidade = sociabilidade;
    }

    public int getIndependencia() {
        return independencia;
    }

    public void setIndependencia(int independencia) {
        this.independencia = independencia;
    }

    public int getCustoManutencao() {
        return custoManutencao;
    }

    public void setCustoManutencao(int custoManutencao) {
        this.custoManutencao = custoManutencao;
    }

    public int getIndiceSaude() {
        return indiceSaude;
    }

    public void setIndiceSaude(int indiceSaude) {
        this.indiceSaude = indiceSaude;
    }

    public String getNomeAnunciante() {
        return nomeAnunciante;
    }

    public void setNomeAnunciante(String nomeAnunciante) {
        this.nomeAnunciante = nomeAnunciante;
    }

    public String getWhatsappAnunciante() {
        return whatsappAnunciante;
    }

    public void setWhatsappAnunciante(String whatsappAnunciante) {
        this.whatsappAnunciante = whatsappAnunciante;
    }

    public int getTotalSolicitacoes() {
        return totalSolicitacoes;
    }

    public void setTotalSolicitacoes(int totalSolicitacoes) {
        this.totalSolicitacoes = totalSolicitacoes;
    }
}
