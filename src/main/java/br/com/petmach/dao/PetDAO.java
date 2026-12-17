package br.com.petmach.dao;

import br.com.petmach.config.ConnectionFactory;
import br.com.petmach.model.Pet;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

/**
 * DAO responsável pelo CRUD de animais (tabela pets) e leitura dos critérios
 * quantitativos usados pelo algoritmo TOPSIS.
 */
public class PetDAO {

    private static final String SELECT_BASE = """
        SELECT p.*, a.nome AS nome_anunciante, a.telefone_whatsapp AS whatsapp_anunciante,
               (SELECT COUNT(*) FROM solicitacoes_adocao s
                WHERE s.id_pet = p.id_pet AND s.status_solicitacao <> 'Recusada') AS total_solicitacoes
        FROM pets p
        INNER JOIN anunciantes a ON p.id_anunciante = a.id_anunciante
        """;

    /**
     * Cadastra um novo pet no banco e preenche o idPet gerado.
     */
    public Pet cadastrar(Pet pet) throws SQLException {
        String sql = """
            INSERT INTO pets (
                id_anunciante, nome, especie, porte, sexo, idade, temperamento,
                cidade, foto_url, historia_resgate, vacinado, castrado, vermifugado,
                necessidades_especiais, status, escala_porte, nivel_energia,
                sociabilidade, independencia, custo_manutencao, indice_saude
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            """;

        try (
            Connection conn = ConnectionFactory.getConnection();
            PreparedStatement stmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)
        ) {
            preencherStatement(stmt, pet);
            stmt.executeUpdate();

            try (ResultSet keys = stmt.getGeneratedKeys()) {
                if (keys.next()) {
                    pet.setIdPet(keys.getInt(1));
                }
            }
            return pet;
        }
    }

    /**
     * Atualiza os dados de um pet pertencente ao anunciante informado.
     */
    public boolean atualizar(Pet pet) throws SQLException {
        String sql = """
            UPDATE pets SET
                nome = ?, especie = ?, porte = ?, sexo = ?, idade = ?, temperamento = ?,
                cidade = ?, foto_url = ?, historia_resgate = ?, vacinado = ?, castrado = ?,
                vermifugado = ?, necessidades_especiais = ?, status = ?, escala_porte = ?,
                nivel_energia = ?, sociabilidade = ?, independencia = ?,
                custo_manutencao = ?, indice_saude = ?
            WHERE id_pet = ? AND id_anunciante = ?
            """;

        try (
            Connection conn = ConnectionFactory.getConnection();
            PreparedStatement stmt = conn.prepareStatement(sql)
        ) {
            stmt.setString(1, pet.getNome());
            stmt.setString(2, pet.getEspecie());
            stmt.setString(3, pet.getPorte());
            stmt.setString(4, pet.getSexo());
            stmt.setString(5, pet.getIdade());
            stmt.setString(6, pet.getTemperamento());
            stmt.setString(7, pet.getCidade());
            stmt.setString(8, pet.getFotoUrl());
            stmt.setString(9, pet.getHistoriaResgate());
            stmt.setBoolean(10, pet.isVacinado());
            stmt.setBoolean(11, pet.isCastrado());
            stmt.setBoolean(12, pet.isVermifugado());
            stmt.setString(13, pet.getNecessidadesEspeciais());
            stmt.setString(14, pet.getStatus());
            stmt.setInt(15, limitarEscala(pet.getEscalaPorte()));
            stmt.setInt(16, limitarEscala(pet.getNivelEnergia()));
            stmt.setInt(17, limitarEscala(pet.getSociabilidade()));
            stmt.setInt(18, limitarEscala(pet.getIndependencia()));
            stmt.setInt(19, limitarEscala(pet.getCustoManutencao()));
            stmt.setInt(20, limitarEscala(pet.getIndiceSaude()));
            stmt.setInt(21, pet.getIdPet());
            stmt.setInt(22, pet.getIdAnunciante());

            return stmt.executeUpdate() > 0;
        }
    }

    /**
     * Atualiza apenas o status do pet ('Disponível', 'Em Análise', 'Adotado').
     */
    public boolean atualizarStatus(int idPet, String novoStatus) throws SQLException {
        String sql = "UPDATE pets SET status = ? WHERE id_pet = ?";
        try (
            Connection conn = ConnectionFactory.getConnection();
            PreparedStatement stmt = conn.prepareStatement(sql)
        ) {
            stmt.setString(1, novoStatus);
            stmt.setInt(2, idPet);
            return stmt.executeUpdate() > 0;
        }
    }

    /**
     * Exclui um pet garantindo que pertence ao anunciante logado.
     */
    public boolean excluir(int idPet, int idAnunciante) throws SQLException {
        String sql = "DELETE FROM pets WHERE id_pet = ? AND id_anunciante = ?";
        try (
            Connection conn = ConnectionFactory.getConnection();
            PreparedStatement stmt = conn.prepareStatement(sql)
        ) {
            stmt.setInt(1, idPet);
            stmt.setInt(2, idAnunciante);
            return stmt.executeUpdate() > 0;
        }
    }

    /**
     * Busca um pet pelo ID com os dados do anunciante.
     */
    public Pet buscarPorId(int idPet) throws SQLException {
        String sql = SELECT_BASE + " WHERE p.id_pet = ?";
        try (
            Connection conn = ConnectionFactory.getConnection();
            PreparedStatement stmt = conn.prepareStatement(sql)
        ) {
            stmt.setInt(1, idPet);
            try (ResultSet rs = stmt.executeQuery()) {
                return rs.next() ? mapearPet(rs) : null;
            }
        }
    }

    /**
     * Lista todos os pets com status 'Disponível'.
     */
    public List<Pet> listarDisponiveis() throws SQLException {
        String sql = SELECT_BASE + " WHERE p.status = 'Disponível' ORDER BY p.id_pet DESC";
        return executarConsultaLista(sql, null);
    }

    /**
     * Lista todos os pets visíveis na vitrine ('Disponível' e 'Em Triagem').
     */
    public List<Pet> listarParaVitrine() throws SQLException {
        String sql = SELECT_BASE + " WHERE p.status IN ('Disponível', 'Em Triagem') ORDER BY p.id_pet DESC";
        return executarConsultaLista(sql, null);
    }

    /**
     * Lista todos os pets cadastrados por um anunciante específico.
     */
    public List<Pet> listarPorAnunciante(int idAnunciante) throws SQLException {
        String sql = SELECT_BASE + " WHERE p.id_anunciante = ? ORDER BY p.id_pet DESC";
        return executarConsultaLista(sql, idAnunciante);
    }

    private List<Pet> executarConsultaLista(String sql, Integer parametroInt) throws SQLException {
        List<Pet> lista = new ArrayList<>();
        try (
            Connection conn = ConnectionFactory.getConnection();
            PreparedStatement stmt = conn.prepareStatement(sql)
        ) {
            if (parametroInt != null) {
                stmt.setInt(1, parametroInt);
            }
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    lista.add(mapearPet(rs));
                }
            }
        }
        return lista;
    }

    private void preencherStatement(PreparedStatement stmt, Pet pet) throws SQLException {
        stmt.setInt(1, pet.getIdAnunciante());
        stmt.setString(2, pet.getNome());
        stmt.setString(3, pet.getEspecie());
        stmt.setString(4, pet.getPorte());
        stmt.setString(5, pet.getSexo());
        stmt.setString(6, pet.getIdade());
        stmt.setString(7, pet.getTemperamento());
        stmt.setString(8, pet.getCidade());
        stmt.setString(9, pet.getFotoUrl());
        stmt.setString(10, pet.getHistoriaResgate());
        stmt.setBoolean(11, pet.isVacinado());
        stmt.setBoolean(12, pet.isCastrado());
        stmt.setBoolean(13, pet.isVermifugado());
        stmt.setString(14, pet.getNecessidadesEspeciais());
        stmt.setString(15, pet.getStatus() != null ? pet.getStatus() : "Disponível");
        stmt.setInt(16, limitarEscala(pet.getEscalaPorte()));
        stmt.setInt(17, limitarEscala(pet.getNivelEnergia()));
        stmt.setInt(18, limitarEscala(pet.getSociabilidade()));
        stmt.setInt(19, limitarEscala(pet.getIndependencia()));
        stmt.setInt(20, limitarEscala(pet.getCustoManutencao()));
        stmt.setInt(21, limitarEscala(pet.getIndiceSaude()));
    }

    private int limitarEscala(int valor) {
        return Math.max(1, Math.min(5, valor));
    }

    private Pet mapearPet(ResultSet rs) throws SQLException {
        Pet pet = new Pet();
        pet.setIdPet(rs.getInt("id_pet"));
        pet.setIdAnunciante(rs.getInt("id_anunciante"));
        pet.setNome(rs.getString("nome"));
        pet.setEspecie(rs.getString("especie"));
        pet.setPorte(rs.getString("porte"));
        pet.setSexo(rs.getString("sexo"));
        pet.setIdade(rs.getString("idade"));
        pet.setTemperamento(rs.getString("temperamento"));
        pet.setCidade(rs.getString("cidade"));
        pet.setFotoUrl(rs.getString("foto_url"));
        pet.setHistoriaResgate(rs.getString("historia_resgate"));
        pet.setVacinado(rs.getBoolean("vacinado"));
        pet.setCastrado(rs.getBoolean("castrado"));
        pet.setVermifugado(rs.getBoolean("vermifugado"));
        pet.setNecessidadesEspeciais(rs.getString("necessidades_especiais"));
        pet.setStatus(rs.getString("status"));
        pet.setEscalaPorte(rs.getInt("escala_porte"));
        pet.setNivelEnergia(rs.getInt("nivel_energia"));
        pet.setSociabilidade(rs.getInt("sociabilidade"));
        pet.setIndependencia(rs.getInt("independencia"));
        pet.setCustoManutencao(rs.getInt("custo_manutencao"));
        pet.setIndiceSaude(rs.getInt("indice_saude"));
        pet.setNomeAnunciante(rs.getString("nome_anunciante"));
        pet.setWhatsappAnunciante(rs.getString("whatsapp_anunciante"));
        pet.setTotalSolicitacoes(rs.getInt("total_solicitacoes"));
        return pet;
    }
}
