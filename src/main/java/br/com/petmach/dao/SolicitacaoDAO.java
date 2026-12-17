package br.com.petmach.dao;

import br.com.petmach.config.ConnectionFactory;
import br.com.petmach.model.SolicitacaoAdocao;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * DAO responsável pelas solicitações de adoção (tabela solicitacoes_adocao).
 */
public class SolicitacaoDAO {

    private static final String SELECT_BASE = """
        SELECT s.*,
               p.nome AS nome_pet, p.especie AS especie_pet, p.status AS status_pet, p.foto_url AS foto_pet,
               ad.nome AS nome_adotante, ad.email AS email_adotante,
               ad.telefone AS telefone_adotante, ad.cidade AS cidade_adotante,
               an.nome AS nome_anunciante, an.telefone_whatsapp AS whatsapp_anunciante
        FROM solicitacoes_adocao s
        INNER JOIN pets p ON s.id_pet = p.id_pet
        INNER JOIN adotantes ad ON s.id_adotante = ad.id_adotante
        INNER JOIN anunciantes an ON p.id_anunciante = an.id_anunciante
        """;

    /**
     * Registra uma nova solicitação de adoção com data atual.
     */
    public SolicitacaoAdocao criar(SolicitacaoAdocao solicitacao) throws SQLException {
        String sql = """
            INSERT INTO solicitacoes_adocao (
                id_pet, id_adotante, tipo_moradia, possui_outros_animais,
                mensagem_interesse, status_solicitacao, data_solicitacao
            ) VALUES (?, ?, ?, ?, ?, ?, CURDATE())
            """;

        try (
            Connection conn = ConnectionFactory.getConnection();
            PreparedStatement stmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)
        ) {
            stmt.setInt(1, solicitacao.getIdPet());
            stmt.setInt(2, solicitacao.getIdAdotante());
            stmt.setString(3, solicitacao.getTipoMoradia());
            stmt.setBoolean(4, solicitacao.isPossuiOutrosAnimais());
            stmt.setString(5, solicitacao.getMensagemInteresse());
            stmt.setString(6, solicitacao.getStatusSolicitacao());
            stmt.executeUpdate();

            try (ResultSet keys = stmt.getGeneratedKeys()) {
                if (keys.next()) {
                    solicitacao.setIdSolicitacao(keys.getInt(1));
                }
            }
            return solicitacao;
        }
    }

    /**
     * Busca uma solicitação pelo ID.
     */
    public SolicitacaoAdocao buscarPorId(int idSolicitacao) throws SQLException {
        String sql = SELECT_BASE + " WHERE s.id_solicitacao = ?";
        try (
            Connection conn = ConnectionFactory.getConnection();
            PreparedStatement stmt = conn.prepareStatement(sql)
        ) {
            stmt.setInt(1, idSolicitacao);
            try (ResultSet rs = stmt.executeQuery()) {
                return rs.next() ? mapear(rs) : null;
            }
        }
    }

    /**
     * Verifica se o adotante já possui solicitação ativa (não recusada) para o pet.
     */
    public boolean jaSolicitou(int idPet, int idAdotante) throws SQLException {
        String sql = """
            SELECT 1 FROM solicitacoes_adocao
            WHERE id_pet = ? AND id_adotante = ? AND status_solicitacao <> 'Recusada'
            LIMIT 1
            """;
        try (
            Connection conn = ConnectionFactory.getConnection();
            PreparedStatement stmt = conn.prepareStatement(sql)
        ) {
            stmt.setInt(1, idPet);
            stmt.setInt(2, idAdotante);
            try (ResultSet rs = stmt.executeQuery()) {
                return rs.next();
            }
        }
    }

    /**
     * Lista todas as solicitações recebidas pelos pets de um anunciante.
     */
    public List<SolicitacaoAdocao> listarPorAnunciante(int idAnunciante) throws SQLException {
        String sql = SELECT_BASE + " WHERE p.id_anunciante = ? ORDER BY s.id_solicitacao DESC";
        return listarPorParametroInt(sql, idAnunciante);
    }

    /**
     * Lista todas as solicitações enviadas por um adotante.
     */
    public List<SolicitacaoAdocao> listarPorAdotante(int idAdotante) throws SQLException {
        String sql = SELECT_BASE + " WHERE s.id_adotante = ? ORDER BY s.id_solicitacao DESC";
        return listarPorParametroInt(sql, idAdotante);
    }

    /**
     * Retorna um mapa {id_pet -> status_solicitacao} com o status mais recente
     * das solicitações enviadas por um adotante.
     */
    public Map<Integer, String> mapearStatusPorAdotante(int idAdotante) throws SQLException {
        Map<Integer, String> mapa = new HashMap<>();
        String sql = """
            SELECT id_pet, status_solicitacao
            FROM solicitacoes_adocao
            WHERE id_adotante = ?
            ORDER BY id_solicitacao ASC
            """;
        try (
            Connection conn = ConnectionFactory.getConnection();
            PreparedStatement stmt = conn.prepareStatement(sql)
        ) {
            stmt.setInt(1, idAdotante);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    mapa.put(rs.getInt("id_pet"), rs.getString("status_solicitacao"));
                }
            }
        }
        return mapa;
    }

    /**
     * Atualiza o status da solicitação garantindo que pertence a um pet do anunciante.
     */
    public boolean atualizarStatus(int idSolicitacao, int idAnunciante, String novoStatus) throws SQLException {
        String sql = """
            UPDATE solicitacoes_adocao s
            INNER JOIN pets p ON s.id_pet = p.id_pet
            SET s.status_solicitacao = ?
            WHERE s.id_solicitacao = ? AND p.id_anunciante = ?
            """;
        try (
            Connection conn = ConnectionFactory.getConnection();
            PreparedStatement stmt = conn.prepareStatement(sql)
        ) {
            stmt.setString(1, novoStatus);
            stmt.setInt(2, idSolicitacao);
            stmt.setInt(3, idAnunciante);
            return stmt.executeUpdate() > 0;
        }
    }

    private List<SolicitacaoAdocao> listarPorParametroInt(String sql, int id) throws SQLException {
        List<SolicitacaoAdocao> lista = new ArrayList<>();
        try (
            Connection conn = ConnectionFactory.getConnection();
            PreparedStatement stmt = conn.prepareStatement(sql)
        ) {
            stmt.setInt(1, id);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    lista.add(mapear(rs));
                }
            }
        }
        return lista;
    }

    private SolicitacaoAdocao mapear(ResultSet rs) throws SQLException {
        SolicitacaoAdocao s = new SolicitacaoAdocao();
        s.setIdSolicitacao(rs.getInt("id_solicitacao"));
        s.setIdPet(rs.getInt("id_pet"));
        s.setIdAdotante(rs.getInt("id_adotante"));
        s.setTipoMoradia(rs.getString("tipo_moradia"));
        s.setPossuiOutrosAnimais(rs.getBoolean("possui_outros_animais"));
        s.setMensagemInteresse(rs.getString("mensagem_interesse"));
        s.setStatusSolicitacao(rs.getString("status_solicitacao"));
        s.setDataSolicitacao(rs.getDate("data_solicitacao"));
        s.setNomePet(rs.getString("nome_pet"));
        s.setEspeciePet(rs.getString("especie_pet"));
        s.setStatusPet(rs.getString("status_pet"));
        s.setFotoPet(rs.getString("foto_pet"));
        s.setNomeAdotante(rs.getString("nome_adotante"));
        s.setEmailAdotante(rs.getString("email_adotante"));
        s.setTelefoneAdotante(rs.getString("telefone_adotante"));
        s.setCidadeAdotante(rs.getString("cidade_adotante"));
        s.setNomeAnunciante(rs.getString("nome_anunciante"));
        s.setWhatsappAnunciante(rs.getString("whatsapp_anunciante"));
        return s;
    }
}
