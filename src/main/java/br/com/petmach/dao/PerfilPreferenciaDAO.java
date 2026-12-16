package br.com.petmach.dao;

import br.com.petmach.config.ConnectionFactory;
import br.com.petmach.model.PerfilPreferencia;
import br.com.petmach.model.PetRanqueado;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.List;

/**
 * DAO responsável por salvar e consultar o perfil de preferências (pesos W)
 * do adotante e registrar o histórico de rankings TOPSIS no banco.
 */
public class PerfilPreferenciaDAO {

    /**
     * Insere ou atualiza o perfil de preferências (relação 1:1 com adotantes).
     */
    public void salvarOuAtualizar(PerfilPreferencia perfil) throws SQLException {
        String sql = """
            INSERT INTO perfil_preferencias (
                id_adotante, especie_preferida, tipo_moradia, possui_outros_animais,
                possui_criancas, aceita_necessidades_especiais, preferencia_porte,
                preferencia_energia, peso_porte, peso_energia, peso_sociabilidade,
                peso_independencia, peso_custo, peso_saude
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            ON DUPLICATE KEY UPDATE
                especie_preferida = VALUES(especie_preferida),
                tipo_moradia = VALUES(tipo_moradia),
                possui_outros_animais = VALUES(possui_outros_animais),
                possui_criancas = VALUES(possui_criancas),
                aceita_necessidades_especiais = VALUES(aceita_necessidades_especiais),
                preferencia_porte = VALUES(preferencia_porte),
                preferencia_energia = VALUES(preferencia_energia),
                peso_porte = VALUES(peso_porte),
                peso_energia = VALUES(peso_energia),
                peso_sociabilidade = VALUES(peso_sociabilidade),
                peso_independencia = VALUES(peso_independencia),
                peso_custo = VALUES(peso_custo),
                peso_saude = VALUES(peso_saude)
            """;

        try (
            Connection conn = ConnectionFactory.getConnection();
            PreparedStatement stmt = conn.prepareStatement(sql)
        ) {
            stmt.setInt(1, perfil.getIdAdotante());
            stmt.setString(2, perfil.getEspeciePreferida());
            stmt.setString(3, perfil.getTipoMoradia());
            stmt.setBoolean(4, perfil.isPossuiOutrosAnimais());
            stmt.setBoolean(5, perfil.isPossuiCriancas());
            stmt.setBoolean(6, perfil.isAceitaNecessidadesEspeciais());
            stmt.setInt(7, perfil.getPreferenciaPorte());
            stmt.setInt(8, perfil.getPreferenciaEnergia());
            stmt.setDouble(9, perfil.getPesoPorte());
            stmt.setDouble(10, perfil.getPesoEnergia());
            stmt.setDouble(11, perfil.getPesoSociabilidade());
            stmt.setDouble(12, perfil.getPesoIndependencia());
            stmt.setDouble(13, perfil.getPesoCusto());
            stmt.setDouble(14, perfil.getPesoSaude());
            stmt.executeUpdate();
        }
    }

    /**
     * Busca o perfil de preferências de um adotante pelo ID.
     */
    public PerfilPreferencia buscarPorAdotante(int idAdotante) throws SQLException {
        String sql = "SELECT * FROM perfil_preferencias WHERE id_adotante = ?";
        try (
            Connection conn = ConnectionFactory.getConnection();
            PreparedStatement stmt = conn.prepareStatement(sql)
        ) {
            stmt.setInt(1, idAdotante);
            try (ResultSet rs = stmt.executeQuery()) {
                if (!rs.next()) {
                    return null;
                }
                PerfilPreferencia perfil = new PerfilPreferencia();
                perfil.setIdPreferencia(rs.getInt("id_preferencia"));
                perfil.setIdAdotante(rs.getInt("id_adotante"));
                perfil.setEspeciePreferida(rs.getString("especie_preferida"));
                perfil.setTipoMoradia(rs.getString("tipo_moradia"));
                perfil.setPossuiOutrosAnimais(rs.getBoolean("possui_outros_animais"));
                perfil.setPossuiCriancas(rs.getBoolean("possui_criancas"));
                perfil.setAceitaNecessidadesEspeciais(rs.getBoolean("aceita_necessidades_especiais"));
                perfil.setPreferenciaPorte(rs.getInt("preferencia_porte"));
                perfil.setPreferenciaEnergia(rs.getInt("preferencia_energia"));
                perfil.setPesoPorte(rs.getDouble("peso_porte"));
                perfil.setPesoEnergia(rs.getDouble("peso_energia"));
                perfil.setPesoSociabilidade(rs.getDouble("peso_sociabilidade"));
                perfil.setPesoIndependencia(rs.getDouble("peso_independencia"));
                perfil.setPesoCusto(rs.getDouble("peso_custo"));
                perfil.setPesoSaude(rs.getDouble("peso_saude"));
                return perfil;
            }
        }
    }

    /**
     * Grava os resultados do ranking TOPSIS na tabela historico_ranking_topsis para auditoria.
     */
    public void salvarHistoricoRanking(int idAdotante, List<PetRanqueado> ranking) throws SQLException {
        if (ranking == null || ranking.isEmpty()) {
            return;
        }
        String sql = """
            INSERT INTO historico_ranking_topsis (
                id_adotante, id_pet, distancia_positiva, distancia_negativa,
                proximidade_relativa, percentual_match, posicao_ranking
            ) VALUES (?, ?, ?, ?, ?, ?, ?)
            """;

        try (
            Connection conn = ConnectionFactory.getConnection();
            PreparedStatement stmt = conn.prepareStatement(sql)
        ) {
            for (PetRanqueado item : ranking) {
                stmt.setInt(1, idAdotante);
                stmt.setInt(2, item.getPet().getIdPet());
                stmt.setDouble(3, arredondar(item.getDistanciaPositiva(), 5));
                stmt.setDouble(4, arredondar(item.getDistanciaNegativa(), 5));
                stmt.setDouble(5, arredondar(item.getProximidadeRelativa(), 5));
                stmt.setDouble(6, arredondar(item.getPercentualMatch(), 2));
                stmt.setInt(7, item.getPosicaoRanking());
                stmt.addBatch();
            }
            stmt.executeBatch();
        }
    }

    private double arredondar(double valor, int casas) {
        double fator = Math.pow(10, casas);
        return Math.round(valor * fator) / fator;
    }
}
