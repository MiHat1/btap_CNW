package controller;

import model.bean.Lesson;
import model.bean.QuizQuestion;
import model.bean.User;
import model.bo.LessonBO;
import model.bo.QuizBO;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.SQLException;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;

@WebServlet(urlPatterns = {"/quiz"})
public class QuizServlet extends HttpServlet {
    private final LessonBO lessonBO = new LessonBO();
    private final QuizBO quizBO = new QuizBO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            req.setAttribute("activeNav", "quiz");
            List<Lesson> allLessons = lessonBO.getAllLessons();
            String lessonParam = req.getParameter("lessonId");
            Optional<Lesson> lessonOpt = (lessonParam != null && !lessonParam.isBlank())
                    ? lessonBO.getLessonById(parseLong(lessonParam, -1L), null)
                    : lessonBO.getFirstLesson();

            if (lessonOpt.isEmpty()) {
                resp.sendRedirect(req.getContextPath() + "/lessons");
                return;
            }
            Lesson lesson = lessonOpt.get();
            req.setAttribute("allLessons", allLessons);
            req.setAttribute("lesson", lesson);
            req.setAttribute("questions", quizBO.getQuestionsByLesson(lesson.getId()));
            req.getRequestDispatcher("/WEB-INF/view/quiz.jsp").forward(req, resp);
        } catch (SQLException e) {
            throw new ServletException("Không thể tải bài kiểm tra Quiz", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            req.setAttribute("activeNav", "quiz");
            long lessonId = parseLong(req.getParameter("lessonId"), -1L);
            Optional<Lesson> lessonOpt = lessonBO.getLessonById(lessonId, null);
            if (lessonOpt.isEmpty()) {
                resp.sendRedirect(req.getContextPath() + "/lessons");
                return;
            }

            List<QuizQuestion> questions = quizBO.getQuestionsByLesson(lessonId);
            Map<Long, String> userAnswers = new HashMap<>();
            for (QuizQuestion q : questions) {
                String ans = req.getParameter("q_" + q.getId());
                userAnswers.put(q.getId(), ans != null ? ans.trim().toUpperCase() : "");
            }

            HttpSession session = req.getSession(false);
            User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
            int score = quizBO.gradeAndSaveAttempt(currentUser, lessonId, questions, userAnswers);
            if (currentUser != null) {
                session.setAttribute("currentUser", currentUser);
            }

            int total = questions.size();
            int percent = total > 0 ? (int) Math.round((score * 100.0) / total) : 0;

            req.setAttribute("lesson", lessonOpt.get());
            req.setAttribute("questions", questions);
            req.setAttribute("userAnswers", userAnswers);
            req.setAttribute("score", score);
            req.setAttribute("totalQuestions", total);
            req.setAttribute("scorePercent", percent);
            req.setAttribute("earnedXp", score * 20);
            req.getRequestDispatcher("/WEB-INF/view/quiz-result.jsp").forward(req, resp);
        } catch (SQLException e) {
            throw new ServletException("Không thể chấm điểm bài Quiz", e);
        }
    }

    private long parseLong(String value, long fallback) {
        try {
            return Long.parseLong(value);
        } catch (Exception e) {
            return fallback;
        }
    }
}
