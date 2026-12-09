package config;

import model.util.CsrfUtil;
import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.FilterConfig;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.servlet.annotation.WebFilter;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import java.io.IOException;

/**
 * Ensures every session has a CSRF token and validates it on all state-changing POST requests.
 */
@WebFilter("/*")
public class CsrfFilter implements Filter {

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {
    }

    @Override
    public void destroy() {
    }

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse resp = (HttpServletResponse) response;

        String uri = req.getRequestURI();
        if (uri.startsWith(req.getContextPath() + "/assets/") || uri.endsWith("/health")) {
            chain.doFilter(request, response);
            return;
        }

        HttpSession session = req.getSession(true);
        CsrfUtil.getOrCreateToken(session);

        if ("POST".equalsIgnoreCase(req.getMethod())) {
            String submittedToken = req.getParameter(CsrfUtil.PARAM_NAME);
            if (!CsrfUtil.isValid(session, submittedToken)) {
                resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Invalid or missing CSRF token.");
                return;
            }
        }

        chain.doFilter(request, response);
    }
}
