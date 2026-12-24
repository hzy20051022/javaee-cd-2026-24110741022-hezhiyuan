<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%@ include file="/WEB-INF/views/header.jsp" %>
<%
    com.lab.entity.User loginUser = (com.lab.entity.User) session.getAttribute("loginUser");
%>
<div class="navbar">
    <div class="logo">🔬 校园实验室设备借用系统</div>
    <div class="nav">
        <a href="${pageContext.request.contextPath}/equipment/list" class="active">设备列表</a>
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
    <div class="page-hero fade-in">
        <div>
            <div class="eyebrow">🧪 Equipment Center</div>
            <h1>实验设备中心</h1>
            <p>查看实验室设备台账，按名称、类别、位置或状态快速筛选，选择空闲设备即可在线提交借用申请。</p>
        </div>
        <div class="hero-actions">
            <a href="${pageContext.request.contextPath}/borrow/my" class="btn btn-default">我的借用</a>
            <% if (loginUser != null && loginUser.isAdmin()) { %>
                <a href="${pageContext.request.contextPath}/equipment/add" class="btn btn-primary">＋ 添加设备</a>
            <% } %>
        </div>
    </div>

    <c:choose>
        <c:when test="${param.msg == 'saved'}"><div class="alert alert-success">✅ 设备已添加成功，可在下方列表中查看。</div></c:when>
        <c:when test="${param.msg == 'updated'}"><div class="alert alert-success">✅ 设备信息已更新，修改内容已生效。</div></c:when>
        <c:when test="${param.msg == 'deleted'}"><div class="alert alert-success">✅ 设备已删除。</div></c:when>
        <c:when test="${param.msg == 'notfound'}"><div class="alert alert-info">⚠️ 未找到对应的设备记录。</div></c:when>
        <c:when test="${param.msg == 'delete_error'}"><div class="alert alert-info">⚠️ 删除失败，请稍后重试。</div></c:when>
    </c:choose>

    <div class="stats fade-in">
        <div class="stat-box">
            <div class="stat-icon">📦</div>
            <div class="num">${totalCount != null ? totalCount : 0}</div>
            <div class="label">设备总数</div>
        </div>
        <div class="stat-box success">
            <div class="stat-icon">✅</div>
            <div class="num">${availableCount != null ? availableCount : 0}</div>
            <div class="label">空闲可借</div>
        </div>
        <div class="stat-box warning">
            <div class="stat-icon">⏳</div>
            <div class="num">${borrowedCount != null ? borrowedCount : 0}</div>
            <div class="label">借出中</div>
        </div>
        <div class="stat-box danger">
            <div class="stat-icon">🛠️</div>
            <div class="num">${repairCount != null ? repairCount : 0}</div>
            <div class="label">维修中</div>
        </div>
    </div>

    <div class="card filter-card fade-in">
        <form class="search-form" method="get" action="${pageContext.request.contextPath}/equipment/list">
            <input type="text" name="search" placeholder="🔍 搜索设备名称 / 类别 / 型号 / 位置" value="${fn:escapeXml(keyword)}">
            <select name="category">
                <option value="">全部类别</option>
                <c:forEach items="${categories}" var="cat">
                    <option value="${cat}" ${selectedCategory == cat ? 'selected' : ''}>${cat}</option>
                </c:forEach>
            </select>
            <select name="status">
                <option value="">全部状态</option>
                <option value="0" ${selectedStatus == '0' ? 'selected' : ''}>空闲</option>
                <option value="1" ${selectedStatus == '1' ? 'selected' : ''}>借出中</option>
                <option value="2" ${selectedStatus == '2' ? 'selected' : ''}>维修中</option>
            </select>
            <button type="submit" class="btn btn-primary">筛选</button>
            <a href="${pageContext.request.contextPath}/equipment/list" class="btn btn-default">重置</a>
        </form>
        <div class="result-meta" style="margin-top:12px;margin-bottom:0;">
            共找到 <strong>${fn:length(equipmentList)}</strong> 台设备
            <c:if test="${not empty keyword}">，关键词“<strong>${fn:escapeXml(keyword)}</strong>”</c:if>
            <c:if test="${not empty selectedCategory}">，类别“<strong>${selectedCategory}</strong>”</c:if>
            <c:if test="${not empty selectedStatus}">，状态“<strong>${selectedStatus == '0' ? '空闲' : (selectedStatus == '1' ? '借出中' : '维修中')}</strong>”</c:if>
        </div>
    </div>

    <div class="card fade-in">
        <h2>设备台账</h2>
        <div class="table-wrap">
            <table>
                <thead>
                <tr>
                    <th>设备信息</th>
                    <th>类别</th>
                    <th>存放位置</th>
                    <th>状态</th>
                    <th>描述</th>
                    <% if (loginUser != null && loginUser.isAdmin()) { %><th>操作</th><% } %>
                    <th>借用</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach items="${equipmentList}" var="item">
                    <tr>
                        <td>
                            <div class="eq-cell">
                                <div class="eq-icon">
                                    <c:choose>
                                        <c:when test="${fn:contains(item.category, '计算机')}">计</c:when>
                                        <c:when test="${fn:contains(item.category, '机械')}">机</c:when>
                                        <c:when test="${fn:contains(item.category, '光学')}">光</c:when>
                                        <c:when test="${fn:contains(item.category, '电子')}">电</c:when>
                                        <c:otherwise>设</c:otherwise>
                                    </c:choose>
                                </div>
                                <div>
                                    <div class="eq-name">${fn:escapeXml(item.name)}</div>
                                    <div class="eq-sub">${empty item.model ? '型号未填写' : fn:escapeXml(item.model)}</div>
                                </div>
                            </div>
                        </td>
                        <td><span class="badge badge-category">${empty item.category ? '未分类' : fn:escapeXml(item.category)}</span></td>
                        <td><span class="location-pill">${empty item.location ? '位置待定' : fn:escapeXml(item.location)}</span></td>
                        <td>
                            <c:choose>
                                <c:when test="${item.status == 0}"><span class="badge badge-success">空闲</span></c:when>
                                <c:when test="${item.status == 1}"><span class="badge badge-warning">借出中</span></c:when>
                                <c:when test="${item.status == 2}"><span class="badge badge-danger">维修中</span></c:when>
                                <c:otherwise><span class="badge badge-secondary">未知</span></c:otherwise>
                            </c:choose>
                        </td>
                        <td style="max-width:220px;color:#64748b;font-size:12.5px;" title="${fn:escapeXml(item.description)}">
                            <c:choose>
                                <c:when test="${empty item.description}">—</c:when>
                                <c:when test="${fn:length(item.description) > 26}">${fn:escapeXml(fn:substring(item.description, 0, 26))}…</c:when>
                                <c:otherwise>${fn:escapeXml(item.description)}</c:otherwise>
                            </c:choose>
                        </td>
                        <% if (loginUser != null && loginUser.isAdmin()) { %>
                        <td>
                            <div class="action-group">
                                <a href="${pageContext.request.contextPath}/equipment/edit?id=${item.id}" class="btn btn-primary btn-xs">编辑</a>
                                <a href="${pageContext.request.contextPath}/equipment/delete?id=${item.id}" class="btn btn-danger btn-xs"
                                   onclick="return confirm('确定删除该设备？删除后相关借用记录也会一并删除。')">删除</a>
                            </div>
                        </td>
                        <% } %>
                        <td>
                            <c:choose>
                                <c:when test="${item.available}">
                                    <a href="${pageContext.request.contextPath}/borrow/add?equipmentId=${item.id}" class="btn btn-success btn-xs">申请借用</a>
                                </c:when>
                                <c:otherwise>
                                    <span class="badge badge-secondary">暂不可借</span>
                                </c:otherwise>
                            </c:choose>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty equipmentList}">
                    <tr>
                        <td colspan="8" class="empty">
                            <span class="empty-icon">🗂️</span>
                            <div class="empty-title">没有找到匹配的设备</div>
                            <div>可以尝试调整筛选条件，或点击“重置”查看全部设备</div>
                            <div style="margin-top:14px;">
                                <a href="${pageContext.request.contextPath}/equipment/list" class="btn btn-outline btn-sm">查看全部设备</a>
                            </div>
                        </td>
                    </tr>
                </c:if>
                </tbody>
            </table>
        </div>
    </div>
</div>
<footer class="site-footer">
    <strong>校园实验室设备借用管理系统</strong> · 设备台账 / 在线借用 / 审核归还全流程管理
</footer>
</body>
</html>
