package com.gameshare.util;

import java.io.IOException;
import java.io.InputStream;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.Properties;
import java.util.logging.Level;
import java.util.logging.Logger;

/**
 * 轻量 JDBC 连接/事务工具。读操作使用 {@link #read(SqlFunction)}，
 * 需要原子性的写操作使用 {@link #tx(SqlFunction)}。
 */
public final class Database {
    private static final Logger LOG = Logger.getLogger(Database.class.getName());
    private static final String URL;
    private static final String USERNAME;
    private static final String PASSWORD;

    static {
        Properties props = new Properties();
        try (InputStream in = Database.class.getClassLoader().getResourceAsStream("db.properties")) {
            if (in != null) {
                props.load(in);
            }
        } catch (IOException e) {
            LOG.log(Level.WARNING, "读取 db.properties 失败，将使用环境变量", e);
        }
        URL = firstNonBlank(System.getProperty("gameshare.db.url"),
                System.getenv("GAMESHARE_DB_URL"), props.getProperty("jdbc.url"));
        USERNAME = firstNonBlank(System.getProperty("gameshare.db.username"),
                System.getenv("GAMESHARE_DB_USERNAME"), props.getProperty("jdbc.username"));
        PASSWORD = firstNonBlank(System.getProperty("gameshare.db.password"),
                System.getenv("GAMESHARE_DB_PASSWORD"), props.getProperty("jdbc.password"));
        String driver = firstNonBlank(System.getProperty("gameshare.db.driver"),
                props.getProperty("jdbc.driver"), "com.mysql.cj.jdbc.Driver");
        try {
            Class.forName(driver);
        } catch (ClassNotFoundException e) {
            throw new ExceptionInInitializerError("找不到 MySQL JDBC 驱动：" + driver);
        }
    }

    private Database() {
    }

    private static String firstNonBlank(String... values) {
        for (String v : values) {
            if (v != null && !v.trim().isEmpty()) {
                return v.trim();
            }
        }
        return "";
    }

    public static Connection getConnection() throws SQLException {
        Connection connection = DriverManager.getConnection(URL, USERNAME, PASSWORD);
        try (Statement st = connection.createStatement()) {
            // 与连接串中的 serverTimezone、SQL 脚本中的 +08:00 保持一致
            st.execute("SET time_zone = '+08:00'");
        } catch (SQLException e) {
            connection.close();
            throw e;
        }
        return connection;
    }

    /** 执行只读或单条自动提交的 SQL 工作。 */
    public static <T> T read(SqlFunction<T> work) {
        try (Connection c = getConnection()) {
            return work.apply(c);
        } catch (SQLException e) {
            throw new DataAccessException("数据库操作失败：" + e.getMessage(), e);
        }
    }

    /** 在一个数据库事务中执行工作；出现任何异常都会回滚。 */
    public static <T> T tx(SqlFunction<T> work) {
        try (Connection c = getConnection()) {
            boolean previousAutoCommit = c.getAutoCommit();
            c.setAutoCommit(false);
            try {
                T result = work.apply(c);
                c.commit();
                return result;
            } catch (SQLException e) {
                rollbackQuietly(c);
                throw new DataAccessException("数据库事务失败：" + e.getMessage(), e);
            } catch (RuntimeException e) {
                rollbackQuietly(c);
                throw e;
            } finally {
                try {
                    c.setAutoCommit(previousAutoCommit);
                } catch (SQLException ignored) {
                    // 连接即将关闭
                }
            }
        } catch (SQLException e) {
            throw new DataAccessException("无法连接数据库：" + e.getMessage(), e);
        }
    }

    private static void rollbackQuietly(Connection c) {
        try {
            c.rollback();
        } catch (SQLException ex) {
            LOG.log(Level.WARNING, "回滚事务失败", ex);
        }
    }

    /** 启动时调用，用于尽早暴露数据库配置问题。 */
    public static void verifyConnection() {
        try (Connection c = getConnection()) {
            if (!c.isValid(3)) {
                throw new SQLException("连接校验失败");
            }
        } catch (SQLException e) {
            throw new DataAccessException("数据库连接不可用：" + e.getMessage(), e);
        }
    }
}
