package model.dao;

import config.DBConnectionPool;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

public class ProgressDAO {

    public void toggleMastered(long userId, long vocabId, boolean mastered) throws SQLException {
        String sql = "INSERT INTO user_vocab_progress (user_id, vocab_id, status) VALUES (?, ?, ?) " +
                     "ON DUPLICATE KEY UPDATE status = VALUES(status)";
        try (Connection conn = DBConnectionPool.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, userId);
            ps.setLong(2, vocabId);
            ps.setString(3, mastered ? "MASTERED" : "LEARNING");
            ps.executeUpdate();
        }
    }

    public int countMasteredByUserId(long userId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM user_vocab_progress WHERE user_id = ? AND status = 'MASTERED'";
        try (Connection conn = DBConnectionPool.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getInt(1) : 0;
            }
        }
    }
}
