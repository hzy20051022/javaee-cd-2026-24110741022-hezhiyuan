<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ include file="/WEB-INF/views/header.jsp" %>
<%
    com.lab.entity.User loginUser = (com.lab.entity.User) session.getAttribute("loginUser");
%>
<div class="navbar">
    <div class="logo">🔬 校园实验室设备借用系统</div>
    <div class="nav">
        <a href="${pageContext.request.contextPath}/equipment/list">设备列表</a>
        <a href="${pageContext.request.contextPath}/borrow/my">我的借用</a>
        <% if (loginUser != null && loginUser.isAdmin()) { %>
            <a href="${pageContext.request.contextPath}/admin/borrow-audit">借用审核</a>
        <% } %>
    </div>
    <div class="user">
        <span><%= loginUser != null ? loginUser.getRealname() : "" %></span>
        <a href="${pageContext.request.contextPath}/logout" style="color:white;margin-left:15px;">退出</a>
    </div>
</div>

<div class="container">
    <div class="page-hero fade-in" style="max-width:760px;margin-left:auto;margin-right:auto;">
        <div>
            <div class="eyebrow">📝 Borrow Application</div>
            <h1>申请借用设备</h1>
            <p>选择空闲设备并填写借用日期与用途，提交后等待管理员审核即可。</p>
        </div>
        <div class="hero-actions">
            <a href="${pageContext.request.contextPath}/equipment/list" class="btn btn-default">← 返回设备列表</a>
        </div>
    </div>
    <div class="card fade-in" style="max-width:760px;margin:0 auto;">
        <h2>借用申请信息</h2>
        <c:if test="${not empty msg}"><div class="msg msg-error">${msg}</div></c:if>
        <form method="post" action="${pageContext.request.contextPath}/borrow/save">
            <div class="form-group">
                <label>选择设备 *</label>
                <select name="equipmentId" required>
                    <option value="">请选择</option>
                    <c:forEach items="${availableList}" var="item">
                        <option value="${item.id}" ${defaultEquipmentId == item.id ? 'selected' : ''}>
                            ${item.name} (${item.location})
                        </option>
                    </c:forEach>
                </select>
            </div>
            <div class="form-group">
                <label>借用日期 *</label>
                <input type="date" name="borrowDate" required value="<%= java.time.LocalDate.now() %>">
            </div>
            <div class="form-group">
                <label>预计归还日期 *</label>
                <input type="date" name="expectedReturnDate" required>
            </div>
            <div class="form-group">
                <label>借用用途 *</label>
                <textarea name="purpose" rows="3" required placeholder="请简要说明借用用途"></textarea>
            </div>
            <div style="display:flex;gap:10px;">
                <button type="submit" class="btn btn-primary">提交申请</button>
                <a href="${pageContext.request.contextPath}/equipment/list" class="btn btn-default">取消</a>
            </div>
        </form>
    </div>
</div>
</body>
</html>


