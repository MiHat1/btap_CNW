package model.bean;

import java.io.Serializable;

public class Lesson implements Serializable {
    private static final long serialVersionUID = 1L;

    private long id;
    private String levelCode; // CEFR: A1, A2, B1, B2, C1
    private int lessonNumber;
    private String title;
    private String nativeTitle;
    private String description;
    private int estimatedMinutes;
    private int vocabCount;
    private int grammarCount;
    private int quizCount;
    private int masteredCount;

    public long getId() { return id; }
    public void setId(long id) { this.id = id; }

    public String getLevelCode() { return levelCode; }
    public void setLevelCode(String levelCode) { this.levelCode = levelCode; }

    public int getLessonNumber() { return lessonNumber; }
    public void setLessonNumber(int lessonNumber) { this.lessonNumber = lessonNumber; }

    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }

    public String getNativeTitle() { return nativeTitle; }
    public void setNativeTitle(String nativeTitle) { this.nativeTitle = nativeTitle; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public int getEstimatedMinutes() { return estimatedMinutes; }
    public void setEstimatedMinutes(int estimatedMinutes) { this.estimatedMinutes = estimatedMinutes; }

    public int getVocabCount() { return vocabCount; }
    public void setVocabCount(int vocabCount) { this.vocabCount = vocabCount; }

    public int getGrammarCount() { return grammarCount; }
    public void setGrammarCount(int grammarCount) { this.grammarCount = grammarCount; }

    public int getQuizCount() { return quizCount; }
    public void setQuizCount(int quizCount) { this.quizCount = quizCount; }

    public int getMasteredCount() { return masteredCount; }
    public void setMasteredCount(int masteredCount) { this.masteredCount = masteredCount; }

    public int getProgressPercent() {
        return vocabCount > 0 ? (int) Math.round((masteredCount * 100.0) / vocabCount) : 0;
    }

    public String getSpeechLocale() {
        return "en-US";
    }
}
