package br.com.petmach.dao;

import br.com.petmach.config.ConnectionFactory;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.HashSet;
import java.util.Set;

/**
 * DAO responsável pela tabela favoritos (pets salvos pelo adotante).
 */
public class FavoritoDAO {

    /**
     * Alterna o estado de favorito de um pet para o adotante.
     * Retorna true se foi adicionado, false se foi removido.
     */
    public boolean alternar(int idAdotante, int idPet) throws SQLException {
        if (ehFavorito(idAdotante, idPet)) {
            remover(idAdotante, idPet);
            return false;
        }
        adicionar(idAdotante, idPet);
        return true;
    }

    public boolean ehFavorito(int idAdotante, int idPet) throws SQLException {
        String sql = "SELECT 1 FROM favoritos WHERE id_adotante = ? AND id_pet = ? LIMIT 1";
        try (
            Connection conn = ConnectionFactory.getConnection();
            PreparedStatement stmt = conn.prepareStatement(sql)
        ) {
            stmt.setInt(1, idAdotante);
            stmt.setInt(2, idPet);
            try (ResultSet rs = stmt.executeQuery()) {
                return rs.next();
            }
        }
    }

    public void adicionar(int idAdotante, int idPet) throws SQLException {
        String sql = "INSERT IGNORE INTO favoritos (id_adotante, id_pet) VALUES (?, ?)";
        try (
            Connection conn = ConnectionFactory.getConnection();
            PreparedStatement stmt = conn.prepareStatement(sql)
        ) {
            stmt.setInt(1, idAdotante);
            stmt.setInt(2, idPet);
            stmt.executeUpdate();
        }
    }

    public void remover(int idAdotante, int idPet) throws SQLException {
        String sql = "DELETE FROM favoritos WHERE id_adotante = ? AND id_pet = ?";
        try (
            Connection conn = ConnectionFactory.getConnection();
            PreparedStatement stmt = conn.prepareStatement(sql)
        ) {
            stmt.setInt(1, idAdotante);
            stmt.setInt(2, idPet);
            stmt.executeUpdate();
        }
    }

    /**
     * Retorna o conjunto de IDs de pets favoritados pelo adotante.
     */
    public Set<Integer> listarIdsFavoritos(int idAdotante) throws SQLException {
        Set<Integer> ids = new HashSet<>();
        String sql = "SELECT id_pet FROM favoritos WHERE id_adotante = ?";
        try (
            Connection conn = ConnectionFactory.getConnection();
            PreparedStatement stmt = conn.prepareStatement(sql)
        ) {
            stmt.setInt(1, idAdotante);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    ids.add(rs.getInt("id_pet"));
                }
            }
        }
        return ids;
    }
}
