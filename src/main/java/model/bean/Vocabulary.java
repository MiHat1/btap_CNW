package model.bean;

import java.io.Serializable;

public class Vocabulary implements Serializable {
    private static final long serialVersionUID = 1L;

    private long id;
    private long lessonId;
    private String lessonTitle;
    private String levelCode;
    private String term;
    private String reading;   // IPA pronunciation
    private String phonetic;  // Stress guide
    private String meaningVi;
    private String partOfSpeech;
    private String exampleSentence;
    private String exampleVi;
    private boolean mastered;

    public long getId() { return id; }
    public void setId(long id) { this.id = id; }

    public long getLessonId() { return lessonId; }
    public void setLessonId(long lessonId) { this.lessonId = lessonId; }

    public String getLessonTitle() { return lessonTitle; }
    public void setLessonTitle(String lessonTitle) { this.lessonTitle = lessonTitle; }

    public String getLevelCode() { return levelCode; }
    public void setLevelCode(String levelCode) { this.levelCode = levelCode; }

    public String getTerm() { return term; }
    public void setTerm(String term) { this.term = term; }

    public String getReading() { return reading; }
    public void setReading(String reading) { this.reading = reading; }

    public String getPhonetic() { return phonetic; }
    public void setPhonetic(String phonetic) { this.phonetic = phonetic; }

    public String getMeaningVi() { return meaningVi; }
    public void setMeaningVi(String meaningVi) { this.meaningVi = meaningVi; }

    public String getPartOfSpeech() { return partOfSpeech; }
    public void setPartOfSpeech(String partOfSpeech) { this.partOfSpeech = partOfSpeech; }

    public String getExampleSentence() { return exampleSentence; }
    public void setExampleSentence(String exampleSentence) { this.exampleSentence = exampleSentence; }

    public String getExampleVi() { return exampleVi; }
    public void setExampleVi(String exampleVi) { this.exampleVi = exampleVi; }

    public boolean isMastered() { return mastered; }
    public void setMastered(boolean mastered) { this.mastered = mastered; }

    public String getSpeakText() {
        return term;
    }

    public String getSpeechLocale() {
        return "en-US";
    }
}
