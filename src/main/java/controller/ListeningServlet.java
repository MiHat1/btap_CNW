package controller;

import model.bean.Lesson;
import model.bean.User;
import model.bo.LessonBO;
import model.bo.ProgressBO;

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

@WebServlet(urlPatterns = {"/listening"})
public class ListeningServlet extends HttpServlet {
    private final LessonBO lessonBO = new LessonBO();
    private final ProgressBO progressBO = new ProgressBO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            req.setAttribute("activeNav", "listening");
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
            HttpSession session = req.getSession(false);
            User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
            Long userId = currentUser != null ? currentUser.getId() : null;

            req.setAttribute("allLessons", allLessons);
            req.setAttribute("lesson", lesson);
            req.setAttribute("vocabularies", lessonBO.getVocabulariesByLesson(lesson.getId(), userId));
            req.getRequestDispatcher("/WEB-INF/view/listening.jsp").forward(req, resp);
        } catch (SQLException e) {
            throw new ServletException("Không thể tải trang luyện nghe", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
        long lessonId = parseLong(req.getParameter("lessonId"), 1L);
        int correctCount = (int) parseLong(req.getParameter("correctCount"), 0L);

        try {
            if (currentUser != null && correctCount > 0) {
                int xp = progressBO.awardListeningXp(currentUser, correctCount);
                session.setAttribute("currentUser", currentUser);
                resp.sendRedirect(req.getContextPath() + "/listening?lessonId=" + lessonId + "&msg=listening_xp&xp=" + xp);
            } else {
                resp.sendRedirect(req.getContextPath() + "/listening?lessonId=" + lessonId);
            }
        } catch (SQLException e) {
            throw new ServletException("Không thể lưu điểm luyện nghe", e);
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
