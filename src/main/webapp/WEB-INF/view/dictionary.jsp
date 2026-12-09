<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Từ điển Tiếng Anh - EnglishHub" scope="request"/>
<%@ include file="fragments/header.jsp" %>

<div class="section-head">
    <div>
        <h1 class="section-title">Tra cứu Từ điển Tiếng Anh</h1>
        <p class="section-sub">Tìm nhanh theo từ tiếng Anh, nghĩa tiếng Việt hoặc ví dụ trong toàn bộ kho từ vựng CEFR (A1–C1).</p>
    </div>
    <div class="speech-bar">
        <span style="color:var(--text-muted); font-weight:600;">Giọng đọc:</span>
        <button type="button" class="speech-pill" data-accent="en-US">US</button>
        <button type="button" class="speech-pill" data-accent="en-GB">UK</button>
        <button type="button" class="speech-pill" data-rate="0.78">0.8x</button>
        <button type="button" class="speech-pill" data-rate="0.95">1.0x</button>
    </div>
</div>

<form method="get" action="${pageContext.request.contextPath}/dictionary" class="toolbar">
    <div class="search-form">
        <input type="text" name="q" class="form-control" value="<c:out value='${searchQuery}'/>"
               placeholder="Nhập từ tiếng Anh hoặc nghĩa tiếng Việt (VD: collaborate, hạn chót, sustainable...)">
        <select name="level" class="form-control" style="width:auto;">
            <option value="ALL" ${selectedLevel == 'ALL' ? 'selected' : ''}>Mọi cấp độ</option>
            <c:forEach var="lvl" items="${availableLevels}">
                <option value="${lvl}" ${selectedLevel == lvl ? 'selected' : ''}><c:out value="${lvl}"/></option>
            </c:forEach>
        </select>
        <select name="pos" class="form-control" style="width:auto;">
            <option value="ALL" ${selectedPos == 'ALL' ? 'selected' : ''}>Mọi từ loại</option>
            <c:forEach var="p" items="${partsOfSpeech}">
                <option value="${p}" ${selectedPos == p ? 'selected' : ''}><c:out value="${p}"/></option>
            </c:forEach>
        </select>
        <button type="submit" class="btn btn-primary btn-sm">Tra cứu</button>
        <c:if test="${not empty searchQuery || selectedLevel != 'ALL' || selectedPos != 'ALL'}">
            <a href="${pageContext.request.contextPath}/dictionary" class="btn btn-outline btn-sm">Đặt lại</a>
        </c:if>
    </div>
</form>

<p style="font-size:0.88rem; color:var(--text-muted); margin-bottom:16px;">
    Tìm thấy <strong><c:out value="${totalFound}"/></strong> từ vựng phù hợp.
</p>

<c:choose>
    <c:when test="${empty vocabularies}">
        <div class="card" style="text-align:center; padding:44px;">
            <p style="color:var(--text-muted); margin-bottom:12px;">Không tìm thấy từ vựng nào khớp với từ khóa "<strong><c:out value="${searchQuery}"/></strong>".</p>
            <a href="${pageContext.request.contextPath}/dictionary" class="btn btn-primary btn-sm">Xem toàn bộ từ điển</a>
        </div>
    </c:when>
    <c:otherwise>
        <div class="grid-2">
            <c:forEach var="v" items="${vocabularies}">
                <div class="card vocab-card ${v.mastered ? 'is-mastered' : ''}" style="margin-bottom:0;">
                    <div style="flex:1;">
                        <div style="display:flex; align-items:center; gap:7px; flex-wrap:wrap; margin-bottom:4px;">
                            <span class="level-pill level-${v.levelCode}"><c:out value="${v.levelCode}"/></span>
                            <span class="pos-tag"><c:out value="${v.partOfSpeech}"/></span>
                            <a href="${pageContext.request.contextPath}/lesson?id=${v.lessonId}" style="font-size:0.8rem; color:var(--text-muted); text-decoration:underline;">
                                <c:out value="${v.lessonTitle}"/>
                            </a>
                        </div>
                        <div class="vocab-word" style="font-size:1.32rem;"><c:out value="${v.term}"/></div>
                        <div class="vocab-ipa">
                            <c:out value="${v.reading}"/>
                            <c:if test="${not empty v.phonetic}">
                                <span class="vocab-meta"> · <c:out value="${v.phonetic}"/></span>
                            </c:if>
                        </div>
                        <div class="vocab-meaning"><c:out value="${v.meaningVi}"/></div>
                        <c:if test="${not empty v.exampleSentence}">
                            <div class="vocab-example">
                                <div><c:out value="${v.exampleSentence}"/></div>
                                <div style="color:var(--text-muted); font-size:0.85rem;"><c:out value="${v.exampleVi}"/></div>
                            </div>
                        </c:if>
                    </div>
                    <div class="vocab-actions">
                        <button type="button" class="btn btn-outline btn-sm" data-speak="<c:out value='${v.term}'/>">🔊</button>
                        <c:if test="${not empty sessionScope.currentUser}">
                            <form method="post" action="${pageContext.request.contextPath}/progress">
                                <input type="hidden" name="_csrf" value="<c:out value='${sessionScope.csrfToken}'/>">
                                <input type="hidden" name="vocabId" value="${v.id}">
                                <input type="hidden" name="lessonId" value="${v.lessonId}">
                                <input type="hidden" name="mastered" value="${!v.mastered}">
                                <input type="hidden" name="returnTo" value="/dictionary?q=${searchQuery}&level=${selectedLevel}&pos=${selectedPos}&msg=${!v.mastered ? 'vocab_mastered' : 'vocab_unmastered'}">
                                <button type="submit" class="btn btn-xs ${v.mastered ? 'btn-success' : 'btn-outline'}">
                                    <c:out value="${v.mastered ? '✓ Thuộc' : '+ Thuộc'}"/>
                                </button>
                            </form>
                        </c:if>
                    </div>
                </div>
            </c:forEach>
        </div>
    </c:otherwise>
</c:choose>

<%@ include file="fragments/footer.jsp" %>
