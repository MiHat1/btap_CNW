package controller;

import model.bean.Lesson;
import model.bean.User;
import model.bo.LessonBO;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;
import java.util.Optional;

@WebServlet(urlPatterns = {"/flashcards"})
public class FlashcardServlet extends HttpServlet {
    private final LessonBO lessonBO = new LessonBO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            req.setAttribute("activeNav", "flashcards");
            HttpSession session = req.getSession(false);
            User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
            Long userId = currentUser != null ? currentUser.getId() : null;

            List<Lesson> allLessons = lessonBO.getAllLessons();
            String lessonParam = req.getParameter("lessonId");
            Optional<Lesson> lessonOpt = (lessonParam != null && !lessonParam.isBlank())
                    ? lessonBO.getLessonById(parseLong(lessonParam, -1L), userId)
                    : lessonBO.getFirstLesson();

            if (lessonOpt.isEmpty()) {
                resp.sendRedirect(req.getContextPath() + "/lessons");
                return;
            }

            Lesson lesson = lessonOpt.get();
            req.setAttribute("allLessons", allLessons);
            req.setAttribute("lesson", lesson);
            req.setAttribute("vocabularies", lessonBO.getVocabulariesByLesson(lesson.getId(), userId));
            req.getRequestDispatcher("/WEB-INF/view/flashcards.jsp").forward(req, resp);
        } catch (SQLException e) {
            throw new ServletException("Không thể tải dữ liệu Flashcard", e);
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
