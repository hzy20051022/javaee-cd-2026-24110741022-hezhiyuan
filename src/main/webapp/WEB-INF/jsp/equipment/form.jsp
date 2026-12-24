<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%@ include file="/WEB-INF/views/header.jsp" %>
<%
    com.lab.entity.User loginUser = (com.lab.entity.User) session.getAttribute("loginUser");
%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="editMode" value="${equipment != null && equipment.id != null}"/>
<c:choose>
    <c:when test="${editMode}"><c:set var="formAction" value="${ctx}/equipment/update"/></c:when>
    <c:otherwise><c:set var="formAction" value="${ctx}/equipment/save"/></c:otherwise>
</c:choose>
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
    <div class="page-hero fade-in">
        <div>
            <div class="eyebrow">🛠️ Equipment Editor</div>
            <h1>${editMode ? '修改设备信息' : '添加新设备'}</h1>
            <p>${editMode ? '更新设备的基础信息、存放位置与使用状态，右侧可实时预览修改后的设备卡片。' : '填写设备信息并登记到实验室台账，保存后即可在设备列表中查看和借用。'}</p>
        </div>
        <div class="hero-actions">
            <a href="${pageContext.request.contextPath}/equipment/list" class="btn btn-default">← 返回设备列表</a>
        </div>
    </div>

    <c:if test="${not empty msg}">
        <div class="msg msg-error">⚠️ ${fn:escapeXml(msg)}</div>
    </c:if>

    <form id="equipmentForm" method="post"
          action="${formAction}">
        <c:if test="${editMode}"><input type="hidden" name="id" value="${equipment.id}"></c:if>

        <div class="form-layout">
            <div class="card form-card fade-in">
                <div class="form-section">
                    <div class="form-section-title">📋 基本信息</div>
                    <div class="form-group">
                        <label>设备名称 <span class="req">*</span></label>
                        <input type="text" id="name" name="name" required maxlength="100"
                               placeholder="例如：高精度数字示波器"
                               value="${equipment != null ? fn:escapeXml(equipment.name) : ''}">
                        <div class="input-hint">名称将显示在设备列表和借用申请中，建议包含品牌或关键规格。</div>
                    </div>
                    <div class="form-grid">
                        <div class="form-group">
                            <label>设备类别</label>
                            <input type="text" id="category" name="category" list="categoryList" maxlength="50"
                                   placeholder="选择或输入类别"
                                   value="${equipment != null ? fn:escapeXml(equipment.category) : ''}">
                            <datalist id="categoryList">
                                <option value="电子仪器"></option>
                                <option value="计算机"></option>
                                <option value="机械设备"></option>
                                <option value="光学仪器"></option>
                                <option value="其他"></option>
                            </datalist>
                            <div class="quick-tags">
                                <button type="button" class="quick-tag" data-target="category" data-value="电子仪器">电子仪器</button>
                                <button type="button" class="quick-tag" data-target="category" data-value="计算机">计算机</button>
                                <button type="button" class="quick-tag" data-target="category" data-value="机械设备">机械设备</button>
                                <button type="button" class="quick-tag" data-target="category" data-value="光学仪器">光学仪器</button>
                            </div>
                        </div>
                        <div class="form-group">
                            <label>型号 / 规格</label>
                            <input type="text" id="model" name="model" maxlength="100"
                                   placeholder="例如：Tektronix DPO4054"
                                   value="${equipment != null ? fn:escapeXml(equipment.model) : ''}">
                            <div class="input-hint">可填写品牌、型号或主要技术参数。</div>
                        </div>
                    </div>
                    <div class="form-group">
                        <label>存放位置（教室 / 实验室）</label>
                        <input type="text" id="location" name="location" list="locationList" maxlength="100"
                               placeholder="例如：3号楼201 实验室"
                               value="${equipment != null ? fn:escapeXml(equipment.location) : ''}">
                        <datalist id="locationList">
                            <option value="1号楼101"></option>
                            <option value="2号楼201"></option>
                            <option value="2号楼202"></option>
                            <option value="3号楼201"></option>
                            <option value="3号楼202"></option>
                            <option value="3号楼301"></option>
                            <option value="3号楼302"></option>
                        </datalist>
                        <div class="quick-tags">
                            <button type="button" class="quick-tag" data-target="location" data-value="3号楼201">3号楼201</button>
                            <button type="button" class="quick-tag" data-target="location" data-value="3号楼202">3号楼202</button>
                            <button type="button" class="quick-tag" data-target="location" data-value="3号楼301">3号楼301</button>
                            <button type="button" class="quick-tag" data-target="location" data-value="1号楼101">1号楼101</button>
                            <button type="button" class="quick-tag" data-target="location" data-value="2号楼201">2号楼201</button>
                        </div>
                    </div>
                    <div class="form-group" style="margin-bottom:0;">
                        <label>设备描述</label>
                        <textarea id="description" name="description" rows="4" maxlength="500"
                                  placeholder="简要描述设备用途、配置、注意事项等">${equipment != null ? fn:escapeXml(equipment.description) : ''}</textarea>
                        <div class="char-count"><span id="descCount">0</span> / 500</div>
                    </div>
                </div>

                <div class="form-section">
                    <div class="form-section-title">🏷️ 设备状态</div>
                    <div class="status-options">
                        <input type="radio" id="status0" name="status" value="0" ${equipment == null || equipment.id == null || equipment.status == 0 ? 'checked' : ''}>
                        <label class="status-option" for="status0" data-status="0">
                            <span class="so-icon">✅</span>
                            <span class="so-title">空闲</span>
                            <span class="so-desc">可正常申请借用</span>
                        </label>
                        <input type="radio" id="status1" name="status" value="1" ${editMode && equipment.status == 1 ? 'checked' : ''}>
                        <label class="status-option" for="status1" data-status="1">
                            <span class="so-icon">⏳</span>
                            <span class="so-title">借出中</span>
                            <span class="so-desc">设备正在外借使用</span>
                        </label>
                        <input type="radio" id="status2" name="status" value="2" ${editMode && equipment.status == 2 ? 'checked' : ''}>
                        <label class="status-option" for="status2" data-status="2">
                            <span class="so-icon">🛠️</span>
                            <span class="so-title">维修中</span>
                            <span class="so-desc">暂停借用等待维修</span>
                        </label>
                    </div>
                    <div class="input-hint" style="margin-top:10px;">将状态设为“空闲”后，学生端才会出现“申请借用”按钮。</div>
                </div>

                <div class="form-actions">
                    <button type="submit" class="btn btn-primary">💾 保存设备</button>
                    <c:if test="${editMode}">
                        <button type="submit" class="btn btn-outline" formaction="${pageContext.request.contextPath}/equipment/save"
                                onclick="return confirm('将按当前填写内容创建一台新设备，是否继续？')">📄 复制为新设备</button>
                    </c:if>
                    <button type="button" class="btn btn-default" id="resetBtn">↺ 重置</button>
                    <a href="${pageContext.request.contextPath}/equipment/list" class="btn btn-default">取消</a>
                </div>
            </div>

            <aside class="fade-in">
                <div class="card preview-card">
                    <div class="preview-label">实时预览</div>
                    <div class="preview-cover">
                        <div class="pv-icon" id="pvIcon">设</div>
                        <div class="pv-name" id="pvName">未命名设备</div>
                        <div class="pv-model" id="pvModel">型号未填写</div>
                    </div>
                    <div class="preview-row"><span class="k">类别</span><span class="v" id="pvCategory">未分类</span></div>
                    <div class="preview-row"><span class="k">存放位置</span><span class="v" id="pvLocation">位置待定</span></div>
                    <div class="preview-row"><span class="k">设备状态</span><span class="v" id="pvStatus">空闲</span></div>
                    <div class="preview-desc" id="pvDesc">暂无设备描述</div>
                </div>
                <div class="card tips-card">
                    <h3>💡 填写小贴士</h3>
                    <ul>
                        <li>设备名称建议简洁明确，便于学生检索。</li>
                        <li>存放位置填写到楼栋与房间号，方便线下领取。</li>
                        <li>设备维修时请及时切换为“维修中”。</li>
                        <li>编辑页支持“复制为新设备”，可快速登记同型号设备。</li>
                    </ul>
                </div>
            </aside>
        </div>
    </form>
