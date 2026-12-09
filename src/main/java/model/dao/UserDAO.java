package model.dao;

import config.DBConnectionPool;
import model.bean.User;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.Optional;

public class UserDAO {

    public Optional<User> findByEmailOrUsername(String identifier) throws SQLException {
        String sql = "SELECT id, username, email, password_hash, full_name, role, target_level, xp_points, created_at " +
                     "FROM users WHERE email = ? OR username = ? LIMIT 1";
        try (Connection conn = DBConnectionPool.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, identifier);
            ps.setString(2, identifier);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return Optional.of(mapRow(rs));
                }
            }
        }
        return Optional.empty();
    }

    public Optional<User> findById(long id) throws SQLException {
        String sql = "SELECT id, username, email, password_hash, full_name, role, target_level, xp_points, created_at " +
                     "FROM users WHERE id = ? LIMIT 1";
        try (Connection conn = DBConnectionPool.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return Optional.of(mapRow(rs));
                }
            }
        }
        return Optional.empty();
    }

    public boolean existsByUsernameOrEmail(String username, String email) throws SQLException {
        String sql = "SELECT 1 FROM users WHERE username = ? OR email = ? LIMIT 1";
        try (Connection conn = DBConnectionPool.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, username);
            ps.setString(2, email);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    public void createUser(User user) throws SQLException {
        String sql = "INSERT INTO users (username, email, password_hash, full_name, role, target_level, xp_points) " +
                     "VALUES (?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnectionPool.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, user.getUsername());
            ps.setString(2, user.getEmail());
            ps.setString(3, user.getPasswordHash());
            ps.setString(4, user.getFullName());
            ps.setString(5, user.getRole() != null ? user.getRole() : "USER");
            ps.setString(6, user.getTargetLevel() != null ? user.getTargetLevel() : "A1");
            ps.setInt(7, user.getXpPoints());
            ps.executeUpdate();
        }
    }

    public void ensureSeedUser(String username, String email, String passwordHash, String fullName,
                               String role, String targetLevel, int xpPoints) throws SQLException {
        String sql = "INSERT IGNORE INTO users (username, email, password_hash, full_name, role, target_level, xp_points) " +
                     "VALUES (?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnectionPool.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, username);
            ps.setString(2, email);
            ps.setString(3, passwordHash);
            ps.setString(4, fullName);
            ps.setString(5, role);
            ps.setString(6, targetLevel);
            ps.setInt(7, xpPoints);
            ps.executeUpdate();
        }
    }

    public void updateProfile(long userId, String fullName, String targetLevel) throws SQLException {
        String sql = "UPDATE users SET full_name = ?, target_level = ? WHERE id = ?";
        try (Connection conn = DBConnectionPool.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, fullName);
            ps.setString(2, targetLevel);
            ps.setLong(3, userId);
            ps.executeUpdate();
        }
    }

    public void updatePassword(long userId, String newPasswordHash) throws SQLException {
        String sql = "UPDATE users SET password_hash = ? WHERE id = ?";
        try (Connection conn = DBConnectionPool.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, newPasswordHash);
            ps.setLong(2, userId);
            ps.executeUpdate();
        }
    }

    public void addXp(long userId, int deltaXp) throws SQLException {
        String sql = "UPDATE users SET xp_points = xp_points + ? WHERE id = ?";
        try (Connection conn = DBConnectionPool.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, deltaXp);
            ps.setLong(2, userId);
            ps.executeUpdate();
        }
    }

    public int countAll() throws SQLException {
        String sql = "SELECT COUNT(*) FROM users";
        try (Connection conn = DBConnectionPool.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        }
    }

    private User mapRow(ResultSet rs) throws SQLException {
        User u = new User();
        u.setId(rs.getLong("id"));
        u.setUsername(rs.getString("username"));
        u.setEmail(rs.getString("email"));
        u.setPasswordHash(rs.getString("password_hash"));
        u.setFullName(rs.getString("full_name"));
        u.setRole(rs.getString("role"));
        u.setTargetLevel(rs.getString("target_level"));
        u.setXpPoints(rs.getInt("xp_points"));
        u.setCreatedAt(rs.getTimestamp("created_at"));
        return u;
    }
}
