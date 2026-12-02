package db;

import java.net.URI;
import java.net.URISyntaxException;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DBConnection {
    public static Connection getConnection() throws SQLException {
        try {
            Class.forName("org.postgresql.Driver");
            String dbUrlEnv = System.getenv("DATABASE_URL");

            if (dbUrlEnv != null && !dbUrlEnv.isEmpty()) {
                URI dbUri = new URI(dbUrlEnv);
                String username = dbUri.getUserInfo().split(":")[0];
                String password = dbUri.getUserInfo().split(":")[1];
                String dbUrl = "jdbc:postgresql://" + dbUri.getHost() + ':' + dbUri.getPort() + dbUri.getPath() + "?sslmode=require";
                return DriverManager.getConnection(dbUrl, username, password);
            }

            // Fallback jika dijalankan secara lokal (localhost Postgres)
            return DriverManager.getConnection("jdbc:postgresql://localhost:5432/postgres", "postgres", "110405");
        } catch (ClassNotFoundException | URISyntaxException e) {
            throw new SQLException("Ralat konfigurasi sambungan PostgreSQL.", e);
        }
    }
}