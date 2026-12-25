import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.List;

public final class Database {
    // 本机 SQL Server，使用数据库用户名和密码登录。
    private static final String URL = System.getenv().getOrDefault("DB_URL", "jdbc:sqlserver://localhost:14333;databaseName=TeachingManagementWeb;encrypt=true;trustServerCertificate=true;loginTimeout=10");

    // 通过 DB_USERNAME 和 DB_PASSWORD 环境变量提供自己的数据库账户。
    private static final String USERNAME = System.getenv().getOrDefault("DB_USERNAME", "");
    private static final String PASSWORD = System.getenv().getOrDefault("DB_PASSWORD", "");

    public static Connection getConnection() throws SQLException {
        if (USERNAME.isEmpty() || PASSWORD.isEmpty()) {
            throw new SQLException("Username and password are mandatory");
        }
        Connection connection = DriverManager.getConnection(URL, USERNAME, PASSWORD);
        return connection;
    }



    }
