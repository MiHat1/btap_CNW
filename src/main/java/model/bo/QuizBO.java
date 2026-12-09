package model.bo;

import model.bean.QuizAttempt;
import model.bean.QuizQuestion;
import model.bean.User;
import model.dao.QuizDAO;
import model.dao.UserDAO;

import java.sql.SQLException;
import java.util.List;
import java.util.Map;

public class QuizBO {
    private final QuizDAO quizDAO = new QuizDAO();
    private final UserDAO userDAO = new UserDAO();

    public List<QuizQuestion> getQuestionsByLesson(long lessonId) throws SQLException {
        return quizDAO.findByLessonId(lessonId);
    }

    public List<QuizQuestion> getAllQuestions() throws SQLException {
        return quizDAO.findAllWithLesson();
    }

    public void createQuestion(long lessonId, String questionText, String optionA, String optionB,
                               String optionC, String optionD, String correctOption, String explanation)
            throws SQLException {
        String correct = correctOption != null ? correctOption.trim().toUpperCase() : "A";
        if (!correct.matches("^[ABCD]$")) {
            correct = "A";
        }
        QuizQuestion q = new QuizQuestion();
        q.setLessonId(lessonId);
        q.setQuestionText(questionText.trim());
        q.setOptionA(optionA.trim());
        q.setOptionB(optionB.trim());
        q.setOptionC(optionC.trim());
        q.setOptionD(optionD.trim());
        q.setCorrectOption(correct);
        q.setExplanation(explanation != null ? explanation.trim() : "");
        quizDAO.createQuestion(q);
    }

    public void deleteQuestion(long id) throws SQLException {
        quizDAO.deleteQuestion(id);
    }

    public int gradeAndSaveAttempt(User currentUser, long lessonId, List<QuizQuestion> questions,
                                   Map<Long, String> userAnswers) throws SQLException {
        int score = 0;
        for (QuizQuestion q : questions) {
            String ans = userAnswers.getOrDefault(q.getId(), "");
            if (q.getCorrectOption().equalsIgnoreCase(ans)) {
                score++;
            }
        }
        int earnedXp = score * 20;
        if (currentUser != null && !questions.isEmpty()) {
            quizDAO.saveAttempt(currentUser.getId(), lessonId, score, questions.size());
            if (earnedXp > 0) {
                userDAO.addXp(currentUser.getId(), earnedXp);
                currentUser.setXpPoints(currentUser.getXpPoints() + earnedXp);
            }
        }
        return score;
    }

    public List<QuizAttempt> getRecentAttempts(long userId, int limit) throws SQLException {
        return quizDAO.findRecentByUserId(userId, limit);
    }

    public int countQuestions() throws SQLException {
        return quizDAO.countQuestionsAll();
    }

    public int countAttempts() throws SQLException {
        return quizDAO.countAttemptsAll();
    }
}
