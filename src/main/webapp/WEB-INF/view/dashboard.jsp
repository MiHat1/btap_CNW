<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Dashboard Học Viên - EnglishHub" scope="request"/>
<%@ include file="fragments/header.jsp" %>

<div class="section-head">
    <div>
        <h1 class="section-title">Xin chào, <c:out value="${sessionScope.currentUser.fullName}"/>!</h1>
        <p class="section-sub">
            Lộ trình: <strong>Tiếng Anh (CEFR)</strong> ·
            Mục tiêu: <span class="level-pill level-${sessionScope.currentUser.targetLevel}"><c:out value="${sessionScope.currentUser.targetLevel}"/></span>
        </p>
    </div>
    <div style="display:flex; gap:8px; flex-wrap:wrap;">
        <a href="${pageContext.request.contextPath}/profile" class="btn btn-outline btn-sm">Hồ sơ cá nhân</a>
        <a href="${pageContext.request.contextPath}/lessons" class="btn btn-primary btn-sm">Tiếp tục học →</a>
    </div>
</div>

<div class="grid-3" style="margin-bottom:28px;">
    <div class="stat-card">
        <div class="stat-value"><c:out value="${sessionScope.currentUser.xpPoints}"/> XP</div>
        <div class="stat-label">Tổng điểm kinh nghiệm tích lũy</div>
    </div>
    <div class="stat-card">
        <div class="stat-value"><c:out value="${masteredCount}"/> / <c:out value="${totalVocabs}"/></div>
        <div class="stat-label">Từ vựng Tiếng Anh đã thuộc (<c:out value="${masteryPercent}"/>%)</div>
        <div class="progress-bar">
            <div class="progress-fill" style="width:${masteryPercent}%;"></div>
        </div>
    </div>
    <div class="stat-card">
        <div class="stat-value"><c:out value="${recentAttempts.size()}"/> lượt</div>
        <div class="stat-label">Bài kiểm tra Quiz đã hoàn thành gần đây</div>
    </div>
</div>

<div class="grid-2" style="align-items:start;">
    <section class="card">
        <h2 class="section-title" style="font-size:1.2rem; margin-bottom:14px;">Lịch sử làm Quiz gần đây</h2>
        <c:choose>
            <c:when test="${empty recentAttempts}">
                <p style="color:var(--text-muted);">Bạn chưa làm bài Quiz nào. Hãy thử sức ở một bài học nhé!</p>
            </c:when>
            <c:otherwise>
                <div class="table-wrap">
                    <table>
                        <thead>
                        <tr>
                            <th>Bài học</th>
                            <th>Cấp độ</th>
                            <th>Điểm</th>
                        </tr>
                        </thead>
                        <tbody>
                        <c:forEach var="a" items="${recentAttempts}">
                            <tr>
                                <td>
                                    <a href="${pageContext.request.contextPath}/quiz?lessonId=${a.lessonId}" style="font-weight:600; text-decoration:underline;">
                                        <c:out value="${a.lessonTitle}"/>
                                    </a>
                                </td>
                                <td><span class="level-pill level-${a.levelCode}"><c:out value="${a.levelCode}"/></span></td>
                                <td><strong><c:out value="${a.score}"/>/<c:out value="${a.totalQuestions}"/></strong> (<c:out value="${a.percentage}"/>%)</td>
                            </tr>
                        </c:forEach>
                        </tbody>
                    </table>
                </div>
            </c:otherwise>
        </c:choose>
    </section>

    <section class="card">
        <h2 class="section-title" style="font-size:1.2rem; margin-bottom:14px;">Tiến độ các bài học CEFR</h2>
        <c:forEach var="l" items="${recommendedLessons}">
            <div style="padding:12px 0; border-bottom:1px solid var(--border);">
                <div style="display:flex; justify-content:space-between; align-items:center; gap:10px;">
                    <div>
                        <div style="font-weight:700;">
                            <span class="level-pill level-${l.levelCode}" style="margin-right:6px;"><c:out value="${l.levelCode}"/></span>
                            <c:out value="${l.title}"/>
                        </div>
                        <div style="font-size:0.83rem; color:var(--text-muted); margin-top:2px;">
                            <c:out value="${l.masteredCount}"/>/<c:out value="${l.vocabCount}"/> từ đã thuộc (<c:out value="${l.progressPercent}"/>%)
                        </div>
                    </div>
                    <a href="${pageContext.request.contextPath}/lesson?id=${l.id}" class="btn btn-outline btn-sm">Học</a>
                </div>
                <div class="progress-bar" style="margin-top:6px;"><div class="progress-fill" style="width:${l.progressPercent}%;"></div></div>
            </div>
        </c:forEach>
    </section>
</div>

<%@ include file="fragments/footer.jsp" %>
