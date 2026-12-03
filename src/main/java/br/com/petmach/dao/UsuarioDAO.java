package br.com.petmach.dao;

import br.com.petmach.config.ConnectionFactory;
import br.com.petmach.model.Usuario;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

/**
 * DAO responsável pelo cadastro e autenticação de usuários
 * nas tabelas adotantes e anunciantes (JDBC + MySQL).
 */
public class UsuarioDAO {

    /**
     * Cadastra um novo usuário (Adotante ou Anunciante) e preenche o ID gerado.
     */
    public Usuario cadastrar(Usuario usuario) throws SQLException {
        if (usuario.isAnunciante()) {
            return cadastrarAnunciante(usuario);
        }
        return cadastrarAdotante(usuario);
    }

    private Usuario cadastrarAdotante(Usuario usuario) throws SQLException {
        String sql = """
            INSERT INTO adotantes (nome, email, senha, telefone, cidade, tipo_preferido)
            VALUES (?, ?, ?, ?, ?, ?)
            """;

        try (
            Connection conn = ConnectionFactory.getConnection();
            PreparedStatement stmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)
        ) {
            stmt.setString(1, usuario.getNome());
            stmt.setString(2, usuario.getEmail());
            stmt.setString(3, gerarHashSha256(usuario.getSenha()));
            stmt.setString(4, usuario.getTelefone());
            stmt.setString(5, usuario.getCidade());
            stmt.setString(6, usuario.getTipoPreferido());

            stmt.executeUpdate();
            try (ResultSet keys = stmt.getGeneratedKeys()) {
                if (keys.next()) {
                    usuario.setId(keys.getInt(1));
                }
            }
            usuario.setPapel(Usuario.PAPEL_ADOTANTE);
            return usuario;
        }
    }

    private Usuario cadastrarAnunciante(Usuario usuario) throws SQLException {
        String sql = """
            INSERT INTO anunciantes
                (nome, tipo_perfil, email, senha, telefone_whatsapp, cidade, chave_pix, rede_social)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?)
            """;

        try (
            Connection conn = ConnectionFactory.getConnection();
            PreparedStatement stmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)
        ) {
            stmt.setString(1, usuario.getNome());
            stmt.setString(2, usuario.getTipoPerfil() != null ? usuario.getTipoPerfil() : "Protetor");
            stmt.setString(3, usuario.getEmail());
            stmt.setString(4, gerarHashSha256(usuario.getSenha()));
            stmt.setString(5, usuario.getTelefone());
            stmt.setString(6, usuario.getCidade());
            stmt.setString(7, usuario.getChavePix());
            stmt.setString(8, usuario.getRedeSocial());

            stmt.executeUpdate();
            try (ResultSet keys = stmt.getGeneratedKeys()) {
                if (keys.next()) {
                    usuario.setId(keys.getInt(1));
                }
            }
            usuario.setPapel(Usuario.PAPEL_ANUNCIANTE);
            return usuario;
        }
    }

    /**
     * Autentica um usuário por e-mail, senha e papel ("ADOTANTE" ou "ANUNCIANTE").
     * Retorna null caso as credenciais não correspondam.
     */
    public Usuario autenticar(String email, String senhaInformada, String papel) throws SQLException {
        if (Usuario.PAPEL_ANUNCIANTE.equalsIgnoreCase(papel)) {
            return autenticarAnunciante(email, senhaInformada);
        }
        return autenticarAdotante(email, senhaInformada);
    }

    private Usuario autenticarAdotante(String email, String senhaInformada) throws SQLException {
        String sql = """
            SELECT id_adotante, nome, email, senha, telefone, cidade, tipo_preferido
            FROM adotantes
            WHERE email = ?
            """;

        try (
            Connection conn = ConnectionFactory.getConnection();
            PreparedStatement stmt = conn.prepareStatement(sql)
        ) {
            stmt.setString(1, email);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next() && senhaConfere(senhaInformada, rs.getString("senha"))) {
                    Usuario u = new Usuario();
                    u.setId(rs.getInt("id_adotante"));
                    u.setPapel(Usuario.PAPEL_ADOTANTE);
                    u.setNome(rs.getString("nome"));
                    u.setEmail(rs.getString("email"));
                    u.setTelefone(rs.getString("telefone"));
                    u.setCidade(rs.getString("cidade"));
                    u.setTipoPreferido(rs.getString("tipo_preferido"));
                    return u;
                }
            }
        }
        return null;
    }

    private Usuario autenticarAnunciante(String email, String senhaInformada) throws SQLException {
        String sql = """
            SELECT id_anunciante, nome, tipo_perfil, email, senha,
                   telefone_whatsapp, cidade, chave_pix, rede_social
            FROM anunciantes
            WHERE email = ?
            """;

        try (
            Connection conn = ConnectionFactory.getConnection();
            PreparedStatement stmt = conn.prepareStatement(sql)
        ) {
            stmt.setString(1, email);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next() && senhaConfere(senhaInformada, rs.getString("senha"))) {
                    Usuario u = new Usuario();
                    u.setId(rs.getInt("id_anunciante"));
                    u.setPapel(Usuario.PAPEL_ANUNCIANTE);
                    u.setNome(rs.getString("nome"));
                    u.setTipoPerfil(rs.getString("tipo_perfil"));
                    u.setEmail(rs.getString("email"));
                    u.setTelefone(rs.getString("telefone_whatsapp"));
                    u.setCidade(rs.getString("cidade"));
                    u.setChavePix(rs.getString("chave_pix"));
                    u.setRedeSocial(rs.getString("rede_social"));
                    return u;
                }
            }
        }
        return null;
    }

    /**
     * Verifica se um e-mail já está cadastrado na tabela correspondente ao papel.
     */
    public boolean emailJaCadastrado(String email, String papel) throws SQLException {
        String sql = Usuario.PAPEL_ANUNCIANTE.equalsIgnoreCase(papel)
            ? "SELECT 1 FROM anunciantes WHERE email = ?"
            : "SELECT 1 FROM adotantes WHERE email = ?";

        try (
            Connection conn = ConnectionFactory.getConnection();
            PreparedStatement stmt = conn.prepareStatement(sql)
        ) {
            stmt.setString(1, email);
            try (ResultSet rs = stmt.executeQuery()) {
                return rs.next();
            }
        }
    }

    private boolean senhaConfere(String senhaInformada, String senhaArmazenada) {
        if (senhaInformada == null || senhaArmazenada == null) {
            return false;
        }
        String hashInformado = gerarHashSha256(senhaInformada);
        // Aceita hash SHA-256 (novos cadastros) ou texto simples (dados iniciais do seed)
        return senhaArmazenada.equals(hashInformado) || senhaArmazenada.equals(senhaInformada);
    }

    public static String gerarHashSha256(String texto) {
        try {
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            byte[] hash = md.digest(texto.getBytes(StandardCharsets.UTF_8));
            StringBuilder hex = new StringBuilder();
            for (byte b : hash) {
                hex.append(String.format("%02x", b));
            }
            return hex.toString();
        } catch (NoSuchAlgorithmException e) {
            throw new RuntimeException("Algoritmo SHA-256 indisponível.", e);
        }
    }
}
