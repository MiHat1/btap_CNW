<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Flashcard 3D - ${lesson.title}" scope="request"/>
<%@ include file="fragments/header.jsp" %>

<nav class="breadcrumb" aria-label="Breadcrumb">
    <a href="${pageContext.request.contextPath}/">Trang chủ</a>
    <span class="sep">/</span>
    <a href="${pageContext.request.contextPath}/lessons">Bài học</a>
    <span class="sep">/</span>
    <a href="${pageContext.request.contextPath}/lesson?id=${lesson.id}"><c:out value="${lesson.title}"/></a>
    <span class="sep">/</span>
    <span>Flashcard 3D</span>
</nav>

<div class="section-head">
    <div>
        <span class="level-pill level-${lesson.levelCode}"><c:out value="${lesson.levelCode}"/> · Bài <c:out value="${lesson.lessonNumber}"/></span>
        <h1 class="section-title" style="margin-top:8px;">Flashcard 3D: <c:out value="${lesson.title}"/></h1>
        <p class="section-sub">Phím tắt: <code>Space</code> lật thẻ · <code>← / →</code> chuyển thẻ · <code>S</code> phát âm.</p>
    </div>

    <div style="display:flex; gap:10px; align-items:center; flex-wrap:wrap;">
        <select class="form-control" style="width:auto; min-width:220px;" data-nav-select="${pageContext.request.contextPath}/flashcards" aria-label="Chọn bài học">
            <c:forEach var="l" items="${allLessons}">
                <option value="${l.id}" ${l.id == lesson.id ? 'selected' : ''}>[<c:out value="${l.levelCode}"/>] Bài <c:out value="${l.lessonNumber}"/>: <c:out value="${l.title}"/></option>
            </c:forEach>
        </select>
        <div class="speech-bar">
            <button type="button" class="speech-pill" data-accent="en-US">US</button>
            <button type="button" class="speech-pill" data-accent="en-GB">UK</button>
            <button type="button" class="speech-pill" data-rate="0.78">0.8x</button>
            <button type="button" class="speech-pill" data-rate="0.95">1.0x</button>
        </div>
    </div>
</div>

<div id="flashcard-deck" style="display:none;">
    <c:forEach var="v" items="${vocabularies}">
        <div class="flashcard-data-item"
             data-term="<c:out value='${v.term}'/>"
             data-reading="<c:out value='${v.reading}'/>"
             data-phonetic="<c:out value='${v.phonetic}'/>"
             data-speak="<c:out value='${v.speakText}'/>"
             data-pos="<c:out value='${v.partOfSpeech}'/>"
             data-meaning="<c:out value='${v.meaningVi}'/>"
             data-example="<c:out value='${v.exampleSentence}'/>"
             data-example-vi="<c:out value='${v.exampleVi}'/>"></div>
    </c:forEach>
</div>

<c:choose>
    <c:when test="${empty vocabularies}">
        <div class="card" style="text-align:center; padding:44px;">Bài học này chưa có từ vựng cho Flashcard.</div>
    </c:when>
    <c:otherwise>
        <div class="flashcard-stage">
            <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:8px;">
                <span id="fc-counter" style="font-weight:700; color:var(--text-muted); font-size:0.9rem;"></span>
                <button id="fc-shuffle-btn" type="button" class="btn btn-outline btn-xs">🔀 Trộn thẻ</button>
            </div>
            <div class="progress-bar" style="margin-top:0; margin-bottom:18px;">
                <div id="fc-progress-fill" class="progress-fill" style="width:0%;"></div>
            </div>

            <div id="active-flashcard" class="flashcard">
                <div class="flashcard-face flashcard-front">
                    <span id="fc-front-pos" class="pos-tag" style="margin-bottom:14px;"></span>
                    <div id="fc-front-word" class="flashcard-term"></div>
                    <p style="color:var(--text-muted); font-size:0.88rem;">Nhấn vào thẻ để xem phiên âm IPA, nghĩa &amp; câu ví dụ</p>
                </div>
                <div class="flashcard-face flashcard-back">
                    <div id="fc-back-reading" style="font-size:1.55rem; font-weight:800; color:var(--primary);"></div>
                    <div id="fc-back-phonetic" style="color:var(--text-muted); margin-bottom:10px; font-size:0.92rem;"></div>
                    <div id="fc-back-meaning" style="font-size:1.25rem; font-weight:800; margin-bottom:14px;"></div>
                    <div class="vocab-example" style="width:100%; text-align:left;">
                        <div id="fc-back-example" style="font-weight:600;"></div>
                        <div id="fc-back-example-vi" style="color:var(--text-muted); font-size:0.86rem; margin-top:4px;"></div>
                    </div>
                </div>
            </div>

            <div class="flashcard-controls">
                <button id="fc-prev-btn" type="button" class="btn btn-outline">← Trước</button>
                <button id="fc-speak-btn" type="button" class="btn btn-outline" data-speak="">🔊 Phát âm</button>
                <button id="fc-flip-btn" type="button" class="btn btn-primary">Lật thẻ</button>
                <button id="fc-next-btn" type="button" class="btn btn-outline">Tiếp →</button>
            </div>
        </div>
    </c:otherwise>
</c:choose>

<%@ include file="fragments/footer.jsp" %>
