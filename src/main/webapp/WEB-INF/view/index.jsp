<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="EnglishHub - Học Tiếng Anh Chuẩn Lộ Trình CEFR" scope="request"/>
<%@ include file="fragments/header.jsp" %>

<section class="hero">
    <div>
        <span class="hero-badge">Lộ trình Tiếng Anh CEFR A1 → C1 · Chuẩn MVC Servlet/JSP</span>
        <h1>Làm chủ Tiếng Anh từ <span style="color:var(--primary);">A1 giao tiếp</span> đến môi trường chuyên nghiệp.</h1>
        <p>Hệ thống học toàn diện gồm Từ vựng kèm phiên âm IPA, phát âm chuẩn Mỹ/Anh (US/UK), Ngữ pháp cô đọng, Flashcard 3D, Luyện nghe chép chính tả và Quiz chấm điểm tích lũy XP.</p>

        <div class="hero-cta">
            <a href="${pageContext.request.contextPath}/lessons" class="btn btn-primary">Khám phá bài học</a>
            <a href="${pageContext.request.contextPath}/dictionary" class="btn btn-outline">Tra cứu từ điển</a>
            <a href="${pageContext.request.contextPath}/listening?lessonId=${firstLessonId}" class="btn btn-outline">Luyện nghe ngay</a>
        </div>
    </div>

    <div class="hero-stats">
        <div class="stat-card">
            <div class="stat-value"><c:out value="${totalLessons}"/></div>
            <div class="stat-label">Bài học chuẩn CEFR A1–C1</div>
        </div>
        <div class="stat-card">
            <div class="stat-value"><c:out value="${totalVocabs}"/></div>
            <div class="stat-label">Từ vựng kèm IPA &amp; ví dụ</div>
        </div>
        <div class="stat-card">
            <div class="stat-value"><c:out value="${totalGrammars}"/></div>
            <div class="stat-label">Cấu trúc ngữ pháp trọng tâm</div>
        </div>
        <div class="stat-card">
            <div class="stat-value"><c:out value="${totalQuestions}"/></div>
            <div class="stat-label">Câu hỏi Quiz có giải thích</div>
        </div>
    </div>
</section>

<section style="margin-bottom:40px;">
    <div class="section-head">
        <div>
            <h2 class="section-title">Phương pháp học toàn diện 4 kỹ năng</h2>
            <p class="section-sub">Kết hợp học chủ động, ghi nhớ sâu và kiểm tra thực tế trên cùng một nền tảng.</p>
        </div>
    </div>
    <div class="grid-4">
        <a href="${pageContext.request.contextPath}/lessons" class="card card-hover feature-card">
            <div class="feature-icon">
                <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M4 19.5A2.5 2.5 0 0 1 6.5 17H20"/><path d="M6.5 2H20v20H6.5A2.5 2.5 0 0 1 4 19.5v-15A2.5 2.5 0 0 1 6.5 2z"/></svg>
            </div>
            <strong>Lộ trình A1 → C1</strong>
            <span class="section-sub" style="font-size:0.86rem;">Phân cấp rõ ràng theo chuẩn châu Âu CEFR kèm thanh tiến độ từng bài.</span>
        </a>
        <a href="${pageContext.request.contextPath}/flashcards" class="card card-hover feature-card">
            <div class="feature-icon">
                <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="2" y="4" width="20" height="16" rx="2"/><path d="M2 10h20"/></svg>
            </div>
            <strong>Flashcard 3D</strong>
            <span class="section-sub" style="font-size:0.86rem;">Lật thẻ tương tác, trộn ngẫu nhiên, hỗ trợ phím tắt và phát âm US/UK.</span>
        </a>
        <a href="${pageContext.request.contextPath}/listening" class="card card-hover feature-card">
            <div class="feature-icon">
                <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M3 18v-6a9 9 0 0 1 18 0v6"/><path d="M21 19a2 2 0 0 1-2 2h-1a2 2 0 0 1-2-2v-3a2 2 0 0 1 2-2h3zM3 19a2 2 0 0 0 2 2h1a2 2 0 0 0 2-2v-3a2 2 0 0 0-2-2H3z"/></svg>
            </div>
            <strong>Luyện Nghe Chính tả</strong>
            <span class="section-sub" style="font-size:0.86rem;">Nghe từ hoặc cả câu ở tốc độ thường/chậm, gõ lại và chấm độ chính xác.</span>
        </a>
        <a href="${pageContext.request.contextPath}/dictionary" class="card card-hover feature-card">
            <div class="feature-icon">
                <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/></svg>
            </div>
            <strong>Từ điển Tra cứu</strong>
            <span class="section-sub" style="font-size:0.86rem;">Tìm nhanh theo từ tiếng Anh, nghĩa tiếng Việt, lọc cấp độ và từ loại.</span>
        </a>
    </div>
</section>

<section>
    <div class="section-head">
        <div>
            <h2 class="section-title">Bài học nổi bật — Tiếng Anh (CEFR)</h2>
            <p class="section-sub">Bắt đầu ngay từ trình độ phù hợp với mục tiêu của bạn.</p>
        </div>
        <a href="${pageContext.request.contextPath}/lessons" class="btn btn-outline btn-sm">Xem tất cả <c:out value="${totalLessons}"/> bài học →</a>
    </div>

    <div class="grid-2">
        <c:forEach var="lesson" items="${featuredLessons}">
            <article class="card card-hover">
                <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:10px;">
                    <span class="level-pill level-${lesson.levelCode}"><c:out value="${lesson.levelCode}"/> · Bài <c:out value="${lesson.lessonNumber}"/></span>
                    <span style="font-size:0.84rem; color:var(--text-muted);"><c:out value="${lesson.estimatedMinutes}"/> phút</span>
                </div>
                <h3 style="font-size:1.15rem; margin-bottom:4px;"><c:out value="${lesson.title}"/></h3>
                <div style="color:var(--primary); font-weight:600; font-size:0.93rem; margin-bottom:8px;"><c:out value="${lesson.nativeTitle}"/></div>
                <p style="color:var(--text-muted); font-size:0.91rem; margin-bottom:14px;"><c:out value="${lesson.description}"/></p>

                <c:if test="${not empty sessionScope.currentUser && lesson.vocabCount > 0}">
                    <div style="margin-bottom:14px;">
                        <div style="display:flex; justify-content:space-between; font-size:0.8rem; color:var(--text-muted);">
                            <span>Tiến độ từ vựng</span>
                            <strong><c:out value="${lesson.masteredCount}"/>/<c:out value="${lesson.vocabCount}"/> (<c:out value="${lesson.progressPercent}"/>%)</strong>
                        </div>
                        <div class="progress-bar"><div class="progress-fill" style="width:${lesson.progressPercent}%;"></div></div>
                    </div>
                </c:if>

                <div style="display:flex; justify-content:space-between; align-items:center; gap:8px; flex-wrap:wrap;">
                    <span style="font-size:0.83rem; color:var(--text-muted);">
                        <c:out value="${lesson.vocabCount}"/> từ · <c:out value="${lesson.grammarCount}"/> ngữ pháp · <c:out value="${lesson.quizCount}"/> quiz
                    </span>
                    <a href="${pageContext.request.contextPath}/lesson?id=${lesson.id}" class="btn btn-primary btn-sm">Học ngay</a>
                </div>
            </article>
        </c:forEach>
    </div>
</section>

<%@ include file="fragments/footer.jsp" %>
