package br.com.petmach.model;

/**
 * Modelo base de usuário do sistema, representando tanto Adotantes
 * (tabela adotantes) quanto Protetores/ONGs/Empresas (tabela anunciantes).
 */
public class Usuario {

    public static final String PAPEL_ADOTANTE = "ADOTANTE";
    public static final String PAPEL_ANUNCIANTE = "ANUNCIANTE";

    private int id;
    private String papel;              // "ADOTANTE" ou "ANUNCIANTE"
    private String nome;
    private String email;
    private String senha;
    private String telefone;           // telefone (adotante) ou telefone_whatsapp (anunciante)
    private String cidade;

    // Campo exclusivo de Adotante
    private String tipoPreferido;

    // Campos exclusivos de Anunciante (ONG / Protetor / Empresa)
    private String tipoPerfil;
    private String chavePix;
    private String redeSocial;

    public Usuario() {
    }

    public boolean isAdotante() {
        return PAPEL_ADOTANTE.equalsIgnoreCase(this.papel);
    }

    public boolean isAnunciante() {
        return PAPEL_ANUNCIANTE.equalsIgnoreCase(this.papel);
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public String getPapel() {
        return papel;
    }

    public void setPapel(String papel) {
        this.papel = papel;
    }

    public String getNome() {
        return nome;
    }

    public void setNome(String nome) {
        this.nome = nome;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }

    public String getSenha() {
        return senha;
    }

    public void setSenha(String senha) {
        this.senha = senha;
    }

    public String getTelefone() {
        return telefone;
    }

    public void setTelefone(String telefone) {
        this.telefone = telefone;
    }

    public String getCidade() {
        return cidade;
    }

    public void setCidade(String cidade) {
        this.cidade = cidade;
    }

    public String getTipoPreferido() {
        return tipoPreferido;
    }

    public void setTipoPreferido(String tipoPreferido) {
        this.tipoPreferido = tipoPreferido;
    }

    public String getTipoPerfil() {
        return tipoPerfil;
    }

    public void setTipoPerfil(String tipoPerfil) {
        this.tipoPerfil = tipoPerfil;
    }

    public String getChavePix() {
        return chavePix;
    }

    public void setChavePix(String chavePix) {
        this.chavePix = chavePix;
    }

    public String getRedeSocial() {
        return redeSocial;
    }

    public void setRedeSocial(String redeSocial) {
        this.redeSocial = redeSocial;
    }
}