</div>
<footer class="site-footer">
    <strong>校园实验室设备借用管理系统</strong> · 设备信息修改与台账维护
</footer>

<script>
    (function () {
        var $ = function (id) { return document.getElementById(id); };
        var nameEl = $('name'), categoryEl = $('category'), modelEl = $('model'),
            locationEl = $('location'), descEl = $('description');
        var statusMap = {
            '0': { text: '空闲', icon: '✅' },
            '1': { text: '借出中', icon: '⏳' },
            '2': { text: '维修中', icon: '🛠️' }
        };
        function iconFor(cat) {
            if (!cat) return '设';
            if (cat.indexOf('计算机') >= 0) return '计';
            if (cat.indexOf('机械') >= 0) return '机';
            if (cat.indexOf('光学') >= 0) return '光';
            if (cat.indexOf('电子') >= 0) return '电';
            return '设';
        }
        function currentStatus() {
            var checked = document.querySelector('input[name="status"]:checked');
            return checked ? checked.value : '0';
        }
        function updatePreview() {
            var name = nameEl.value.trim();
            var category = categoryEl.value.trim();
            var model = modelEl.value.trim();
            var location = locationEl.value.trim();
            var desc = descEl.value.trim();
            var st = statusMap[currentStatus()] || statusMap['0'];
            $('pvIcon').textContent = iconFor(category);
            $('pvName').textContent = name || '未命名设备';
            $('pvModel').textContent = model || '型号未填写';
            $('pvCategory').textContent = category || '未分类';
            $('pvLocation').textContent = location || '位置待定';
            $('pvStatus').textContent = st.icon + ' ' + st.text;
            $('pvDesc').textContent = desc || '暂无设备描述';
            $('descCount').textContent = descEl.value.length;
        }
        [nameEl, categoryEl, modelEl, locationEl, descEl].forEach(function (el) {
            el.addEventListener('input', updatePreview);
        });
        document.querySelectorAll('input[name="status"]').forEach(function (el) {
            el.addEventListener('change', updatePreview);
        });
        document.querySelectorAll('.quick-tag').forEach(function (btn) {
            btn.addEventListener('click', function () {
                var target = $(btn.dataset.target);
                target.value = btn.dataset.value;
                target.dispatchEvent(new Event('input'));
                target.focus();
            });
        });
        $('resetBtn').addEventListener('click', function () {
            $('equipmentForm').reset();
            updatePreview();
        });
        updatePreview();
    })();
</script>
</body>
</html>



