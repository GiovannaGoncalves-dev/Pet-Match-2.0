package br.com.petmach.config;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

/**
 * Fábrica de conexões JDBC com o banco de dados MySQL (PetMatch).
 */
public class ConnectionFactory {

    private static final String URL =
        "jdbc:mysql://localhost:3306/PetMatch?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=America/Sao_Paulo";

    // Ajuste aqui para o usuário e senha do seu MySQL local (ou use as variáveis de ambiente)
    private static final String USER = getEnvOrDefault("PETMATCH_DB_USER", "root");
    private static final String PASSWORD = getEnvOrDefault("PETMATCH_DB_PASS", "");

    static {
        try {
            // Garante o carregamento do driver MySQL em servidores web (Apache Tomcat)
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new RuntimeException(
                "Driver MySQL não encontrado. Coloque o mysql-connector-j.jar em src/main/webapp/WEB-INF/lib/.",
                e
            );
        }
    }

    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(URL, USER, PASSWORD);
    }

    private static String getEnvOrDefault(String envName, String defaultValue) {
        String value = System.getenv(envName);
        return (value != null && !value.isBlank()) ? value : defaultValue;
    }

    /**
     * Teste rápido de conexão: execute este main no VS Code para validar o acesso ao MySQL.
     */
    public static void main(String[] args) {
        try (Connection conn = getConnection()) {
            System.out.println("Conexão com o banco PetMatch realizada com sucesso! -> " + conn.getCatalog());
        } catch (SQLException e) {
            System.err.println("Erro ao conectar ao MySQL: " + e.getMessage());
        }
    }
}
