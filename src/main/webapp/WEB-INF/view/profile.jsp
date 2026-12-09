<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Hồ sơ cá nhân - EnglishHub" scope="request"/>
<%@ include file="fragments/header.jsp" %>

<nav class="breadcrumb" aria-label="Breadcrumb">
    <a href="${pageContext.request.contextPath}/">Trang chủ</a>
    <span class="sep">/</span>
    <a href="${pageContext.request.contextPath}/dashboard">Tiến độ</a>
    <span class="sep">/</span>
    <span>Hồ sơ cá nhân</span>
</nav>

<div class="section-head">
    <div>
        <h1 class="section-title">Hồ sơ &amp; Bảo mật tài khoản</h1>
        <p class="section-sub">Cập nhật thông tin cá nhân, mục tiêu CEFR và mật khẩu đăng nhập.</p>
    </div>
</div>

<div class="grid-3" style="margin-bottom:24px;">
    <div class="stat-card">
        <div class="stat-value" style="font-size:1.3rem;"><c:out value="${sessionScope.currentUser.username}"/></div>
        <div class="stat-label">Tên đăng nhập · Vai trò: <strong><c:out value="${sessionScope.currentUser.role}"/></strong></div>
    </div>
    <div class="stat-card">
        <div class="stat-value"><c:out value="${sessionScope.currentUser.xpPoints}"/> XP</div>
        <div class="stat-label">Điểm kinh nghiệm hiện tại</div>
    </div>
    <div class="stat-card">
        <div class="stat-value"><c:out value="${masteredCount}"/> / <c:out value="${totalVocabs}"/></div>
        <div class="stat-label">Từ vựng Tiếng Anh đã thuộc</div>
    </div>
</div>

<div class="grid-2" style="align-items:start;">
    <section class="card">
        <h2 class="section-title" style="font-size:1.2rem; margin-bottom:14px;">Thông tin học viên</h2>
        <c:if test="${not empty error}">
            <div class="alert alert-error"><c:out value="${error}"/></div>
        </c:if>

        <form method="post" action="${pageContext.request.contextPath}/profile">
            <input type="hidden" name="_csrf" value="<c:out value='${sessionScope.csrfToken}'/>">
            <input type="hidden" name="action" value="updateProfile">

            <div class="form-group">
                <label>Email tài khoản</label>
                <input type="email" class="form-control" value="<c:out value='${sessionScope.currentUser.email}'/>" disabled>
            </div>
            <div class="form-group">
                <label for="fullName">Họ và tên</label>
                <input id="fullName" name="fullName" type="text" class="form-control"
                       value="<c:out value='${sessionScope.currentUser.fullName}'/>" required>
            </div>
            <div class="form-group">
                <label for="targetLevel">Mục tiêu trình độ CEFR</label>
                <select id="targetLevel" name="targetLevel" class="form-control">
                    <c:forEach var="lvl" items="${availableLevels}">
                        <option value="${lvl}" ${sessionScope.currentUser.targetLevel == lvl ? 'selected' : ''}>CEFR <c:out value="${lvl}"/></option>
                    </c:forEach>
                </select>
            </div>
            <button type="submit" class="btn btn-primary">Lưu thay đổi</button>
        </form>
    </section>

    <section class="card">
        <h2 class="section-title" style="font-size:1.2rem; margin-bottom:14px;">Đổi mật khẩu</h2>
        <c:if test="${not empty pwdError}">
            <div class="alert alert-error"><c:out value="${pwdError}"/></div>
        </c:if>

        <form method="post" action="${pageContext.request.contextPath}/profile">
            <input type="hidden" name="_csrf" value="<c:out value='${sessionScope.csrfToken}'/>">
            <input type="hidden" name="action" value="changePassword">

            <div class="form-group">
                <label for="currentPassword">Mật khẩu hiện tại</label>
                <input id="currentPassword" name="currentPassword" type="password" class="form-control" required>
            </div>
            <div class="form-group">
                <label for="newPassword">Mật khẩu mới (tối thiểu 8 ký tự)</label>
                <input id="newPassword" name="newPassword" type="password" class="form-control" minlength="8" required>
            </div>
            <div class="form-group">
                <label for="confirmPassword">Xác nhận mật khẩu mới</label>
                <input id="confirmPassword" name="confirmPassword" type="password" class="form-control" minlength="8" required>
            </div>
            <button type="submit" class="btn btn-primary">Cập nhật mật khẩu</button>
        </form>
    </section>
</div>

<%@ include file="fragments/footer.jsp" %>
