package br.com.petmach.model;

import java.sql.Date;

/**
 * Modelo de solicitação de adoção (tabela solicitacoes_adocao),
 * incluindo dados auxiliares de pet, adotante e anunciante para exibição nos painéis.
 */
public class SolicitacaoAdocao {

    public static final String STATUS_ENVIADA = "Enviada";
    public static final String STATUS_EM_TRIAGEM = "Em Triagem";
    public static final String STATUS_APROVADA = "Aprovada";
    public static final String STATUS_RECUSADA = "Recusada";

    private int idSolicitacao;
    private int idPet;
    private int idAdotante;
    private String tipoMoradia;
    private boolean possuiOutrosAnimais;
    private String mensagemInteresse;
    private String statusSolicitacao = STATUS_ENVIADA;
    private Date dataSolicitacao;

    // Campos auxiliares via JOIN
    private String nomePet;
    private String especiePet;
    private String statusPet;
    private String fotoPet;
    private String nomeAdotante;
    private String emailAdotante;
    private String telefoneAdotante;
    private String cidadeAdotante;
    private String nomeAnunciante;
    private String whatsappAnunciante;

    public SolicitacaoAdocao() {
    }

    public int getIdSolicitacao() {
        return idSolicitacao;
    }

    public void setIdSolicitacao(int idSolicitacao) {
        this.idSolicitacao = idSolicitacao;
    }

    public int getIdPet() {
        return idPet;
    }

    public void setIdPet(int idPet) {
        this.idPet = idPet;
    }

    public int getIdAdotante() {
        return idAdotante;
    }

    public void setIdAdotante(int idAdotante) {
        this.idAdotante = idAdotante;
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

    public String getMensagemInteresse() {
        return mensagemInteresse;
    }

    public void setMensagemInteresse(String mensagemInteresse) {
        this.mensagemInteresse = mensagemInteresse;
    }

    public String getStatusSolicitacao() {
        return statusSolicitacao;
    }

    public void setStatusSolicitacao(String statusSolicitacao) {
        this.statusSolicitacao = statusSolicitacao;
    }

    public Date getDataSolicitacao() {
        return dataSolicitacao;
    }

    public void setDataSolicitacao(Date dataSolicitacao) {
        this.dataSolicitacao = dataSolicitacao;
    }

    public String getNomePet() {
        return nomePet;
    }

    public void setNomePet(String nomePet) {
        this.nomePet = nomePet;
    }

    public String getEspeciePet() {
        return especiePet;
    }

    public void setEspeciePet(String especiePet) {
        this.especiePet = especiePet;
    }

    public String getStatusPet() {
        return statusPet;
    }

    public void setStatusPet(String statusPet) {
        this.statusPet = statusPet;
    }

    public String getFotoPet() {
        return fotoPet;
    }

    public void setFotoPet(String fotoPet) {
        this.fotoPet = fotoPet;
    }

    public String getNomeAdotante() {
        return nomeAdotante;
    }

    public void setNomeAdotante(String nomeAdotante) {
        this.nomeAdotante = nomeAdotante;
    }

    public String getEmailAdotante() {
        return emailAdotante;
    }

    public void setEmailAdotante(String emailAdotante) {
        this.emailAdotante = emailAdotante;
    }

    public String getTelefoneAdotante() {
        return telefoneAdotante;
    }

    public void setTelefoneAdotante(String telefoneAdotante) {
        this.telefoneAdotante = telefoneAdotante;
    }

    public String getCidadeAdotante() {
        return cidadeAdotante;
    }

    public void setCidadeAdotante(String cidadeAdotante) {
        this.cidadeAdotante = cidadeAdotante;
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
}
