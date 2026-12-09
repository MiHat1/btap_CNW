<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
</main>
<footer class="footer">
    <div class="container footer-inner">
        <div>
            <strong>EnglishHub</strong> — Nền tảng học Tiếng Anh chuẩn CEFR (A1-C1) · Kiến trúc MVC Servlet/JSP
        </div>
        <div style="display:flex; gap:14px; flex-wrap:wrap;">
            <a href="${pageContext.request.contextPath}/lessons">Bài học</a>
            <a href="${pageContext.request.contextPath}/dictionary">Từ điển</a>
            <a href="${pageContext.request.contextPath}/listening">Luyện nghe</a>
            <a href="${pageContext.request.contextPath}/health">Health Check</a>
        </div>
    </div>
</footer>
<script src="${pageContext.request.contextPath}/assets/js/app.js"></script>
</body>

</html>