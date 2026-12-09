<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><c:out value="${pageTitle != null ? pageTitle : 'EnglishHub - Học Tiếng Anh Chuẩn CEFR'}"/></title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
</head>
<body>
<header class="navbar">
    <div class="container nav-inner">
        <a href="${pageContext.request.contextPath}/" class="brand">
            <span class="brand-mark">En</span>
            <span>EnglishHub</span>
        </a>

        <nav class="nav-links" aria-label="Điều hướng chính">
            <a href="${pageContext.request.contextPath}/lessons" class="${activeNav == 'lessons' ? 'active' : ''}">Bài học</a>
            <a href="${pageContext.request.contextPath}/dictionary" class="${activeNav == 'dictionary' ? 'active' : ''}">Từ điển</a>
            <a href="${pageContext.request.contextPath}/flashcards" class="${activeNav == 'flashcards' ? 'active' : ''}">Flashcard</a>
            <a href="${pageContext.request.contextPath}/listening" class="${activeNav == 'listening' ? 'active' : ''}">Luyện nghe</a>
            <a href="${pageContext.request.contextPath}/quiz" class="${activeNav == 'quiz' ? 'active' : ''}">Quiz</a>
            <c:if test="${not empty sessionScope.currentUser}">
                <a href="${pageContext.request.contextPath}/dashboard" class="${activeNav == 'dashboard' ? 'active' : ''}">Tiến độ</a>
                <c:if test="${sessionScope.currentUser.role == 'ADMIN'}">
                    <a href="${pageContext.request.contextPath}/admin" class="${activeNav == 'admin' ? 'active' : ''}">Quản trị</a>
                </c:if>
            </c:if>
        </nav>

        <div class="nav-actions">
            <button id="theme-toggle-btn" type="button" class="icon-btn" title="Chuyển chế độ Sáng/Tối" aria-label="Đổi giao diện Sáng Tối">☾</button>

            <c:choose>
                <c:when test="${not empty sessionScope.currentUser}">
                    <a href="${pageContext.request.contextPath}/profile" class="user-pill" title="Hồ sơ cá nhân">
                        <span class="user-name-text"><c:out value="${sessionScope.currentUser.fullName}"/></span>
                        <span class="xp-badge"><c:out value="${sessionScope.currentUser.xpPoints}"/> XP</span>
                    </a>
                    <form method="post" action="${pageContext.request.contextPath}/logout" style="display:inline;">
                        <input type="hidden" name="_csrf" value="<c:out value='${sessionScope.csrfToken}'/>">
                        <button type="submit" class="btn btn-outline btn-sm">Đăng xuất</button>
                    </form>
                </c:when>
                <c:otherwise>
                    <a href="${pageContext.request.contextPath}/login" class="btn btn-outline btn-sm">Đăng nhập</a>
                    <a href="${pageContext.request.contextPath}/register" class="btn btn-primary btn-sm">Bắt đầu</a>
                </c:otherwise>
            </c:choose>

            <button id="mobile-menu-btn" type="button" class="icon-btn mobile-menu-btn" aria-label="Mở menu" aria-expanded="false">☰</button>
        </div>
    </div>

    <div id="mobile-nav" class="mobile-nav">
        <div class="mobile-nav-list">
            <a href="${pageContext.request.contextPath}/" class="${activeNav == 'home' ? 'active' : ''}">Trang chủ</a>
            <a href="${pageContext.request.contextPath}/lessons" class="${activeNav == 'lessons' ? 'active' : ''}">Bài học CEFR (A1–C1)</a>
            <a href="${pageContext.request.contextPath}/dictionary" class="${activeNav == 'dictionary' ? 'active' : ''}">Tra cứu Từ điển</a>
            <a href="${pageContext.request.contextPath}/flashcards" class="${activeNav == 'flashcards' ? 'active' : ''}">Flashcard 3D</a>
            <a href="${pageContext.request.contextPath}/listening" class="${activeNav == 'listening' ? 'active' : ''}">Luyện Nghe – Chính tả</a>
            <a href="${pageContext.request.contextPath}/quiz" class="${activeNav == 'quiz' ? 'active' : ''}">Luyện Quiz Trắc nghiệm</a>
            <c:if test="${not empty sessionScope.currentUser}">
                <a href="${pageContext.request.contextPath}/dashboard" class="${activeNav == 'dashboard' ? 'active' : ''}">Tiến độ học tập</a>
                <a href="${pageContext.request.contextPath}/profile" class="${activeNav == 'profile' ? 'active' : ''}">Hồ sơ &amp; Đổi mật khẩu</a>
                <c:if test="${sessionScope.currentUser.role == 'ADMIN'}">
                    <a href="${pageContext.request.contextPath}/admin" class="${activeNav == 'admin' ? 'active' : ''}">Quản trị hệ thống</a>
                </c:if>
            </c:if>
        </div>
    </div>
</header>

<c:if test="${not empty param.msg}">
    <div id="app-toast" class="toast" role="status">
        <c:choose>
            <c:when test="${param.msg == 'vocab_mastered'}">✓ Đã đánh dấu thuộc từ vựng (+10 XP)!</c:when>
            <c:when test="${param.msg == 'vocab_unmastered'}">Đã chuyển từ vựng về trạng thái Đang học.</c:when>
            <c:when test="${param.msg == 'listening_xp'}">🎧 Hoàn thành luyện nghe! Bạn nhận được +<c:out value="${param.xp}"/> XP.</c:when>
            <c:when test="${param.msg == 'profile_updated'}">✓ Đã cập nhật thông tin hồ sơ thành công.</c:when>
            <c:when test="${param.msg == 'password_changed'}">✓ Đã đổi mật khẩu thành công.</c:when>
            <c:when test="${param.msg == 'lesson_created'}">✓ Đã thêm bài học mới thành công.</c:when>
            <c:when test="${param.msg == 'lesson_updated'}">✓ Đã cập nhật bài học thành công.</c:when>
            <c:when test="${param.msg == 'lesson_deleted'}">Đã xóa bài học.</c:when>
            <c:when test="${param.msg == 'vocab_created'}">✓ Đã thêm từ vựng mới thành công.</c:when>
            <c:when test="${param.msg == 'vocab_updated'}">✓ Đã cập nhật từ vựng thành công.</c:when>
            <c:when test="${param.msg == 'vocab_deleted'}">Đã xóa từ vựng.</c:when>
            <c:when test="${param.msg == 'grammar_created'}">✓ Đã thêm ngữ pháp mới thành công.</c:when>
            <c:when test="${param.msg == 'grammar_deleted'}">Đã xóa cấu trúc ngữ pháp.</c:when>
            <c:when test="${param.msg == 'quiz_created'}">✓ Đã thêm câu hỏi Quiz mới thành công.</c:when>
            <c:when test="${param.msg == 'quiz_deleted'}">Đã xóa câu hỏi Quiz.</c:when>
            <c:otherwise>✓ Thao tác thành công.</c:otherwise>
        </c:choose>
    </div>
</c:if>

<main class="container">
