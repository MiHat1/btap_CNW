<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Đăng nhập - EnglishHub" scope="request"/>
<%@ include file="fragments/header.jsp" %>

<div class="card auth-card">
    <h1 class="section-title" style="margin-bottom:6px;">Chào mừng trở lại</h1>
    <p class="section-sub" style="margin-bottom:20px;">Đăng nhập để lưu tiến độ học Tiếng Anh, lịch sử Quiz và điểm XP của bạn.</p>

    <c:if test="${param.registered == '1'}">
        <div class="alert alert-success">Đăng ký thành công! Vui lòng đăng nhập để bắt đầu học.</div>
    </c:if>
    <c:if test="${not empty error}">
        <div class="alert alert-error"><c:out value="${error}"/></div>
    </c:if>

    <form method="post" action="${pageContext.request.contextPath}/login">
        <input type="hidden" name="_csrf" value="<c:out value='${sessionScope.csrfToken}'/>">
        <input type="hidden" name="next" value="<c:out value='${param.next}'/>">

        <div class="form-group">
            <label for="identifier">Email hoặc Tên đăng nhập</label>
            <input id="identifier" name="identifier" type="text" class="form-control"
                   value="<c:out value='${identifier}'/>" placeholder="hocvien@englishhub.vn" required>
        </div>

        <div class="form-group">
            <label for="password">Mật khẩu</label>
            <input id="password" name="password" type="password" class="form-control" placeholder="••••••••" required>
        </div>

        <button type="submit" class="btn btn-primary" style="width:100%;">Đăng nhập</button>
    </form>

    <div style="margin-top:18px; padding-top:16px; border-top:1px solid var(--border); font-size:0.88rem; color:var(--text-muted);">
        Chưa có tài khoản? <a href="${pageContext.request.contextPath}/register" style="color:var(--primary); font-weight:700;">Đăng ký miễn phí</a>
        <div style="margin-top:10px; padding:10px 12px; border-radius:10px; background:var(--surface-soft); font-size:0.82rem; line-height:1.6;">
            <strong>Tài khoản demo</strong> (Mật khẩu chung: <code>Admin@123</code>):<br>
            • Học viên Tiếng Anh: <code>hocvien@englishhub.vn</code><br>
            • Quản trị viên (Admin): <code>admin@englishhub.vn</code>
        </div>
    </div>
</div>

<%@ include file="fragments/footer.jsp" %>
