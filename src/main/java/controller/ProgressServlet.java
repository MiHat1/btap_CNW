package controller;

import model.bean.User;
import model.bo.ProgressBO;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.SQLException;

@WebServlet(urlPatterns = {"/progress"})
public class ProgressServlet extends HttpServlet {
    private final ProgressBO progressBO = new ProgressBO();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
        if (currentUser == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        try {
            long vocabId = Long.parseLong(req.getParameter("vocabId"));
            long lessonId = Long.parseLong(req.getParameter("lessonId"));
            boolean mastered = "true".equalsIgnoreCase(req.getParameter("mastered"));

            progressBO.updateVocabProgress(currentUser, vocabId, mastered);
            session.setAttribute("currentUser", currentUser);

            String returnTo = req.getParameter("returnTo");
            if (returnTo != null && returnTo.startsWith("/") && !returnTo.startsWith("//")) {
                resp.sendRedirect(req.getContextPath() + returnTo);
            } else {
                String msg = mastered ? "vocab_mastered" : "vocab_unmastered";
                resp.sendRedirect(req.getContextPath() + "/lesson?id=" + lessonId + "&msg=" + msg + "#vocab-" + vocabId);
            }
        } catch (NumberFormatException | SQLException e) {
            throw new ServletException("Không thể cập nhật tiến độ học từ vựng", e);
        }
    }
}
