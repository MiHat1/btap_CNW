package model.dao;

import config.DBConnectionPool;
import model.bean.QuizAttempt;
import model.bean.QuizQuestion;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class QuizDAO {

    public List<QuizQuestion> findByLessonId(long lessonId) throws SQLException {
        String sql = "SELECT q.id, q.lesson_id, l.title AS lesson_title, l.level_code, " +
                     "q.question_text, q.option_a, q.option_b, q.option_c, q.option_d, q.correct_option, q.explanation " +
                     "FROM quiz_questions q JOIN lessons l ON q.lesson_id = l.id " +
                     "WHERE q.lesson_id = ? ORDER BY q.id ASC";
        List<QuizQuestion> list = new ArrayList<>();
        try (Connection conn = DBConnectionPool.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, lessonId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapQuestion(rs));
                }
            }
        }
        return list;
    }

    public List<QuizQuestion> findAllWithLesson() throws SQLException {
        String sql = "SELECT q.id, q.lesson_id, l.title AS lesson_title, l.level_code, " +
                     "q.question_text, q.option_a, q.option_b, q.option_c, q.option_d, q.correct_option, q.explanation " +
                     "FROM quiz_questions q JOIN lessons l ON q.lesson_id = l.id " +
                     "ORDER BY FIELD(l.level_code, 'A1','A2','B1','B2','C1'), q.id ASC";
        List<QuizQuestion> list = new ArrayList<>();
        try (Connection conn = DBConnectionPool.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapQuestion(rs));
            }
        }
        return list;
    }

    public void createQuestion(QuizQuestion q) throws SQLException {
        String sql = "INSERT INTO quiz_questions (lesson_id, question_text, option_a, option_b, option_c, option_d, correct_option, explanation) " +
                     "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnectionPool.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, q.getLessonId());
            ps.setString(2, q.getQuestionText());
            ps.setString(3, q.getOptionA());
            ps.setString(4, q.getOptionB());
            ps.setString(5, q.getOptionC());
            ps.setString(6, q.getOptionD());
            ps.setString(7, q.getCorrectOption().toUpperCase());
            ps.setString(8, q.getExplanation());
            ps.executeUpdate();
        }
    }

    public void deleteQuestion(long id) throws SQLException {
        String sql = "DELETE FROM quiz_questions WHERE id = ?";
        try (Connection conn = DBConnectionPool.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, id);
            ps.executeUpdate();
        }
    }

    public void saveAttempt(long userId, long lessonId, int score, int totalQuestions) throws SQLException {
        String sql = "INSERT INTO quiz_attempts (user_id, lesson_id, score, total_questions) VALUES (?, ?, ?, ?)";
        try (Connection conn = DBConnectionPool.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, userId);
            ps.setLong(2, lessonId);
            ps.setInt(3, score);
            ps.setInt(4, totalQuestions);
            ps.executeUpdate();
        }
    }

    public List<QuizAttempt> findRecentByUserId(long userId, int limit) throws SQLException {
        String sql = "SELECT qa.id, qa.user_id, qa.lesson_id, l.title AS lesson_title, l.level_code, " +
                     "qa.score, qa.total_questions, qa.attempted_at " +
                     "FROM quiz_attempts qa JOIN lessons l ON qa.lesson_id = l.id " +
                     "WHERE qa.user_id = ? ORDER BY qa.attempted_at DESC LIMIT ?";
        List<QuizAttempt> list = new ArrayList<>();
        try (Connection conn = DBConnectionPool.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, userId);
            ps.setInt(2, limit);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    QuizAttempt attempt = new QuizAttempt();
                    attempt.setId(rs.getLong("id"));
                    attempt.setUserId(rs.getLong("user_id"));
                    attempt.setLessonId(rs.getLong("lesson_id"));
                    attempt.setLessonTitle(rs.getString("lesson_title"));
                    attempt.setLevelCode(rs.getString("level_code"));
                    attempt.setScore(rs.getInt("score"));
                    attempt.setTotalQuestions(rs.getInt("total_questions"));
                    attempt.setAttemptedAt(rs.getTimestamp("attempted_at"));
                    list.add(attempt);
                }
            }
        }
        return list;
    }

    public int countQuestionsAll() throws SQLException {
        String sql = "SELECT COUNT(*) FROM quiz_questions";
        try (Connection conn = DBConnectionPool.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        }
    }

    public int countAttemptsAll() throws SQLException {
        String sql = "SELECT COUNT(*) FROM quiz_attempts";
        try (Connection conn = DBConnectionPool.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        }
    }

    public int countAttemptsByUser(long userId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM quiz_attempts WHERE user_id = ?";
        try (Connection conn = DBConnectionPool.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getInt(1) : 0;
            }
        }
    }

    private QuizQuestion mapQuestion(ResultSet rs) throws SQLException {
        QuizQuestion q = new QuizQuestion();
        q.setId(rs.getLong("id"));
        q.setLessonId(rs.getLong("lesson_id"));
        q.setLessonTitle(rs.getString("lesson_title"));
        q.setLevelCode(rs.getString("level_code"));
        q.setQuestionText(rs.getString("question_text"));
        q.setOptionA(rs.getString("option_a"));
        q.setOptionB(rs.getString("option_b"));
        q.setOptionC(rs.getString("option_c"));
        q.setOptionD(rs.getString("option_d"));
        q.setCorrectOption(rs.getString("correct_option"));
        q.setExplanation(rs.getString("explanation"));
        return q;
    }
}
