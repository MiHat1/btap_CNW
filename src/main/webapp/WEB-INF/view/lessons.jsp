<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Danh sách Bài học CEFR - EnglishHub" scope="request"/>
<%@ include file="fragments/header.jsp" %>

<div class="section-head">
    <div>
        <h1 class="section-title">Lộ trình Tiếng Anh (CEFR A1–C1)</h1>
        <p class="section-sub">Chọn cấp độ hoặc tìm chủ đề bạn muốn học. Mỗi bài gồm Từ vựng IPA, Ngữ pháp, Flashcard, Luyện nghe và Quiz.</p>
    </div>
</div>

<div class="toolbar">
    <form method="get" action="${pageContext.request.contextPath}/lessons" class="search-form">
        <input type="hidden" name="level" value="<c:out value='${selectedLevel}'/>">
        <input type="text" name="q" class="form-control" value="<c:out value='${searchQuery}'/>"
               placeholder="Tìm bài học theo chủ đề (VD: Meetings, Travel, Present Perfect...)">
        <button type="submit" class="btn btn-primary btn-sm">Tìm</button>
        <c:if test="${not empty searchQuery}">
            <a href="${pageContext.request.contextPath}/lessons?level=${selectedLevel}" class="btn btn-outline btn-sm">Xóa</a>
        </c:if>
    </form>

    <div class="filter-bar">
        <a href="${pageContext.request.contextPath}/lessons?level=ALL&q=${searchQuery}" class="filter-chip ${selectedLevel == 'ALL' ? 'active' : ''}">Tất cả</a>
        <c:forEach var="lvl" items="${availableLevels}">
            <a href="${pageContext.request.contextPath}/lessons?level=${lvl}&q=${searchQuery}" class="filter-chip ${selectedLevel == lvl ? 'active' : ''}"><c:out value="${lvl}"/></a>
        </c:forEach>
    </div>
</div>

<c:choose>
    <c:when test="${empty lessons}">
        <div class="card" style="text-align:center; padding:44px;">
            <p style="color:var(--text-muted); margin-bottom:14px;">Không tìm thấy bài học nào phù hợp với bộ lọc hiện tại.</p>
            <a href="${pageContext.request.contextPath}/lessons?level=ALL" class="btn btn-primary btn-sm">Xem tất cả bài học</a>
        </div>
    </c:when>
    <c:otherwise>
        <div class="grid-2">
            <c:forEach var="lesson" items="${lessons}">
                <article class="card card-hover">
                    <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:10px;">
                        <span class="level-pill level-${lesson.levelCode}"><c:out value="${lesson.levelCode}"/> · Bài <c:out value="${lesson.lessonNumber}"/></span>
                        <span style="font-size:0.84rem; color:var(--text-muted);">
                            <c:out value="${lesson.estimatedMinutes}"/> phút · <c:out value="${lesson.vocabCount}"/> từ · <c:out value="${lesson.quizCount}"/> quiz
                        </span>
                    </div>
                    <h2 style="font-size:1.18rem; margin-bottom:4px;"><c:out value="${lesson.title}"/></h2>
                    <div style="color:var(--primary); font-weight:600; font-size:0.93rem; margin-bottom:8px;"><c:out value="${lesson.nativeTitle}"/></div>
                    <p style="color:var(--text-muted); font-size:0.92rem; margin-bottom:14px;"><c:out value="${lesson.description}"/></p>

                    <c:if test="${not empty sessionScope.currentUser && lesson.vocabCount > 0}">
                        <div style="margin-bottom:16px;">
                            <div style="display:flex; justify-content:space-between; font-size:0.8rem; color:var(--text-muted);">
                                <span>Đã thuộc</span>
                                <strong><c:out value="${lesson.masteredCount}"/> / <c:out value="${lesson.vocabCount}"/> từ (<c:out value="${lesson.progressPercent}"/>%)</strong>
                            </div>
                            <div class="progress-bar"><div class="progress-fill" style="width:${lesson.progressPercent}%;"></div></div>
                        </div>
                    </c:if>

                    <div style="display:flex; gap:8px; flex-wrap:wrap;">
                        <a href="${pageContext.request.contextPath}/lesson?id=${lesson.id}" class="btn btn-primary btn-sm">Chi tiết</a>
                        <a href="${pageContext.request.contextPath}/flashcards?lessonId=${lesson.id}" class="btn btn-outline btn-sm">Flashcard</a>
                        <a href="${pageContext.request.contextPath}/listening?lessonId=${lesson.id}" class="btn btn-outline btn-sm">Luyện nghe</a>
                        <a href="${pageContext.request.contextPath}/quiz?lessonId=${lesson.id}" class="btn btn-outline btn-sm">Quiz</a>
                    </div>
                </article>
            </c:forEach>
        </div>
    </c:otherwise>
</c:choose>

<%@ include file="fragments/footer.jsp" %>
