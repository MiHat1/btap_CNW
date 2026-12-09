package controller;

import config.DBConnectionPool;
import model.bo.AuthBO;
import model.bo.LessonBO;
import model.bo.QuizBO;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;

@WebServlet(urlPatterns = {"/admin"})
public class AdminServlet extends HttpServlet {
    private final LessonBO lessonBO = new LessonBO();
    private final QuizBO quizBO = new QuizBO();
    private final AuthBO authBO = new AuthBO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            req.setAttribute("activeNav", "admin");
            String tab = req.getParameter("tab");
            if (tab == null || !tab.matches("^(lessons|vocabs|grammars|quizzes)$")) {
                tab = "lessons";
            }

            req.setAttribute("activeTab", tab);
            req.setAttribute("availableLevels", LessonBO.CEFR_LEVELS);
            req.setAttribute("partsOfSpeech", LessonBO.PARTS_OF_SPEECH);
            req.setAttribute("lessons", lessonBO.getAllLessons());
            req.setAttribute("vocabularies", lessonBO.getAllVocabularies());
            req.setAttribute("grammars", lessonBO.getAllGrammars());
            req.setAttribute("questions", quizBO.getAllQuestions());

            req.setAttribute("statUsers", authBO.countUsers());
            req.setAttribute("statLessons", lessonBO.countLessons());
            req.setAttribute("statVocabs", lessonBO.countVocabularies());
            req.setAttribute("statGrammars", lessonBO.countGrammars());
            req.setAttribute("statQuestions", quizBO.countQuestions());
            req.setAttribute("statAttempts", quizBO.countAttempts());

            req.setAttribute("poolStats", DBConnectionPool.getPoolStats());
            req.setAttribute("nodeName", System.getenv().getOrDefault("NODE_NAME", "local-tomcat"));
            req.getRequestDispatcher("/WEB-INF/view/admin.jsp").forward(req, resp);
        } catch (SQLException e) {
            throw new ServletException("Không thể tải trang quản trị", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = req.getParameter("action");
        String redirectTab = "lessons";
        try {
            switch (action != null ? action : "") {
                case "createLesson" -> {
                    redirectTab = "lessons";
                    lessonBO.createLesson(
                            req.getParameter("levelCode"),
                            Integer.parseInt(req.getParameter("lessonNumber")),
                            req.getParameter("title"),
                            req.getParameter("nativeTitle"),
                            req.getParameter("description"),
                            Integer.parseInt(req.getParameter("estimatedMinutes"))
                    );
                    resp.sendRedirect(req.getContextPath() + "/admin?tab=lessons&msg=lesson_created");
                }
                case "updateLesson" -> {
                    redirectTab = "lessons";
                    lessonBO.updateLesson(
                            Long.parseLong(req.getParameter("id")),
                            req.getParameter("levelCode"),
                            Integer.parseInt(req.getParameter("lessonNumber")),
                            req.getParameter("title"),
                            req.getParameter("nativeTitle"),
                            req.getParameter("description"),
                            Integer.parseInt(req.getParameter("estimatedMinutes"))
                    );
                    resp.sendRedirect(req.getContextPath() + "/admin?tab=lessons&msg=lesson_updated");
                }
                case "deleteLesson" -> {
                    redirectTab = "lessons";
                    lessonBO.deleteLesson(Long.parseLong(req.getParameter("id")));
                    resp.sendRedirect(req.getContextPath() + "/admin?tab=lessons&msg=lesson_deleted");
                }
                case "createVocab" -> {
                    redirectTab = "vocabs";
                    lessonBO.createVocabulary(
                            Long.parseLong(req.getParameter("lessonId")),
                            req.getParameter("term"),
                            req.getParameter("reading"),
                            req.getParameter("phonetic"),
                            req.getParameter("meaningVi"),
                            req.getParameter("partOfSpeech"),
                            req.getParameter("exampleSentence"),
                            req.getParameter("exampleVi")
                    );
                    resp.sendRedirect(req.getContextPath() + "/admin?tab=vocabs&msg=vocab_created");
                }
                case "updateVocab" -> {
                    redirectTab = "vocabs";
                    lessonBO.updateVocabulary(
                            Long.parseLong(req.getParameter("id")),
                            Long.parseLong(req.getParameter("lessonId")),
                            req.getParameter("term"),
                            req.getParameter("reading"),
                            req.getParameter("phonetic"),
                            req.getParameter("meaningVi"),
                            req.getParameter("partOfSpeech"),
                            req.getParameter("exampleSentence"),
                            req.getParameter("exampleVi")
                    );
                    resp.sendRedirect(req.getContextPath() + "/admin?tab=vocabs&msg=vocab_updated");
                }
                case "deleteVocab" -> {
                    redirectTab = "vocabs";
                    lessonBO.deleteVocabulary(Long.parseLong(req.getParameter("id")));
                    resp.sendRedirect(req.getContextPath() + "/admin?tab=vocabs&msg=vocab_deleted");
                }
                case "createGrammar" -> {
                    redirectTab = "grammars";
                    lessonBO.createGrammar(
                            Long.parseLong(req.getParameter("lessonId")),
                            req.getParameter("pattern"),
                            req.getParameter("meaningVi"),
                            req.getParameter("explanation"),
                            req.getParameter("exampleSentence"),
                            req.getParameter("exampleVi")
                    );
                    resp.sendRedirect(req.getContextPath() + "/admin?tab=grammars&msg=grammar_created");
                }
                case "deleteGrammar" -> {
                    redirectTab = "grammars";
                    lessonBO.deleteGrammar(Long.parseLong(req.getParameter("id")));
                    resp.sendRedirect(req.getContextPath() + "/admin?tab=grammars&msg=grammar_deleted");
                }
                case "createQuiz" -> {
                    redirectTab = "quizzes";
                    quizBO.createQuestion(
                            Long.parseLong(req.getParameter("lessonId")),
                            req.getParameter("questionText"),
                            req.getParameter("optionA"),
                            req.getParameter("optionB"),
                            req.getParameter("optionC"),
                            req.getParameter("optionD"),
                            req.getParameter("correctOption"),
                            req.getParameter("explanation")
                    );
                    resp.sendRedirect(req.getContextPath() + "/admin?tab=quizzes&msg=quiz_created");
                }
                case "deleteQuiz" -> {
                    redirectTab = "quizzes";
                    quizBO.deleteQuestion(Long.parseLong(req.getParameter("id")));
                    resp.sendRedirect(req.getContextPath() + "/admin?tab=quizzes&msg=quiz_deleted");
                }
                default -> resp.sendRedirect(req.getContextPath() + "/admin");
            }
        } catch (Exception e) {
            req.setAttribute("error", "Không thể xử lý yêu cầu: " + e.getMessage());
            req.setAttribute("activeTab", redirectTab);
            doGet(req, resp);
        }
    }
}
