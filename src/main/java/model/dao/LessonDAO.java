package model.dao;

import config.DBConnectionPool;
import model.bean.Lesson;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

public class LessonDAO {

    public List<Lesson> findAll(String levelCode, String keyword, Long userId) throws SQLException {
        boolean filterLevel = levelCode != null && !levelCode.isBlank() && !"ALL".equalsIgnoreCase(levelCode);
        boolean filterKeyword = keyword != null && !keyword.isBlank();

        StringBuilder sql = new StringBuilder(
                "SELECT l.id, l.level_code, l.lesson_number, l.title, l.native_title, l.description, l.estimated_minutes, " +
                "(SELECT COUNT(*) FROM vocabularies v WHERE v.lesson_id = l.id) AS vocab_count, " +
                "(SELECT COUNT(*) FROM grammars g WHERE g.lesson_id = l.id) AS grammar_count, " +
                "(SELECT COUNT(*) FROM quiz_questions q WHERE q.lesson_id = l.id) AS quiz_count, " +
                "(SELECT COUNT(*) FROM user_vocab_progress uvp JOIN vocabularies v2 ON uvp.vocab_id = v2.id " +
                " WHERE v2.lesson_id = l.id AND uvp.user_id = ? AND uvp.status = 'MASTERED') AS mastered_count " +
                "FROM lessons l WHERE 1=1 "
        );
        if (filterLevel) {
            sql.append("AND l.level_code = ? ");
        }
        if (filterKeyword) {
            sql.append("AND (l.title LIKE ? OR l.native_title LIKE ? OR l.description LIKE ?) ");
        }
        sql.append("ORDER BY FIELD(l.level_code, 'A1','A2','B1','B2','C1'), l.lesson_number ASC");

        List<Lesson> lessons = new ArrayList<>();
        try (Connection conn = DBConnectionPool.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            int idx = 1;
            ps.setLong(idx++, userId != null ? userId : -1L);
            if (filterLevel) {
                ps.setString(idx++, levelCode.toUpperCase());
            }
            if (filterKeyword) {
                String pattern = "%" + keyword.trim() + "%";
                ps.setString(idx++, pattern);
                ps.setString(idx++, pattern);
                ps.setString(idx, pattern);
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    lessons.add(mapRow(rs));
                }
            }
        }
        return lessons;
    }

    public Optional<Lesson> findFirst() throws SQLException {
        List<Lesson> list = findAll("ALL", null, null);
        return list.isEmpty() ? Optional.empty() : Optional.of(list.get(0));
    }

    public Optional<Lesson> findById(long id, Long userId) throws SQLException {
        String sql = "SELECT l.id, l.level_code, l.lesson_number, l.title, l.native_title, l.description, l.estimated_minutes, " +
                     "(SELECT COUNT(*) FROM vocabularies v WHERE v.lesson_id = l.id) AS vocab_count, " +
                     "(SELECT COUNT(*) FROM grammars g WHERE g.lesson_id = l.id) AS grammar_count, " +
                     "(SELECT COUNT(*) FROM quiz_questions q WHERE q.lesson_id = l.id) AS quiz_count, " +
                     "(SELECT COUNT(*) FROM user_vocab_progress uvp JOIN vocabularies v2 ON uvp.vocab_id = v2.id " +
                     " WHERE v2.lesson_id = l.id AND uvp.user_id = ? AND uvp.status = 'MASTERED') AS mastered_count " +
                     "FROM lessons l WHERE l.id = ? LIMIT 1";
        try (Connection conn = DBConnectionPool.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, userId != null ? userId : -1L);
            ps.setLong(2, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return Optional.of(mapRow(rs));
                }
            }
        }
        return Optional.empty();
    }

    public void createLesson(Lesson lesson) throws SQLException {
        String sql = "INSERT INTO lessons (level_code, lesson_number, title, native_title, description, estimated_minutes) " +
                     "VALUES (?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnectionPool.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, lesson.getLevelCode().toUpperCase());
            ps.setInt(2, lesson.getLessonNumber());
            ps.setString(3, lesson.getTitle());
            ps.setString(4, lesson.getNativeTitle());
            ps.setString(5, lesson.getDescription());
            ps.setInt(6, lesson.getEstimatedMinutes());
            ps.executeUpdate();
        }
    }

    public void updateLesson(Lesson lesson) throws SQLException {
        String sql = "UPDATE lessons SET level_code = ?, lesson_number = ?, title = ?, native_title = ?, " +
                     "description = ?, estimated_minutes = ? WHERE id = ?";
        try (Connection conn = DBConnectionPool.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, lesson.getLevelCode().toUpperCase());
            ps.setInt(2, lesson.getLessonNumber());
            ps.setString(3, lesson.getTitle());
            ps.setString(4, lesson.getNativeTitle());
            ps.setString(5, lesson.getDescription());
            ps.setInt(6, lesson.getEstimatedMinutes());
            ps.setLong(7, lesson.getId());
            ps.executeUpdate();
        }
    }

    public void deleteLesson(long id) throws SQLException {
        String sql = "DELETE FROM lessons WHERE id = ?";
        try (Connection conn = DBConnectionPool.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, id);
            ps.executeUpdate();
        }
    }

    public int countAll() throws SQLException {
        String sql = "SELECT COUNT(*) FROM lessons";
        try (Connection conn = DBConnectionPool.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        }
    }

    private Lesson mapRow(ResultSet rs) throws SQLException {
        Lesson lesson = new Lesson();
        lesson.setId(rs.getLong("id"));
        lesson.setLevelCode(rs.getString("level_code"));
        lesson.setLessonNumber(rs.getInt("lesson_number"));
        lesson.setTitle(rs.getString("title"));
        lesson.setNativeTitle(rs.getString("native_title"));
        lesson.setDescription(rs.getString("description"));
        lesson.setEstimatedMinutes(rs.getInt("estimated_minutes"));
        lesson.setVocabCount(rs.getInt("vocab_count"));
        lesson.setGrammarCount(rs.getInt("grammar_count"));
        lesson.setQuizCount(rs.getInt("quiz_count"));
        lesson.setMasteredCount(rs.getInt("mastered_count"));
        return lesson;
    }
}
