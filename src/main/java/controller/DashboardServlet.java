package controller;

import model.bean.User;
import model.bo.AuthBO;
import model.bo.LessonBO;
import model.bo.ProgressBO;
import model.bo.QuizBO;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.SQLException;

@WebServlet(urlPatterns = {"/dashboard"})
public class DashboardServlet extends HttpServlet {
    private final AuthBO authBO = new AuthBO();
    private final ProgressBO progressBO = new ProgressBO();
    private final LessonBO lessonBO = new LessonBO();
    private final QuizBO quizBO = new QuizBO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User sessionUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
        if (sessionUser == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        try {
            req.setAttribute("activeNav", "dashboard");
            User freshUser = authBO.getFreshUser(sessionUser);
            session.setAttribute("currentUser", freshUser);

            int masteredCount = progressBO.countMastered(freshUser.getId());
            int totalVocabs = lessonBO.countVocabularies();
            int masteryPercent = progressBO.calculateMasteryPercent(masteredCount, totalVocabs);

            req.setAttribute("masteredCount", masteredCount);
            req.setAttribute("totalVocabs", totalVocabs);
            req.setAttribute("masteryPercent", masteryPercent);
            req.setAttribute("recentAttempts", quizBO.getRecentAttempts(freshUser.getId(), 10));
            req.setAttribute("recommendedLessons", lessonBO.getLessons("ALL", null, freshUser.getId()));
            req.getRequestDispatcher("/WEB-INF/view/dashboard.jsp").forward(req, resp);
        } catch (SQLException e) {
            throw new ServletException("Không thể tải dữ liệu Dashboard", e);
        }
    }
}
