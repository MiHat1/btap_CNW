package model.bean;

import java.io.Serializable;
import java.sql.Timestamp;

public class QuizAttempt implements Serializable {
    private static final long serialVersionUID = 1L;

    private long id;
    private long userId;
    private long lessonId;
    private String lessonTitle;
    private String levelCode;
    private int score;
    private int totalQuestions;
    private Timestamp attemptedAt;

    public long getId() { return id; }
    public void setId(long id) { this.id = id; }

    public long getUserId() { return userId; }
    public void setUserId(long userId) { this.userId = userId; }

    public long getLessonId() { return lessonId; }
    public void setLessonId(long lessonId) { this.lessonId = lessonId; }

    public String getLessonTitle() { return lessonTitle; }
    public void setLessonTitle(String lessonTitle) { this.lessonTitle = lessonTitle; }

    public String getLevelCode() { return levelCode; }
    public void setLevelCode(String levelCode) { this.levelCode = levelCode; }

    public int getScore() { return score; }
    public void setScore(int score) { this.score = score; }

    public int getTotalQuestions() { return totalQuestions; }
    public void setTotalQuestions(int totalQuestions) { this.totalQuestions = totalQuestions; }

    public Timestamp getAttemptedAt() { return attemptedAt; }
    public void setAttemptedAt(Timestamp attemptedAt) { this.attemptedAt = attemptedAt; }

    public int getPercentage() {
        return totalQuestions > 0 ? (int) Math.round((score * 100.0) / totalQuestions) : 0;
    }
}
