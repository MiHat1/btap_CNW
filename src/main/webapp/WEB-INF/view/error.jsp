<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isErrorPage="true" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Thông báo hệ thống - EnglishHub" scope="request"/>
<%@ include file="fragments/header.jsp" %>

<div class="card" style="max-width:560px; margin:40px auto; text-align:center; padding:42px;">
    <div style="font-size:2.8rem; font-weight:800; color:var(--accent); margin-bottom:8px;">
        <c:out value="${requestScope['javax.servlet.error.status_code'] != null ? requestScope['javax.servlet.error.status_code'] : 'Lỗi'}"/>
    </div>
    <h1 class="section-title" style="margin-bottom:10px;">Rất tiếc, đã xảy ra sự cố</h1>
    <p class="section-sub" style="margin-bottom:24px;">
        Yêu cầu của bạn không thể thực hiện lúc này hoặc bạn không có quyền truy cập tài nguyên này.
    </p>
    <div style="display:flex; justify-content:center; gap:10px; flex-wrap:wrap;">
        <a href="${pageContext.request.contextPath}/" class="btn btn-primary">Quay về trang chủ</a>
        <a href="${pageContext.request.contextPath}/lessons" class="btn btn-outline">Xem bài học</a>
    </div>
</div>

<%@ include file="fragments/footer.jsp" %>
