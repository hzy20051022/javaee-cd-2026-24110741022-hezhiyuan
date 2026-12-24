<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>注册 - 校园实验室设备借用管理系统</title>
    <style>
        :root { --primary: #4f46e5; --primary-dark: #3730a3; --text: #1f2937; --muted: #6b7280; }
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: "Segoe UI", "Microsoft YaHei", "PingFang SC", Arial, sans-serif;
            background: #0f172a; min-height: 100vh; display: flex; align-items: center; justify-content: center; padding: 26px;
            background-image:
                radial-gradient(900px 500px at 12% 8%, rgba(99,102,241,.42), transparent 60%),
                radial-gradient(760px 460px at 92% 92%, rgba(124,58,237,.36), transparent 60%),
                linear-gradient(135deg, #1e1b4b 0%, #312e81 50%, #4c1d95 100%);
        }
        .auth-shell {
            width: min(1060px, 100%); background: #fff; border-radius: 24px; overflow: hidden;
            display: grid; grid-template-columns: .92fr 1.08fr; box-shadow: 0 30px 80px rgba(2, 6, 23, .45);
        }
        .brand-panel {
            position: relative; overflow: hidden; padding: 42px 38px; color: #fff;
            background: linear-gradient(155deg, #312e81 0%, #4338ca 52%, #7c3aed 100%);
            display: flex; flex-direction: column; justify-content: space-between; min-height: 600px;
        }
        .brand-panel::before {
            content: ""; position: absolute; width: 280px; height: 280px; border-radius: 50%;
            right: -90px; top: -90px; background: radial-gradient(circle, rgba(255,255,255,.22), transparent 68%);
        }
        .brand-badge {
            display: inline-flex; align-items: center; gap: 8px; font-size: 13px; font-weight: 600;
            background: rgba(255,255,255,.13); border: 1px solid rgba(255,255,255,.22);
            padding: 7px 13px; border-radius: 999px; margin-bottom: 24px;
        }
        .brand-panel h1 { font-size: 28px; line-height: 1.4; margin-bottom: 12px; }
        .brand-panel p { font-size: 13.5px; color: rgba(255,255,255,.78); line-height: 1.8; max-width: 330px; }
        .step-list { margin-top: 30px; display: grid; gap: 14px; position: relative; z-index: 1; }
        .step { display: flex; gap: 12px; align-items: flex-start; }
        .step .no {
            width: 28px; height: 28px; flex-shrink: 0; border-radius: 50%; display: grid; place-items: center;
            background: rgba(255,255,255,.16); border: 1px solid rgba(255,255,255,.25); font-size: 12px; font-weight: 700;
        }
        .step strong { display: block; font-size: 13.5px; margin-bottom: 2px; }
        .step span { font-size: 12.5px; color: rgba(255,255,255,.7); }
        .brand-foot { font-size: 12px; color: rgba(255,255,255,.6); position: relative; z-index: 1; }
        .form-panel { padding: 38px 42px; display: flex; flex-direction: column; justify-content: center; }
        .form-panel h2 { font-size: 23px; color: #111827; margin-bottom: 5px; }
        .form-panel .subtitle { color: var(--muted); font-size: 13.5px; margin-bottom: 22px; }
        .form-row { display: grid; grid-template-columns: 1fr 1fr; gap: 0 14px; }
        .form-group { margin-bottom: 14px; }
        .form-group label { display: block; margin-bottom: 6px; color: #374151; font-size: 13.5px; font-weight: 600; }
        .form-group .req { color: #ef4444; margin-left: 3px; }
        .input-wrap { position: relative; }
        .input-wrap .icon { position: absolute; left: 12px; top: 50%; transform: translateY(-50%); font-size: 14px; opacity: .6; }
        .input-wrap input {
            width: 100%; padding: 11px 12px 11px 37px; border: 1px solid #dbe2ea; border-radius: 10px;
            font-size: 14px; transition: all .2s; font-family: inherit; background: #fbfcff; color: var(--text);
        }
        .input-wrap input:focus { outline: none; border-color: var(--primary); box-shadow: 0 0 0 4px rgba(79,70,229,.12); background: #fff; }
        .field-error { color: #dc2626; font-size: 12px; margin-top: 4px; display: none; }
        .field-error.show { display: block; }
        .btn {
            width: 100%; padding: 12px; background: linear-gradient(135deg, #4f46e5, #7c3aed); color: #fff;
            border: none; border-radius: 11px; font-size: 15px; font-weight: 700; cursor: pointer;
            transition: all .2s; margin-top: 4px; box-shadow: 0 10px 22px rgba(79,70,229,.28);
        }
        .btn:hover { transform: translateY(-1px); box-shadow: 0 14px 28px rgba(79,70,229,.36); }
        .msg {
            padding: 10px 13px; border-radius: 10px; font-size: 13.5px; margin-bottom: 14px;
            background: #fef2f2; color: #b91c1c; border: 1px solid #fecaca;
        }
        .links { text-align: center; margin-top: 16px; font-size: 13.5px; color: var(--muted); }
        .links a { color: var(--primary); text-decoration: none; font-weight: 600; }
        .links a:hover { text-decoration: underline; }
        .form-foot { margin-top: 14px; text-align: center; font-size: 11.5px; color: #94a3b8; }
        @media (max-width: 860px) {
            .auth-shell { grid-template-columns: 1fr; }
            .brand-panel { min-height: auto; padding: 28px 26px; }
            .form-panel { padding: 30px 24px; }
            .form-row { grid-template-columns: 1fr; }
        }
    </style>
</head>
<body>
<div class="auth-shell">
    <section class="brand-panel">
        <div>
            <div class="brand-badge">🔬 新用户注册</div>
            <h1>加入实验室设备<br>在线借用平台</h1>
            <p>注册学生账号后，即可浏览实验设备、提交借用申请并跟踪审核与归还进度。</p>
            <div class="step-list">
                <div class="step"><div class="no">1</div><div><strong>填写基本信息</strong><span>用户名、密码与真实姓名用于身份识别</span></div></div>
                <div class="step"><div class="no">2</div><div><strong>登录选择设备</strong><span>在设备列表中查看状态并申请借用</span></div></div>
                <div class="step"><div class="no">3</div><div><strong>等待审核与归还</strong><span>管理员审核通过后按约定时间归还</span></div></div>
            </div>
        </div>
        <div class="brand-foot">© 2026 信息工程学院 · 实验室设备借用管理系统</div>
    </section>

    <section class="form-panel">
        <h2>创建账号 ✨</h2>
        <p class="subtitle">带 <span style="color:#ef4444">*</span> 为必填项，请填写真实信息便于借用审核</p>

        <% if (request.getAttribute("msg") != null) { %>
            <div class="msg">⚠️ <%= request.getAttribute("msg") %></div>
        <% } %>

        <form id="registerForm" action="${pageContext.request.contextPath}/register" method="post">
            <div class="form-row">
                <div class="form-group">
                    <label>用户名<span class="req">*</span></label>
                    <div class="input-wrap"><span class="icon">👤</span>
                        <input type="text" id="username" name="username" required minlength="3" maxlength="20" placeholder="3-20 位用户名">
                    </div>
                </div>
                <div class="form-group">
                    <label>真实姓名<span class="req">*</span></label>
                    <div class="input-wrap"><span class="icon">🪪</span>
                        <input type="text" name="realname" required maxlength="20" placeholder="请输入真实姓名">
                    </div>
                </div>
            </div>
            <div class="form-row">
                <div class="form-group">
                    <label>密码<span class="req">*</span></label>
                    <div class="input-wrap"><span class="icon">🔒</span>
                        <input type="password" id="password" name="password" required minlength="6" placeholder="至少 6 位密码">
                    </div>
                </div>
                <div class="form-group">
                    <label>确认密码<span class="req">*</span></label>
                    <div class="input-wrap"><span class="icon">🔐</span>
                        <input type="password" id="confirmPassword" required placeholder="请再次输入密码">
                    </div>
                    <div class="field-error" id="pwdError">两次输入的密码不一致</div>
                </div>
            </div>
            <div class="form-row">
                <div class="form-group">
                    <label>邮箱</label>
                    <div class="input-wrap"><span class="icon">✉️</span>
                        <input type="email" name="email" placeholder="name@lab.edu.cn">
                    </div>
                </div>
                <div class="form-group">
                    <label>手机号</label>
                    <div class="input-wrap"><span class="icon">📱</span>
                        <input type="tel" id="phone" name="phone" pattern="1[3-9]\d{9}" placeholder="11 位手机号">
                    </div>
                </div>
            </div>
            <button type="submit" class="btn">完成注册 →</button>
        </form>

        <div class="links">已有账号？<a href="${pageContext.request.contextPath}/login">返回登录</a></div>
        <div class="form-foot">注册即表示同意遵守实验室设备借用管理规定</div>
    </section>
</div>
<script>
    (function () {
        var pwd = document.getElementById('password');
        var confirm = document.getElementById('confirmPassword');
        var err = document.getElementById('pwdError');
        function check() {
            var bad = confirm.value && pwd.value !== confirm.value;
            err.classList.toggle('show', !!bad);
            confirm.setCustomValidity(bad ? '两次输入的密码不一致' : '');
        }
        pwd.addEventListener('input', check);
        confirm.addEventListener('input', check);
        document.getElementById('registerForm').addEventListener('submit', check);
    })();
</script>
</body>
</html>
