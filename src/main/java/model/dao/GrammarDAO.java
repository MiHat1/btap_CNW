package model.dao;

import config.DBConnectionPool;
import model.bean.Grammar;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class GrammarDAO {

    public List<Grammar> findByLessonId(long lessonId) throws SQLException {
        String sql = "SELECT g.id, g.lesson_id, l.title AS lesson_title, l.level_code, " +
                     "g.pattern, g.meaning_vi, g.explanation, g.example_sentence, g.example_vi " +
                     "FROM grammars g JOIN lessons l ON g.lesson_id = l.id " +
                     "WHERE g.lesson_id = ? ORDER BY g.id ASC";
        List<Grammar> list = new ArrayList<>();
        try (Connection conn = DBConnectionPool.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, lessonId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    public List<Grammar> findAllWithLesson() throws SQLException {
        String sql = "SELECT g.id, g.lesson_id, l.title AS lesson_title, l.level_code, " +
                     "g.pattern, g.meaning_vi, g.explanation, g.example_sentence, g.example_vi " +
                     "FROM grammars g JOIN lessons l ON g.lesson_id = l.id " +
                     "ORDER BY FIELD(l.level_code, 'A1','A2','B1','B2','C1'), g.id ASC";
        List<Grammar> list = new ArrayList<>();
        try (Connection conn = DBConnectionPool.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapRow(rs));
            }
        }
        return list;
    }

    public void createGrammar(Grammar g) throws SQLException {
        String sql = "INSERT INTO grammars (lesson_id, pattern, meaning_vi, explanation, example_sentence, example_vi) " +
                     "VALUES (?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnectionPool.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, g.getLessonId());
            ps.setString(2, g.getPattern());
            ps.setString(3, g.getMeaningVi());
            ps.setString(4, g.getExplanation());
            ps.setString(5, g.getExampleSentence());
            ps.setString(6, g.getExampleVi());
            ps.executeUpdate();
        }
    }

    public void deleteGrammar(long id) throws SQLException {
        String sql = "DELETE FROM grammars WHERE id = ?";
        try (Connection conn = DBConnectionPool.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, id);
            ps.executeUpdate();
        }
    }

    public int countAll() throws SQLException {
        String sql = "SELECT COUNT(*) FROM grammars";
        try (Connection conn = DBConnectionPool.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        }
    }

    private Grammar mapRow(ResultSet rs) throws SQLException {
        Grammar g = new Grammar();
        g.setId(rs.getLong("id"));
        g.setLessonId(rs.getLong("lesson_id"));
        g.setLessonTitle(rs.getString("lesson_title"));
        g.setLevelCode(rs.getString("level_code"));
        g.setPattern(rs.getString("pattern"));
        g.setMeaningVi(rs.getString("meaning_vi"));
        g.setExplanation(rs.getString("explanation"));
        g.setExampleSentence(rs.getString("example_sentence"));
        g.setExampleVi(rs.getString("example_vi"));
        return g;
    }
}
