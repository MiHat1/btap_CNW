package controller;

import config.DBConnectionPool;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import java.io.IOException;

@WebServlet(urlPatterns = {"/health"})
public class HealthCheckServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        boolean dbHealthy = DBConnectionPool.isHealthy();
        String nodeName = System.getenv().getOrDefault("NODE_NAME", "local-tomcat");

        resp.setContentType("application/json; charset=UTF-8");
        resp.setHeader("X-App-Node", nodeName);
        resp.setStatus(dbHealthy ? HttpServletResponse.SC_OK : HttpServletResponse.SC_SERVICE_UNAVAILABLE);

        String json = String.format(
                "{\"status\":\"%s\",\"node\":\"%s\",\"dbHealthy\":%b,\"pool\":\"%s\"}",
                dbHealthy ? "UP" : "DOWN",
                nodeName,
                dbHealthy,
                DBConnectionPool.getPoolStats()
        );
        resp.getWriter().write(json);
    }
}
