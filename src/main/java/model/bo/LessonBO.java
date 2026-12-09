package model.bo;

import model.bean.Grammar;
import model.bean.Lesson;
import model.bean.Vocabulary;
import model.dao.GrammarDAO;
import model.dao.LessonDAO;
import model.dao.VocabularyDAO;

import java.sql.SQLException;
import java.util.List;
import java.util.Optional;

public class LessonBO {
    public static final List<String> CEFR_LEVELS = List.of("A1", "A2", "B1", "B2", "C1");
    public static final List<String> PARTS_OF_SPEECH = List.of("Noun", "Verb", "Adjective", "Adverb", "Preposition");

    private final LessonDAO lessonDAO = new LessonDAO();
    private final VocabularyDAO vocabularyDAO = new VocabularyDAO();
    private final GrammarDAO grammarDAO = new GrammarDAO();

    public List<Lesson> getLessons(String levelCode, String keyword, Long userId) throws SQLException {
        return lessonDAO.findAll(levelCode, keyword, userId);
    }

    public List<Lesson> getAllLessons() throws SQLException {
        return lessonDAO.findAll("ALL", null, null);
    }

    public Optional<Lesson> getFirstLesson() throws SQLException {
        return lessonDAO.findFirst();
    }

    public Optional<Lesson> getLessonById(long id, Long userId) throws SQLException {
        return lessonDAO.findById(id, userId);
    }

    public List<Vocabulary> getVocabulariesByLesson(long lessonId, Long userId) throws SQLException {
        return vocabularyDAO.findByLessonId(lessonId, userId);
    }

    public List<Vocabulary> searchDictionary(String keyword, String levelCode, String partOfSpeech, Long userId)
            throws SQLException {
        return vocabularyDAO.search(keyword, levelCode, partOfSpeech, userId);
    }

    public List<Vocabulary> getAllVocabularies() throws SQLException {
        return vocabularyDAO.findAllWithLesson();
    }

    public List<Grammar> getGrammarsByLesson(long lessonId) throws SQLException {
        return grammarDAO.findByLessonId(lessonId);
    }

    public List<Grammar> getAllGrammars() throws SQLException {
        return grammarDAO.findAllWithLesson();
    }

    public int countLessons() throws SQLException {
        return lessonDAO.countAll();
    }

    public int countVocabularies() throws SQLException {
        return vocabularyDAO.countAll();
    }

    public int countGrammars() throws SQLException {
        return grammarDAO.countAll();
    }

    public void createLesson(String levelCode, int lessonNumber, String title, String nativeTitle,
                             String description, int estimatedMinutes) throws SQLException {
        Lesson lesson = buildLesson(0L, levelCode, lessonNumber, title, nativeTitle, description, estimatedMinutes);
        lessonDAO.createLesson(lesson);
    }

    public void updateLesson(long id, String levelCode, int lessonNumber, String title, String nativeTitle,
                             String description, int estimatedMinutes) throws SQLException {
        Lesson lesson = buildLesson(id, levelCode, lessonNumber, title, nativeTitle, description, estimatedMinutes);
        lessonDAO.updateLesson(lesson);
    }

    public void deleteLesson(long id) throws SQLException {
        lessonDAO.deleteLesson(id);
    }

    public void createVocabulary(long lessonId, String term, String reading, String phonetic,
                                 String meaningVi, String partOfSpeech, String exampleSentence, String exampleVi)
            throws SQLException {
        Vocabulary v = buildVocabulary(0L, lessonId, term, reading, phonetic, meaningVi, partOfSpeech, exampleSentence, exampleVi);
        vocabularyDAO.createVocabulary(v);
    }

    public void updateVocabulary(long id, long lessonId, String term, String reading, String phonetic,
                                 String meaningVi, String partOfSpeech, String exampleSentence, String exampleVi)
            throws SQLException {
        Vocabulary v = buildVocabulary(id, lessonId, term, reading, phonetic, meaningVi, partOfSpeech, exampleSentence, exampleVi);
        vocabularyDAO.updateVocabulary(v);
    }

    public void deleteVocabulary(long id) throws SQLException {
        vocabularyDAO.deleteVocabulary(id);
    }

    public void createGrammar(long lessonId, String pattern, String meaningVi, String explanation,
                              String exampleSentence, String exampleVi) throws SQLException {
        Grammar g = new Grammar();
        g.setLessonId(lessonId);
        g.setPattern(pattern.trim());
        g.setMeaningVi(meaningVi.trim());
        g.setExplanation(explanation.trim());
        g.setExampleSentence(exampleSentence.trim());
        g.setExampleVi(exampleVi.trim());
        grammarDAO.createGrammar(g);
    }

    public void deleteGrammar(long id) throws SQLException {
        grammarDAO.deleteGrammar(id);
    }

    private Lesson buildLesson(long id, String levelCode, int lessonNumber, String title, String nativeTitle,
                               String description, int estimatedMinutes) {
        String level = levelCode != null ? levelCode.trim().toUpperCase() : "A1";
        if (!CEFR_LEVELS.contains(level)) {
            level = "A1";
        }
        Lesson lesson = new Lesson();
        lesson.setId(id);
        lesson.setLevelCode(level);
        lesson.setLessonNumber(lessonNumber);
        lesson.setTitle(title.trim());
        lesson.setNativeTitle(nativeTitle.trim());
        lesson.setDescription(description.trim());
        lesson.setEstimatedMinutes(estimatedMinutes);
        return lesson;
    }

    private Vocabulary buildVocabulary(long id, long lessonId, String term, String reading, String phonetic,
                                       String meaningVi, String partOfSpeech, String exampleSentence, String exampleVi) {
        Vocabulary v = new Vocabulary();
        v.setId(id);
        v.setLessonId(lessonId);
        v.setTerm(term.trim());
        v.setReading(reading.trim());
        v.setPhonetic(phonetic != null ? phonetic.trim() : "");
        v.setMeaningVi(meaningVi.trim());
        v.setPartOfSpeech(partOfSpeech != null && !partOfSpeech.isBlank() ? partOfSpeech.trim() : "Noun");
        v.setExampleSentence(exampleSentence != null ? exampleSentence.trim() : "");
        v.setExampleVi(exampleVi != null ? exampleVi.trim() : "");
        return v;
    }
}
