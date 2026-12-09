package controller;

import model.bean.User;
import model.bo.AuthBO;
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

@WebServlet(urlPatterns = {"/profile"})
public class ProfileServlet extends HttpServlet {
    private final AuthBO authBO = new AuthBO();
    private final ProgressBO progressBO = new ProgressBO();
    private final LessonBO lessonBO = new LessonBO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User sessionUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
        if (sessionUser == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        try {
            req.setAttribute("activeNav", "profile");
            User freshUser = authBO.getFreshUser(sessionUser);
            session.setAttribute("currentUser", freshUser);

            int masteredCount = progressBO.countMastered(freshUser.getId());
            int totalVocabs = lessonBO.countVocabularies();
            req.setAttribute("availableLevels", LessonBO.CEFR_LEVELS);
            req.setAttribute("masteredCount", masteredCount);
            req.setAttribute("totalVocabs", totalVocabs);
            req.getRequestDispatcher("/WEB-INF/view/profile.jsp").forward(req, resp);
        } catch (SQLException e) {
            throw new ServletException("Không thể tải hồ sơ cá nhân", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User sessionUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
        if (sessionUser == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String action = req.getParameter("action");
        try {
            if ("updateProfile".equals(action)) {
                String error = authBO.updateProfile(
                        sessionUser,
                        req.getParameter("fullName"),
                        req.getParameter("targetLevel")
                );
                if (error != null) {
                    req.setAttribute("error", error);
                    doGet(req, resp);
                    return;
                }
                session.setAttribute("currentUser", sessionUser);
                resp.sendRedirect(req.getContextPath() + "/profile?msg=profile_updated");
            } else if ("changePassword".equals(action)) {
                String error = authBO.changePassword(
                        sessionUser.getId(),
                        req.getParameter("currentPassword"),
                        req.getParameter("newPassword"),
                        req.getParameter("confirmPassword")
                );
                if (error != null) {
                    req.setAttribute("pwdError", error);
                    doGet(req, resp);
                    return;
                }
                resp.sendRedirect(req.getContextPath() + "/profile?msg=password_changed");
            } else {
                resp.sendRedirect(req.getContextPath() + "/profile");
            }
        } catch (SQLException e) {
            throw new ServletException("Không thể cập nhật hồ sơ cá nhân", e);
        }
    }
}
