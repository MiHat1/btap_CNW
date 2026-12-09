package controller;

import model.bean.Lesson;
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
import java.util.List;

@WebServlet(urlPatterns = {"", "/home"})
public class HomeServlet extends HttpServlet {
    private final LessonBO lessonBO = new LessonBO();
    private final QuizBO quizBO = new QuizBO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            HttpSession session = req.getSession(false);
            User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
            Long userId = currentUser != null ? currentUser.getId() : null;

            List<Lesson> lessons = lessonBO.getLessons("ALL", null, userId);
            req.setAttribute("activeNav", "home");
            req.setAttribute("featuredLessons", lessons.size() > 6 ? lessons.subList(0, 6) : lessons);
            req.setAttribute("totalLessons", lessons.size());
            req.setAttribute("totalVocabs", lessonBO.countVocabularies());
            req.setAttribute("totalGrammars", lessonBO.countGrammars());
            req.setAttribute("totalQuestions", quizBO.countQuestions());
            req.setAttribute("firstLessonId", lessons.isEmpty() ? 1L : lessons.get(0).getId());
            req.getRequestDispatcher("/WEB-INF/view/index.jsp").forward(req, resp);
        } catch (SQLException e) {
            throw new ServletException("Không thể tải dữ liệu trang chủ", e);
        }
    }
}
