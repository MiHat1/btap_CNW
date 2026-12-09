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
import java.util.Optional;

@WebServlet(urlPatterns = {"/lessons", "/lesson"})
public class LessonServlet extends HttpServlet {
    private final LessonBO lessonBO = new LessonBO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            req.setAttribute("activeNav", "lessons");
            HttpSession session = req.getSession(false);
            User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
            Long userId = currentUser != null ? currentUser.getId() : null;

            if ("/lesson".equals(req.getServletPath())) {
                showLessonDetail(req, resp, userId);
            } else {
                String level = req.getParameter("level");
                if (level == null || level.isBlank()) {
                    level = "ALL";
                }
                String keyword = req.getParameter("q");
                if (keyword == null) {
                    keyword = "";
                }
                req.setAttribute("availableLevels", LessonBO.CEFR_LEVELS);
                req.setAttribute("selectedLevel", level.toUpperCase());
                req.setAttribute("searchQuery", keyword.trim());
                req.setAttribute("lessons", lessonBO.getLessons(level, keyword, userId));
                req.getRequestDispatcher("/WEB-INF/view/lessons.jsp").forward(req, resp);
            }
        } catch (SQLException e) {
            throw new ServletException("Không thể tải danh sách bài học", e);
        }
    }

    private void showLessonDetail(HttpServletRequest req, HttpServletResponse resp, Long userId)
            throws SQLException, ServletException, IOException {
        long lessonId = parseLong(req.getParameter("id"), -1L);
        Optional<Lesson> lessonOpt = lessonBO.getLessonById(lessonId, userId);
        if (lessonOpt.isEmpty()) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND, "Không tìm thấy bài học Tiếng Anh.");
            return;
        }

        req.setAttribute("lesson", lessonOpt.get());
        req.setAttribute("vocabularies", lessonBO.getVocabulariesByLesson(lessonId, userId));
        req.setAttribute("grammars", lessonBO.getGrammarsByLesson(lessonId));
        req.getRequestDispatcher("/WEB-INF/view/lesson-detail.jsp").forward(req, resp);
    }

    private long parseLong(String value, long fallback) {
        try {
            return Long.parseLong(value);
        } catch (Exception e) {
            return fallback;
        }
    }
}
