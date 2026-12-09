package model.dao;

import config.DBConnectionPool;
import model.bean.Vocabulary;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class VocabularyDAO {

    public List<Vocabulary> findByLessonId(long lessonId, Long userId) throws SQLException {
        String sql = "SELECT v.id, v.lesson_id, l.title AS lesson_title, l.level_code, " +
                     "v.term, v.reading, v.phonetic, v.meaning_vi, v.part_of_speech, v.example_sentence, v.example_vi, " +
                     "CASE WHEN uvp.status = 'MASTERED' THEN 1 ELSE 0 END AS is_mastered " +
                     "FROM vocabularies v " +
                     "JOIN lessons l ON v.lesson_id = l.id " +
                     "LEFT JOIN user_vocab_progress uvp ON v.id = uvp.vocab_id AND uvp.user_id = ? " +
                     "WHERE v.lesson_id = ? ORDER BY v.id ASC";

        List<Vocabulary> list = new ArrayList<>();
        try (Connection conn = DBConnectionPool.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, userId != null ? userId : -1L);
            ps.setLong(2, lessonId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    public List<Vocabulary> search(String keyword, String levelCode, String partOfSpeech, Long userId) throws SQLException {
        boolean hasKeyword = keyword != null && !keyword.isBlank();
        boolean hasLevel = levelCode != null && !levelCode.isBlank() && !"ALL".equalsIgnoreCase(levelCode);
        boolean hasPos = partOfSpeech != null && !partOfSpeech.isBlank() && !"ALL".equalsIgnoreCase(partOfSpeech);

        StringBuilder sql = new StringBuilder(
                "SELECT v.id, v.lesson_id, l.title AS lesson_title, l.level_code, " +
                "v.term, v.reading, v.phonetic, v.meaning_vi, v.part_of_speech, v.example_sentence, v.example_vi, " +
                "CASE WHEN uvp.status = 'MASTERED' THEN 1 ELSE 0 END AS is_mastered " +
                "FROM vocabularies v " +
                "JOIN lessons l ON v.lesson_id = l.id " +
                "LEFT JOIN user_vocab_progress uvp ON v.id = uvp.vocab_id AND uvp.user_id = ? " +
                "WHERE 1=1 "
        );
        if (hasKeyword) {
            sql.append("AND (v.term LIKE ? OR v.meaning_vi LIKE ? OR v.example_sentence LIKE ?) ");
        }
        if (hasLevel) {
            sql.append("AND l.level_code = ? ");
        }
        if (hasPos) {
            sql.append("AND v.part_of_speech = ? ");
        }
        sql.append("ORDER BY FIELD(l.level_code, 'A1','A2','B1','B2','C1'), v.term ASC");

        List<Vocabulary> list = new ArrayList<>();
        try (Connection conn = DBConnectionPool.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            int idx = 1;
            ps.setLong(idx++, userId != null ? userId : -1L);
            if (hasKeyword) {
                String pattern = "%" + keyword.trim() + "%";
                ps.setString(idx++, pattern);
                ps.setString(idx++, pattern);
                ps.setString(idx++, pattern);
            }
            if (hasLevel) {
                ps.setString(idx++, levelCode.toUpperCase());
            }
            if (hasPos) {
                ps.setString(idx, partOfSpeech.trim());
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    public List<Vocabulary> findAllWithLesson() throws SQLException {
        return search(null, "ALL", "ALL", null);
    }

    public void createVocabulary(Vocabulary v) throws SQLException {
        String sql = "INSERT INTO vocabularies (lesson_id, term, reading, phonetic, meaning_vi, part_of_speech, example_sentence, example_vi) " +
                     "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnectionPool.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, v.getLessonId());
            ps.setString(2, v.getTerm());
            ps.setString(3, v.getReading());
            ps.setString(4, v.getPhonetic());
            ps.setString(5, v.getMeaningVi());
            ps.setString(6, v.getPartOfSpeech());
            ps.setString(7, v.getExampleSentence());
            ps.setString(8, v.getExampleVi());
            ps.executeUpdate();
        }
    }

    public void updateVocabulary(Vocabulary v) throws SQLException {
        String sql = "UPDATE vocabularies SET lesson_id = ?, term = ?, reading = ?, phonetic = ?, " +
                     "meaning_vi = ?, part_of_speech = ?, example_sentence = ?, example_vi = ? WHERE id = ?";
        try (Connection conn = DBConnectionPool.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, v.getLessonId());
            ps.setString(2, v.getTerm());
            ps.setString(3, v.getReading());
            ps.setString(4, v.getPhonetic());
            ps.setString(5, v.getMeaningVi());
            ps.setString(6, v.getPartOfSpeech());
            ps.setString(7, v.getExampleSentence());
            ps.setString(8, v.getExampleVi());
            ps.setLong(9, v.getId());
            ps.executeUpdate();
        }
    }

    public void deleteVocabulary(long id) throws SQLException {
        String sql = "DELETE FROM vocabularies WHERE id = ?";
        try (Connection conn = DBConnectionPool.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, id);
            ps.executeUpdate();
        }
    }

    public int countAll() throws SQLException {
        String sql = "SELECT COUNT(*) FROM vocabularies";
        try (Connection conn = DBConnectionPool.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        }
    }

    private Vocabulary mapRow(ResultSet rs) throws SQLException {
        Vocabulary v = new Vocabulary();
        v.setId(rs.getLong("id"));
        v.setLessonId(rs.getLong("lesson_id"));
        v.setLessonTitle(rs.getString("lesson_title"));
        v.setLevelCode(rs.getString("level_code"));
        v.setTerm(rs.getString("term"));
        v.setReading(rs.getString("reading"));
        v.setPhonetic(rs.getString("phonetic"));
        v.setMeaningVi(rs.getString("meaning_vi"));
        v.setPartOfSpeech(rs.getString("part_of_speech"));
        v.setExampleSentence(rs.getString("example_sentence"));
        v.setExampleVi(rs.getString("example_vi"));
        v.setMastered(rs.getInt("is_mastered") == 1);
        return v;
    }
}
