<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Quiz - ${lesson.title}" scope="request"/>
<%@ include file="fragments/header.jsp" %>

<nav class="breadcrumb" aria-label="Breadcrumb">
    <a href="${pageContext.request.contextPath}/">Trang chủ</a>
    <span class="sep">/</span>
    <a href="${pageContext.request.contextPath}/lessons">Bài học</a>
    <span class="sep">/</span>
    <a href="${pageContext.request.contextPath}/lesson?id=${lesson.id}"><c:out value="${lesson.title}"/></a>
    <span class="sep">/</span>
    <span>Quiz Trắc nghiệm</span>
</nav>

<div class="section-head">
    <div>
        <span class="level-pill level-${lesson.levelCode}"><c:out value="${lesson.levelCode}"/> · Bài <c:out value="${lesson.lessonNumber}"/></span>
        <h1 class="section-title" style="margin-top:8px;">Kiểm tra nhanh: <c:out value="${lesson.title}"/></h1>
        <p class="section-sub">Mỗi câu trả lời đúng cộng +20 XP vào hồ sơ học tập của bạn.</p>
    </div>

    <select class="form-control" style="width:auto; min-width:220px;" data-nav-select="${pageContext.request.contextPath}/quiz" aria-label="Chọn bài Quiz">
        <c:forEach var="l" items="${allLessons}">
            <option value="${l.id}" ${l.id == lesson.id ? 'selected' : ''}>[<c:out value="${l.levelCode}"/>] Bài <c:out value="${l.lessonNumber}"/>: <c:out value="${l.title}"/></option>
        </c:forEach>
    </select>
</div>

<c:choose>
    <c:when test="${empty questions}">
        <div class="card" style="text-align:center; padding:44px;">Bài học này chưa có câu hỏi Quiz.</div>
    </c:when>
    <c:otherwise>
        <div class="quiz-status-bar">
            <div style="flex:1; min-width:200px;">
                <div style="display:flex; justify-content:space-between; font-size:0.86rem; font-weight:700;">
                    <span id="quiz-answered-count">0 / <c:out value="${questions.size()}"/> câu đã chọn</span>
                    <span>Thời gian: <code id="quiz-timer">00:00</code></span>
                </div>
                <div class="progress-bar" style="margin-top:6px;">
                    <div id="quiz-progress-fill" class="progress-fill" style="width:0%;"></div>
                </div>
            </div>
        </div>

        <form id="quiz-form" data-total="${questions.size()}" method="post" action="${pageContext.request.contextPath}/quiz">
            <input type="hidden" name="_csrf" value="<c:out value='${sessionScope.csrfToken}'/>">
            <input type="hidden" name="lessonId" value="${lesson.id}">

            <c:forEach var="q" items="${questions}" varStatus="st">
                <div class="card" style="margin-bottom:18px;">
                    <div style="font-weight:800; font-size:1.05rem; margin-bottom:8px;">
                        Câu <c:out value="${st.index + 1}"/>: <c:out value="${q.questionText}"/>
                    </div>
                    <label class="quiz-option">
                        <input type="radio" name="q_${q.id}" value="A" required>
                        <span><strong>A.</strong> <c:out value="${q.optionA}"/></span>
                    </label>
                    <label class="quiz-option">
                        <input type="radio" name="q_${q.id}" value="B">
                        <span><strong>B.</strong> <c:out value="${q.optionB}"/></span>
                    </label>
                    <label class="quiz-option">
                        <input type="radio" name="q_${q.id}" value="C">
                        <span><strong>C.</strong> <c:out value="${q.optionC}"/></span>
                    </label>
                    <label class="quiz-option">
                        <input type="radio" name="q_${q.id}" value="D">
                        <span><strong>D.</strong> <c:out value="${q.optionD}"/></span>
                    </label>
                </div>
            </c:forEach>

            <button type="submit" class="btn btn-primary">Nộp bài &amp; Chấm điểm</button>
        </form>
    </c:otherwise>
</c:choose>

<%@ include file="fragments/footer.jsp" %>
