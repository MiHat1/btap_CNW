package controller;

import model.bean.User;
import model.bo.AuthBO;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.SQLException;
import java.util.Optional;

@WebServlet(urlPatterns = {"/login", "/register", "/logout"})
public class AuthServlet extends HttpServlet {
    private final AuthBO authBO = new AuthBO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String path = req.getServletPath();
        if ("/login".equals(path)) {
            req.getRequestDispatcher("/WEB-INF/view/login.jsp").forward(req, resp);
        } else if ("/register".equals(path)) {
            req.getRequestDispatcher("/WEB-INF/view/register.jsp").forward(req, resp);
        } else {
            resp.sendRedirect(req.getContextPath() + "/");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String path = req.getServletPath();
        try {
            switch (path) {
                case "/login" -> handleLogin(req, resp);
                case "/register" -> handleRegister(req, resp);
                case "/logout" -> handleLogout(req, resp);
                default -> resp.sendRedirect(req.getContextPath() + "/");
            }
        } catch (SQLException e) {
            throw new ServletException("Lỗi xử lý xác thực tài khoản", e);
        }
    }

    private void handleLogin(HttpServletRequest req, HttpServletResponse resp) throws SQLException, ServletException, IOException {
        String identifier = req.getParameter("identifier");
        String password = req.getParameter("password");

        Optional<User> userOpt = authBO.authenticate(identifier, password);
        if (userOpt.isEmpty()) {
            req.setAttribute("error", "Email/Tên đăng nhập hoặc mật khẩu không chính xác.");
            req.setAttribute("identifier", identifier != null ? identifier.trim() : "");
            req.getRequestDispatcher("/WEB-INF/view/login.jsp").forward(req, resp);
            return;
        }

        HttpSession session = req.getSession(true);
        req.changeSessionId();
        session.setAttribute("currentUser", userOpt.get());

        String next = req.getParameter("next");
        if (next != null && next.startsWith("/") && !next.startsWith("//")) {
            resp.sendRedirect(req.getContextPath() + next);
        } else {
            resp.sendRedirect(req.getContextPath() + "/dashboard");
        }
    }

    private void handleRegister(HttpServletRequest req, HttpServletResponse resp) throws SQLException, ServletException, IOException {
        String error = authBO.registerUser(
                req.getParameter("username"),
                req.getParameter("email"),
                req.getParameter("fullName"),
                req.getParameter("password"),
                req.getParameter("targetLevel")
        );
        if (error != null) {
            req.setAttribute("error", error);
            req.getRequestDispatcher("/WEB-INF/view/register.jsp").forward(req, resp);
            return;
        }
        resp.sendRedirect(req.getContextPath() + "/login?registered=1");
    }

    private void handleLogout(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession(false);
        if (session != null) {
            session.invalidate();
        }
        resp.sendRedirect(req.getContextPath() + "/");
    }
}
