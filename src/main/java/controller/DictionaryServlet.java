package controller;

import model.bean.User;
import model.bean.Vocabulary;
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

@WebServlet(urlPatterns = {"/dictionary"})
public class DictionaryServlet extends HttpServlet {
    private final LessonBO lessonBO = new LessonBO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            req.setAttribute("activeNav", "dictionary");
            String keyword = req.getParameter("q") != null ? req.getParameter("q").trim() : "";
            String level = req.getParameter("level") != null && !req.getParameter("level").isBlank()
                    ? req.getParameter("level").trim().toUpperCase() : "ALL";
            String pos = req.getParameter("pos") != null && !req.getParameter("pos").isBlank()
                    ? req.getParameter("pos").trim() : "ALL";

            HttpSession session = req.getSession(false);
            User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
            Long userId = currentUser != null ? currentUser.getId() : null;

            List<Vocabulary> results = lessonBO.searchDictionary(keyword, level, pos, userId);

            req.setAttribute("searchQuery", keyword);
            req.setAttribute("selectedLevel", level);
            req.setAttribute("selectedPos", pos);
            req.setAttribute("availableLevels", LessonBO.CEFR_LEVELS);
            req.setAttribute("partsOfSpeech", LessonBO.PARTS_OF_SPEECH);
            req.setAttribute("vocabularies", results);
            req.setAttribute("totalFound", results.size());
            req.getRequestDispatcher("/WEB-INF/view/dictionary.jsp").forward(req, resp);
        } catch (SQLException e) {
            throw new ServletException("Không thể tra cứu từ điển", e);
        }
    }
}
