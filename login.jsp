<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>登录 - 校园实验室设备借用管理系统</title>
    <style>
        :root { --primary: #4f46e5; --primary-dark: #3730a3; --text: #1f2937; --muted: #6b7280; }
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: "Segoe UI", "Microsoft YaHei", "PingFang SC", Arial, sans-serif;
            background: #0f172a;
            min-height: 100vh; display: flex; align-items: center; justify-content: center; padding: 26px;
            background-image:
                radial-gradient(900px 500px at 12% 8%, rgba(99,102,241,.42), transparent 60%),
                radial-gradient(760px 460px at 92% 92%, rgba(124,58,237,.36), transparent 60%),
                linear-gradient(135deg, #1e1b4b 0%, #312e81 50%, #4c1d95 100%);
        }
        .auth-shell {
            width: min(1020px, 100%); background: #fff; border-radius: 24px; overflow: hidden;
            display: grid; grid-template-columns: 1.05fr .95fr;
            box-shadow: 0 30px 80px rgba(2, 6, 23, .45);
        }
        .brand-panel {
            position: relative; overflow: hidden; padding: 42px 40px; color: #fff;
            background: linear-gradient(150deg, #312e81 0%, #4338ca 50%, #7c3aed 100%);
            display: flex; flex-direction: column; justify-content: space-between; min-height: 560px;
        }
        .brand-panel::before {
            content: ""; position: absolute; width: 300px; height: 300px; border-radius: 50%;
            right: -100px; top: -110px; background: radial-gradient(circle, rgba(255,255,255,.22), transparent 68%);
        }
        .brand-panel::after {
            content: ""; position: absolute; width: 220px; height: 220px; border-radius: 50%;
            left: -80px; bottom: -90px; background: radial-gradient(circle, rgba(255,255,255,.13), transparent 68%);
        }
        .brand-top { position: relative; z-index: 1; }
        .brand-badge {
            display: inline-flex; align-items: center; gap: 8px; font-size: 13px; font-weight: 600;
            background: rgba(255,255,255,.13); border: 1px solid rgba(255,255,255,.22);
            padding: 7px 13px; border-radius: 999px; margin-bottom: 26px;
        }
        .brand-panel h1 { font-size: 30px; line-height: 1.35; letter-spacing: .5px; margin-bottom: 12px; }
        .brand-panel .brand-sub { color: rgba(255,255,255,.78); font-size: 14px; line-height: 1.8; max-width: 380px; }
        .feature-list { position: relative; z-index: 1; display: grid; gap: 13px; margin-top: 30px; }
        .feature-item {
            display: flex; align-items: flex-start; gap: 12px; padding: 12px 14px;
            background: rgba(255,255,255,.09); border: 1px solid rgba(255,255,255,.14);
            border-radius: 14px; backdrop-filter: blur(4px);
        }
        .feature-icon {
            width: 36px; height: 36px; flex-shrink: 0; border-radius: 10px; display: grid; place-items: center;
            background: rgba(255,255,255,.16); font-size: 18px;
        }
        .feature-item strong { display: block; font-size: 14px; margin-bottom: 2px; }
        .feature-item span { font-size: 12.5px; color: rgba(255,255,255,.72); }
        .brand-foot { position: relative; z-index: 1; font-size: 12px; color: rgba(255,255,255,.6); }
        .form-panel { padding: 44px 42px; display: flex; flex-direction: column; justify-content: center; }
        .form-panel h2 { font-size: 24px; color: #111827; margin-bottom: 6px; }
        .form-panel .subtitle { color: var(--muted); font-size: 13.5px; margin-bottom: 26px; }
        .form-group { margin-bottom: 16px; }
        .form-group label { display: block; margin-bottom: 7px; color: #374151; font-size: 13.5px; font-weight: 600; }
        .input-wrap { position: relative; }
        .input-wrap .icon { position: absolute; left: 13px; top: 50%; transform: translateY(-50%); font-size: 15px; opacity: .65; }
        .input-wrap input {
            width: 100%; padding: 12px 14px 12px 40px; border: 1px solid #dbe2ea; border-radius: 11px;
            font-size: 14px; transition: all .2s; font-family: inherit; background: #fbfcff; color: var(--text);
        }
        .input-wrap input:focus { outline: none; border-color: var(--primary); box-shadow: 0 0 0 4px rgba(79,70,229,.12); background: #fff; }
        .toggle-pwd {
            position: absolute; right: 8px; top: 50%; transform: translateY(-50%);
            border: none; background: transparent; cursor: pointer; padding: 6px 8px; font-size: 15px; opacity: .65;
        }
        .toggle-pwd:hover { opacity: 1; }
        .btn {
            width: 100%; padding: 12px; background: linear-gradient(135deg, #4f46e5, #7c3aed); color: #fff;
            border: none; border-radius: 11px; font-size: 15px; font-weight: 700; cursor: pointer;
            transition: all .2s; margin-top: 6px; box-shadow: 0 10px 22px rgba(79,70,229,.28);
        }
        .btn:hover { transform: translateY(-1px); box-shadow: 0 14px 28px rgba(79,70,229,.36); }
        .msg {
            padding: 10px 13px; border-radius: 10px; font-size: 13.5px; margin-bottom: 14px;
            background: #fef2f2; color: #b91c1c; border: 1px solid #fecaca;
        }
        .msg.success { background: #ecfdf5; color: #047857; border-color: #a7f3d0; }
        .demo-box { margin-top: 22px; padding: 14px; border-radius: 12px; background: #f8faff; border: 1px dashed #c7d2fe; }
        .demo-box .demo-title { font-size: 12px; color: #6366f1; font-weight: 700; margin-bottom: 8px; }
        .demo-accounts { display: flex; gap: 8px; flex-wrap: wrap; }
        .demo-btn {
            border: 1px solid #dbe2ea; background: #fff; border-radius: 9px; padding: 7px 11px;
            font-size: 12.5px; color: #475569; cursor: pointer; transition: all .2s; font-family: inherit;
            text-align: left; line-height: 1.5;
        }
        .demo-btn:hover { border-color: var(--primary); color: var(--primary-dark); background: #eef2ff; }
        .demo-btn b { display: block; color: #1e293b; font-size: 12.5px; }
        .links { text-align: center; margin-top: 20px; font-size: 13.5px; color: var(--muted); }
        .links a { color: var(--primary); text-decoration: none; font-weight: 600; }
        .links a:hover { text-decoration: underline; }
        .form-foot { margin-top: 18px; text-align: center; font-size: 11.5px; color: #94a3b8; }
        @media (max-width: 820px) {
            .auth-shell { grid-template-columns: 1fr; }
            .brand-panel { min-height: auto; padding: 30px 26px; }
            .feature-list { grid-template-columns: 1fr; }
            .form-panel { padding: 32px 26px; }
        }
    </style>
</head>
<body>
<div class="auth-shell">
    <section class="brand-panel">
        <div class="brand-top">
            <div class="brand-badge">🔬 校园实验室设备借用平台</div>
            <h1>让实验室设备<br>借用更简单、更透明</h1>
            <p class="brand-sub">统一管理实验室设备台账，在线提交借用申请，管理员审核与归还全流程留痕，帮助师生高效使用实验资源。</p>
            <div class="feature-list">
                <div class="feature-item">
                    <div class="feature-icon">📦</div>
                    <div><strong>设备台账一目了然</strong><span>按类别、位置、状态快速检索空闲设备</span></div>
                </div>
                <div class="feature-item">
                    <div class="feature-icon">📝</div>
                    <div><strong>在线申请与进度跟踪</strong><span>随时查看申请状态、借用日期与归还提醒</span></div>
                </div>
                <div class="feature-item">
                    <div class="feature-icon">✅</div>
                    <div><strong>审核流转规范高效</strong><span>管理员集中审批、标记归还，记录可追溯</span></div>
                </div>
            </div>
        </div>
        <div class="brand-foot">© 2026 信息工程学院 · 数据分析与可视化课程实践</div>
    </section>

    <section class="form-panel">
        <h2>欢迎回来 👋</h2>
        <p class="subtitle">请使用系统账号登录，开始管理或借用实验设备</p>

        <% if ("register_success".equals(request.getParameter("msg"))) { %>
            <div class="msg success">✅ 注册成功，请使用新账号登录</div>
        <% } %>
        <% if (request.getAttribute("msg") != null) { %>
            <div class="msg">⚠️ <%= request.getAttribute("msg") %></div>
        <% } %>

        <form action="${pageContext.request.contextPath}/login" method="post">
            <div class="form-group">
                <label>用户名</label>
                <div class="input-wrap">
                    <span class="icon">👤</span>
                    <input type="text" id="username" name="username" required placeholder="请输入用户名" autocomplete="username">
                </div>
            </div>
            <div class="form-group">
                <label>密码</label>
                <div class="input-wrap">
                    <span class="icon">🔒</span>
                    <input type="password" id="password" name="password" required placeholder="请输入密码" autocomplete="current-password">
                    <button type="button" class="toggle-pwd" id="togglePwd" title="显示/隐藏密码">👁️</button>
                </div>
            </div>
            <button type="submit" class="btn">立即登录 →</button>
        </form>

        <div class="demo-box">
            <div class="demo-title">💡 演示账号（点击自动填充）</div>
            <div class="demo-accounts">
                <button type="button" class="demo-btn" data-user="admin" data-pass="123456">
                    <b>管理员</b>admin / 123456
                </button>
                <button type="button" class="demo-btn" data-user="student" data-pass="123456">
                    <b>学生</b>student / 123456
                </button>
            </div>
        </div>

        <div class="links">还没有账号？<a href="${pageContext.request.contextPath}/register">立即注册</a></div>
        <div class="form-foot">登录即表示同意遵守实验室设备借用管理规定</div>
    </section>
</div>
<script>
    (function () {
        var pwd = document.getElementById('password');
        var toggle = document.getElementById('togglePwd');
        toggle.addEventListener('click', function () {
            var show = pwd.type === 'password';
            pwd.type = show ? 'text' : 'password';
            toggle.textContent = show ? '🙈' : '👁️';
        });
        document.querySelectorAll('.demo-btn').forEach(function (btn) {
            btn.addEventListener('click', function () {
                document.getElementById('username').value = btn.dataset.user;
                pwd.value = btn.dataset.pass;
                pwd.focus();
            });
        });
    })();
</script>
</body>
</html>
