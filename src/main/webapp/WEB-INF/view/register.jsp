<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Đăng ký - EnglishHub" scope="request"/>
<%@ include file="fragments/header.jsp" %>

<div class="card auth-card">
    <h1 class="section-title" style="margin-bottom:6px;">Tạo tài khoản học viên</h1>
    <p class="section-sub" style="margin-bottom:20px;">Chọn mục tiêu trình độ Tiếng Anh (CEFR A1–C1) để bắt đầu lộ trình học tập.</p>

    <c:if test="${not empty error}">
        <div class="alert alert-error"><c:out value="${error}"/></div>
    </c:if>

    <form method="post" action="${pageContext.request.contextPath}/register">
        <input type="hidden" name="_csrf" value="<c:out value='${sessionScope.csrfToken}'/>">

        <div class="form-group">
            <label for="fullName">Họ và tên</label>
            <input id="fullName" name="fullName" type="text" class="form-control" placeholder="Nguyễn Văn A" required>
        </div>

        <div class="form-group">
            <label for="username">Tên đăng nhập</label>
            <input id="username" name="username" type="text" class="form-control" placeholder="hoangnam_en" required>
        </div>

        <div class="form-group">
            <label for="email">Email</label>
            <input id="email" name="email" type="email" class="form-control" placeholder="ban@example.com" required>
        </div>

        <div class="form-group">
            <label for="targetLevel">Cấp độ Tiếng Anh mục tiêu (CEFR)</label>
            <select id="targetLevel" name="targetLevel" class="form-control">
                <option value="A1">CEFR A1 (Beginner)</option>
                <option value="A2">CEFR A2 (Elementary)</option>
                <option value="B1">CEFR B1 (Intermediate)</option>
                <option value="B2">CEFR B2 (Upper-Intermediate)</option>
                <option value="C1">CEFR C1 (Advanced)</option>
            </select>
        </div>

        <div class="form-group">
            <label for="password">Mật khẩu (tối thiểu 8 ký tự)</label>
            <input id="password" name="password" type="password" class="form-control" minlength="8" required>
        </div>

        <button type="submit" class="btn btn-primary" style="width:100%;">Đăng ký tài khoản</button>
    </form>

    <p style="margin-top:16px; font-size:0.88rem; color:var(--text-muted); text-align:center;">
        Đã có tài khoản? <a href="${pageContext.request.contextPath}/login" style="color:var(--primary); font-weight:700;">Đăng nhập ngay</a>
    </p>
</div>

<%@ include file="fragments/footer.jsp" %>
