<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Kết quả Quiz - EnglishHub" scope="request"/>
<%@ include file="fragments/header.jsp" %>

<div class="card" style="text-align:center; padding:38px; margin-bottom:28px;">
    <span class="level-pill level-${lesson.levelCode}"><c:out value="${lesson.levelCode}"/> · <c:out value="${lesson.title}"/></span>
    <h1 class="section-title" style="font-size:2.2rem; margin-top:14px;">
        <c:out value="${score}"/> / <c:out value="${totalQuestions}"/> câu đúng (<c:out value="${scorePercent}"/>%)
    </h1>
    <div style="max-width:340px; margin:12px auto;">
        <div class="progress-bar"><div class="progress-fill" style="width:${scorePercent}%;"></div></div>
    </div>
    <p class="section-sub" style="margin-top:10px;">
        <c:choose>
            <c:when test="${not empty sessionScope.currentUser}">
                Bạn nhận được <strong>+<c:out value="${earnedXp}"/> XP</strong> và kết quả đã được lưu vào Dashboard!
            </c:when>
            <c:otherwise>
                Đăng nhập để lưu lịch sử làm bài và tích lũy điểm XP.
            </c:otherwise>
        </c:choose>
    </p>
    <div style="margin-top:20px; display:flex; justify-content:center; gap:10px; flex-wrap:wrap;">
        <a href="${pageContext.request.contextPath}/quiz?lessonId=${lesson.id}" class="btn btn-primary btn-sm">Làm lại Quiz</a>
        <a href="${pageContext.request.contextPath}/lesson?id=${lesson.id}" class="btn btn-outline btn-sm">Ôn lại bài học</a>
        <c:if test="${not empty sessionScope.currentUser}">
            <a href="${pageContext.request.contextPath}/dashboard" class="btn btn-outline btn-sm">Xem Dashboard</a>
        </c:if>
    </div>
</div>

<h2 class="section-title" style="font-size:1.25rem; margin-bottom:14px;">Giải thích chi tiết</h2>
<c:forEach var="q" items="${questions}" varStatus="st">
    <c:set var="picked" value="${userAnswers[q.id]}"/>
    <c:set var="isCorrect" value="${picked == q.correctOption}"/>
    <div class="card" style="margin-bottom:14px; border-left:4px solid ${isCorrect ? 'var(--success)' : 'var(--danger)'};">
        <div style="font-weight:700;">Câu <c:out value="${st.index + 1}"/>: <c:out value="${q.questionText}"/></div>
        <div style="margin-top:6px; font-size:0.92rem;">
            Bạn chọn: <strong style="color:${isCorrect ? 'var(--success)' : 'var(--danger)'};"><c:out value="${empty picked ? 'Chưa chọn' : picked}"/></strong> ·
            Đáp án đúng: <strong style="color:var(--success);"><c:out value="${q.correctOption}"/></strong>
        </div>
        <c:if test="${not empty q.explanation}">
            <p style="margin-top:6px; color:var(--text-muted); font-size:0.9rem;"><c:out value="${q.explanation}"/></p>
        </c:if>
    </div>
</c:forEach>

<%@ include file="fragments/footer.jsp" %>
