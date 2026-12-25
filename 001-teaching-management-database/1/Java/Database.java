import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.List;
import javax.swing.table.DefaultTableModel;

public final class Database {
    // 本机 SQL Server，使用数据库用户名和密码登录。
    private static final String URL = System.getenv().getOrDefault("DB_URL", "jdbc:sqlserver://localhost:14333;databaseName=TeachingManagement;encrypt=true;trustServerCertificate=true;loginTimeout=10");

    // 通过 DB_USERNAME 和 DB_PASSWORD 环境变量提供自己的数据库账户。
    private static final String USERNAME = System.getenv().getOrDefault("DB_USERNAME", "");
    private static final String PASSWORD = System.getenv().getOrDefault("DB_PASSWORD", "");

    // JDBC 连接：Connection 表示一次数据库连接。
    static Connection connect() throws SQLException {
        if (USERNAME.isBlank() || PASSWORD.isEmpty()) {
            throw new SQLException("请先设置 DB_USERNAME 和 DB_PASSWORD 环境变量。");
        }
        return DriverManager.getConnection(URL, USERNAME, PASSWORD);
    }

    // SELECT 查询后，将 ResultSet 中的记录逐行加入 Swing 表格。
    static DefaultTableModel readTable(int index) throws SQLException {
        DefaultTableModel model = new DefaultTableModel(TableConfig.LABELS[index], 0) {
            @Override public boolean isCellEditable(int row, int column) { return false; }
        };
        try (Connection connection = connect();
             PreparedStatement statement = connection.prepareStatement("SELECT * FROM dbo.[" + TableConfig.TABLES[index] + "]")) {
            statement.setQueryTimeout(15);
            try (ResultSet result = statement.executeQuery()) {
                while (result.next()) {
                    Object[] row = new Object[TableConfig.LABELS[index].length];
                    for (int i = 0; i < row.length; i++) row[i] = result.getObject(i + 1);
                    model.addRow(row);
                }
            }
        }
        return model;
    }

    // 增删改共用：参数绑定避免把用户输入当成 SQL；失败时回滚。
    static void execute(String sql, List<Object> values) throws SQLException {
        try (Connection connection = connect()) {
            connection.setAutoCommit(false);
            try (PreparedStatement statement = connection.prepareStatement(sql)) {
                statement.setQueryTimeout(15);
                for (int i = 0; i < values.size(); i++) statement.setObject(i + 1, values.get(i));
                if (statement.executeUpdate() != 1) throw new SQLException("记录已变化，请刷新后重试。");
                connection.commit();
            } catch (SQLException exception) { connection.rollback(); throw exception; }
        }
    }

    private Database() {} 
}
