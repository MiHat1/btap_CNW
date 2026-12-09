<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="${lesson.title} - EnglishHub" scope="request"/>
<%@ include file="fragments/header.jsp" %>

<nav class="breadcrumb" aria-label="Breadcrumb">
    <a href="${pageContext.request.contextPath}/">Trang chủ</a>
    <span class="sep">/</span>
    <a href="${pageContext.request.contextPath}/lessons">Bài học CEFR</a>
    <span class="sep">/</span>
    <a href="${pageContext.request.contextPath}/lessons?level=${lesson.levelCode}"><c:out value="${lesson.levelCode}"/></a>
    <span class="sep">/</span>
    <span><c:out value="${lesson.title}"/></span>
</nav>

<div class="card" style="margin-bottom:24px;">
    <div style="display:flex; justify-content:space-between; align-items:flex-start; flex-wrap:wrap; gap:16px;">
        <div style="flex:1; min-width:260px;">
            <span class="level-pill level-${lesson.levelCode}"><c:out value="${lesson.levelCode}"/> · Bài <c:out value="${lesson.lessonNumber}"/></span>
            <h1 class="section-title" style="margin-top:10px;"><c:out value="${lesson.title}"/></h1>
            <div style="color:var(--primary); font-weight:700; font-size:1.1rem; margin-top:3px;"><c:out value="${lesson.nativeTitle}"/></div>
            <p style="color:var(--text-muted); margin-top:8px; max-width:680px;"><c:out value="${lesson.description}"/></p>

            <c:if test="${not empty sessionScope.currentUser && lesson.vocabCount > 0}">
                <div style="max-width:340px; margin-top:14px;">
                    <div style="display:flex; justify-content:space-between; font-size:0.82rem; color:var(--text-muted);">
                        <span>Tiến độ bài học</span>
                        <strong><c:out value="${lesson.masteredCount}"/>/<c:out value="${lesson.vocabCount}"/> từ đã thuộc (<c:out value="${lesson.progressPercent}"/>%)</strong>
                    </div>
                    <div class="progress-bar"><div class="progress-fill" style="width:${lesson.progressPercent}%;"></div></div>
                </div>
            </c:if>
        </div>

        <div style="display:flex; flex-direction:column; gap:10px; align-items:flex-end;">
            <div style="display:flex; gap:8px; flex-wrap:wrap;">
                <a href="${pageContext.request.contextPath}/flashcards?lessonId=${lesson.id}" class="btn btn-primary btn-sm">Flashcard 3D</a>
                <a href="${pageContext.request.contextPath}/listening?lessonId=${lesson.id}" class="btn btn-outline btn-sm">Luyện nghe</a>
                <a href="${pageContext.request.contextPath}/quiz?lessonId=${lesson.id}" class="btn btn-accent btn-sm">Làm bài Quiz</a>
            </div>
            <div class="speech-bar">
                <span style="color:var(--text-muted); font-weight:600;">Giọng đọc:</span>
                <button type="button" class="speech-pill" data-accent="en-US">US</button>
                <button type="button" class="speech-pill" data-accent="en-GB">UK</button>
                <span style="color:var(--text-muted); margin-left:4px;">Tốc độ:</span>
                <button type="button" class="speech-pill" data-rate="0.78">0.8x</button>
                <button type="button" class="speech-pill" data-rate="0.95">1.0x</button>
            </div>
        </div>
    </div>
</div>

<div class="grid-2" style="align-items:start;">
    <section>
        <h2 class="section-title" style="font-size:1.25rem; margin-bottom:14px;">Từ vựng trọng tâm (<c:out value="${vocabularies.size()}"/>)</h2>
        <c:forEach var="v" items="${vocabularies}">
            <div id="vocab-${v.id}" class="card vocab-card ${v.mastered ? 'is-mastered' : ''}">
                <div style="flex:1;">
                    <div style="display:flex; align-items:center; gap:8px; flex-wrap:wrap;">
                        <span class="vocab-word"><c:out value="${v.term}"/></span>
                        <span class="pos-tag"><c:out value="${v.partOfSpeech}"/></span>
                    </div>
                    <div class="vocab-ipa">
                        <c:out value="${v.reading}"/>
                        <c:if test="${not empty v.phonetic}">
                            <span class="vocab-meta"> · <c:out value="${v.phonetic}"/></span>
                        </c:if>
                    </div>
                    <div class="vocab-meaning"><c:out value="${v.meaningVi}"/></div>
                    <c:if test="${not empty v.exampleSentence}">
                        <div class="vocab-example">
                            <div style="display:flex; justify-content:space-between; align-items:center; gap:8px;">
                                <span><strong>Ví dụ:</strong> <c:out value="${v.exampleSentence}"/></span>
                                <button type="button" class="btn btn-outline btn-xs" data-speak="<c:out value='${v.exampleSentence}'/>" title="Nghe câu ví dụ">🔊</button>
                            </div>
                            <div style="color:var(--text-muted); margin-top:4px;"><c:out value="${v.exampleVi}"/></div>
                        </div>
                    </c:if>
                </div>
                <div class="vocab-actions">
                    <button type="button" class="btn btn-outline btn-sm" data-speak="<c:out value='${v.speakText}'/>">🔊 Nghe</button>
                    <c:if test="${not empty sessionScope.currentUser}">
                        <form method="post" action="${pageContext.request.contextPath}/progress">
                            <input type="hidden" name="_csrf" value="<c:out value='${sessionScope.csrfToken}'/>">
                            <input type="hidden" name="vocabId" value="${v.id}">
                            <input type="hidden" name="lessonId" value="${lesson.id}">
                            <input type="hidden" name="mastered" value="${!v.mastered}">
                            <button type="submit" class="btn btn-sm ${v.mastered ? 'btn-success' : 'btn-outline'}">
                                <c:choose>
                                    <c:when test="${v.mastered}">✓ Đã thuộc</c:when>
                                    <c:otherwise>Đánh dấu thuộc</c:otherwise>
                                </c:choose>
                            </button>
                        </form>
                    </c:if>
                </div>
            </div>
        </c:forEach>
    </section>

    <section>
        <h2 class="section-title" style="font-size:1.25rem; margin-bottom:14px;">Cấu trúc Ngữ pháp (<c:out value="${grammars.size()}"/>)</h2>
        <c:forEach var="g" items="${grammars}">
            <article class="card" style="margin-bottom:16px;">
                <div style="font-size:1.15rem; font-weight:800; color:var(--primary); margin-bottom:6px;">
                    <c:out value="${g.pattern}"/>
                </div>
                <div style="font-weight:700; margin-bottom:8px;">Nghĩa: <c:out value="${g.meaningVi}"/></div>
                <p style="color:var(--text-muted); font-size:0.93rem; margin-bottom:12px;"><c:out value="${g.explanation}"/></p>
                <div class="vocab-example">
                    <div style="display:flex; justify-content:space-between; align-items:center; gap:8px;">
                        <span><c:out value="${g.exampleSentence}"/></span>
                        <button type="button" class="btn btn-outline btn-xs" data-speak="<c:out value='${g.exampleSentence}'/>" title="Nghe câu ví dụ">🔊</button>
                    </div>
                    <div style="color:var(--text-muted); margin-top:4px;"><c:out value="${g.exampleVi}"/></div>
                </div>
            </article>
        </c:forEach>
    </section>
</div>

<%@ include file="fragments/footer.jsp" %>
