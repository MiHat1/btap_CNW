package config;

import com.zaxxer.hikari.HikariConfig;
import com.zaxxer.hikari.HikariDataSource;

import java.sql.Connection;
import java.sql.SQLException;

/**
 * High-Performance Database Connection Pool using HikariCP.
 * Configured via environment variables for Docker / AWS EC2 deployments.
 */
public final class DBConnectionPool {
    private static volatile HikariDataSource dataSource;

    private DBConnectionPool() {
    }

    public static synchronized void init() {
        if (dataSource != null && !dataSource.isClosed()) {
            return;
        }

        String host = getEnv("DB_HOST", "localhost");
        String port = getEnv("DB_PORT", "3306");
        String dbName = getEnv("DB_NAME", "english_hub");
        String user = getEnv("DB_USER", "root");
        String password = getEnv("DB_PASSWORD", "minhnhatnn23N@");

        int maxPoolSize = getIntEnv("DB_POOL_MAX_SIZE", 20);
        int minIdle = getIntEnv("DB_POOL_MIN_IDLE", 5);
        long connectionTimeout = getLongEnv("DB_POOL_TIMEOUT_MS", 30_000L);
        long idleTimeout = getLongEnv("DB_POOL_IDLE_TIMEOUT_MS", 600_000L);
        long maxLifetime = getLongEnv("DB_POOL_MAX_LIFETIME_MS", 1_800_000L);

        String jdbcUrl = String.format(
                "jdbc:mysql://%s:%s/%s?useUnicode=true&characterEncoding=UTF-8&serverTimezone=Asia/Ho_Chi_Minh&allowPublicKeyRetrieval=true&useSSL=false",
                host, port, dbName);

        HikariConfig config = new HikariConfig();
        config.setDriverClassName("com.mysql.cj.jdbc.Driver");
        config.setJdbcUrl(jdbcUrl);
        config.setUsername(user);
        config.setPassword(password);

        // Connection Pool sizing & lifecycle
        config.setPoolName("EnglishHub-HikariPool");
        config.setMaximumPoolSize(maxPoolSize);
        config.setMinimumIdle(minIdle);
        config.setConnectionTimeout(connectionTimeout);
        config.setIdleTimeout(idleTimeout);
        config.setMaxLifetime(maxLifetime);
        config.setLeakDetectionThreshold(15_000L);

        // MySQL Driver performance optimizations for high concurrency
        config.addDataSourceProperty("cachePrepStmts", "true");
        config.addDataSourceProperty("prepStmtCacheSize", "250");
        config.addDataSourceProperty("prepStmtCacheSqlLimit", "2048");
        config.addDataSourceProperty("useServerPrepStmts", "true");
        config.addDataSourceProperty("rewriteBatchedStatements", "true");
        config.addDataSourceProperty("cacheResultSetMetadata", "true");
        config.addDataSourceProperty("maintainTimeStats", "false");

        dataSource = new HikariDataSource(config);
    }

    public static Connection getConnection() throws SQLException {
        if (dataSource == null || dataSource.isClosed()) {
            init();
        }
        return dataSource.getConnection();
    }

    public static boolean isHealthy() {
        try (Connection conn = getConnection()) {
            return conn != null && conn.isValid(2);
        } catch (SQLException e) {
            return false;
        }
    }

    public static String getPoolStats() {
        if (dataSource == null || dataSource.getHikariPoolMXBean() == null) {
            return "uninitialized";
        }
        var mxBean = dataSource.getHikariPoolMXBean();
        return String.format("active=%d, idle=%d, total=%d, awaiting=%d",
                mxBean.getActiveConnections(),
                mxBean.getIdleConnections(),
                mxBean.getTotalConnections(),
                mxBean.getThreadsAwaitingConnection());
    }

    public static synchronized void shutdown() {
        if (dataSource != null && !dataSource.isClosed()) {
            dataSource.close();
        }
    }

    private static String getEnv(String key, String defaultValue) {
        String value = System.getenv(key);
        return (value != null && !value.isBlank()) ? value.trim() : defaultValue;
    }

    private static int getIntEnv(String key, int defaultValue) {
        try {
            return Integer.parseInt(getEnv(key, String.valueOf(defaultValue)));
        } catch (NumberFormatException e) {
            return defaultValue;
        }
    }

    private static long getLongEnv(String key, long defaultValue) {
        try {
            return Long.parseLong(getEnv(key, String.valueOf(defaultValue)));
        } catch (NumberFormatException e) {
            return defaultValue;
        }
    }
}
