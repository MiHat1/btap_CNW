<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Luyện Nghe Chính Tả - ${lesson.title}" scope="request"/>
<%@ include file="fragments/header.jsp" %>

<nav class="breadcrumb" aria-label="Breadcrumb">
    <a href="${pageContext.request.contextPath}/">Trang chủ</a>
    <span class="sep">/</span>
    <a href="${pageContext.request.contextPath}/lessons">Bài học</a>
    <span class="sep">/</span>
    <span>Luyện Nghe Chính Tả</span>
</nav>

<div class="section-head">
    <div>
        <span class="level-pill level-${lesson.levelCode}"><c:out value="${lesson.levelCode}"/> · Bài <c:out value="${lesson.lessonNumber}"/></span>
        <h1 class="section-title" style="margin-top:8px;">Luyện Nghe – Chép Chính Tả</h1>
        <p class="section-sub">Nghe phát âm chuẩn và gõ lại chính xác từ hoặc câu tiếng Anh (+15 XP mỗi câu đúng).</p>
    </div>

    <div style="display:flex; gap:10px; align-items:center; flex-wrap:wrap;">
        <select class="form-control" style="width:auto; min-width:220px;" data-nav-select="${pageContext.request.contextPath}/listening" aria-label="Chọn bài học luyện nghe">
            <c:forEach var="l" items="${allLessons}">
                <option value="${l.id}" ${l.id == lesson.id ? 'selected' : ''}>[<c:out value="${l.levelCode}"/>] Bài <c:out value="${l.lessonNumber}"/>: <c:out value="${l.title}"/></option>
            </c:forEach>
        </select>
        <div class="speech-bar">
            <button type="button" class="speech-pill" data-accent="en-US">US</button>
            <button type="button" class="speech-pill" data-accent="en-GB">UK</button>
        </div>
    </div>
</div>

<c:choose>
    <c:when test="${empty vocabularies}">
        <div class="card" style="text-align:center; padding:44px;">Bài học này chưa có dữ liệu luyện nghe.</div>
    </c:when>
    <c:otherwise>
        <div id="listening-app" class="listening-box">
            <div style="display:none;">
                <c:forEach var="v" items="${vocabularies}">
                    <div class="listen-data-item"
                         data-term="<c:out value='${v.term}'/>"
                         data-reading="<c:out value='${v.reading}'/>"
                         data-meaning="<c:out value='${v.meaningVi}'/>"
                         data-example="<c:out value='${v.exampleSentence}'/>"></div>
                </c:forEach>
            </div>

            <div id="ls-active-panel" class="card">
                <div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:10px; margin-bottom:10px;">
                    <div style="display:flex; gap:12px; align-items:center;">
                        <strong id="ls-counter"></strong>
                        <span id="ls-score" class="xp-badge"></span>
                    </div>
                    <select id="ls-mode" class="form-control" style="width:auto; padding:6px 10px; font-size:0.85rem;">
                        <option value="word">Chế độ: Nghe Từ vựng</option>
                        <option value="sentence">Chế độ: Nghe Câu ví dụ</option>
                    </select>
                </div>

                <div class="progress-bar" style="margin-bottom:26px;">
                    <div id="ls-progress-fill" class="progress-fill" style="width:0%;"></div>
                </div>

                <div style="text-align:center; margin-bottom:24px;">
                    <button id="ls-play-btn" type="button" class="listening-audio-btn" title="Nghe phát âm">
                        <svg width="30" height="30" viewBox="0 0 24 24" fill="currentColor"><polygon points="5 3 19 12 5 21 5 3"/></svg>
                    </button>
                    <div style="margin-top:12px; display:flex; justify-content:center; gap:8px; flex-wrap:wrap;">
                        <button id="ls-slow-btn" type="button" class="btn btn-outline btn-sm">🐢 Nghe chậm (0.7x)</button>
                        <button id="ls-hint-btn" type="button" class="btn btn-outline btn-sm">💡 Gợi ý</button>
                    </div>
                </div>

                <div id="ls-hint-box" class="vocab-example" style="display:none; margin-bottom:14px;"></div>

                <div class="form-group">
                    <label for="ls-input">Nhập nội dung bạn nghe được (nhấn Enter để kiểm tra)</label>
                    <input id="ls-input" type="text" class="form-control" autocomplete="off" spellcheck="false" placeholder="Gõ từ hoặc câu tiếng Anh...">
                </div>

                <div style="display:flex; gap:10px; flex-wrap:wrap;">
                    <button id="ls-check-btn" type="button" class="btn btn-primary">Kiểm tra</button>
                    <button id="ls-next-btn" type="button" class="btn btn-primary" style="display:none;">Câu tiếp theo →</button>
                </div>

                <div id="ls-feedback" class="listening-feedback" style="display:none;"></div>
            </div>

            <div id="ls-finish-panel" class="card" style="display:none; text-align:center; padding:38px;">
                <span class="level-pill level-${lesson.levelCode}">Hoàn thành luyện nghe</span>
                <h2 class="section-title" id="ls-final-score" style="margin-top:12px; font-size:1.8rem;"></h2>
                <p class="section-sub" style="margin:8px 0 22px;">
                    <c:choose>
                        <c:when test="${not empty sessionScope.currentUser}">
                            Nhấn nút bên dưới để cộng điểm XP vào hồ sơ học tập của bạn!
                        </c:when>
                        <c:otherwise>
                            Đăng nhập để lưu điểm XP từ các bài luyện nghe.
                        </c:otherwise>
                    </c:choose>
                </p>

                <div style="display:flex; justify-content:center; gap:10px; flex-wrap:wrap;">
                    <c:if test="${not empty sessionScope.currentUser}">
                        <form method="post" action="${pageContext.request.contextPath}/listening">
                            <input type="hidden" name="_csrf" value="<c:out value='${sessionScope.csrfToken}'/>">
                            <input type="hidden" name="lessonId" value="${lesson.id}">
                            <input id="ls-correct-count-input" type="hidden" name="correctCount" value="0">
                            <button type="submit" class="btn btn-primary">Lưu điểm XP</button>
                        </form>
                    </c:if>
                    <button id="ls-restart-btn" type="button" class="btn btn-outline">Luyện lại</button>
                    <a href="${pageContext.request.contextPath}/lesson?id=${lesson.id}" class="btn btn-outline">Về bài học</a>
                </div>
            </div>
        </div>
    </c:otherwise>
</c:choose>

<%@ include file="fragments/footer.jsp" %>
