<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="theme-color" content="#4338ca">
    <title>校园实验室设备借用管理系统</title>
    <style>
        :root {
            --primary: #4f46e5;
            --primary-dark: #3730a3;
            --primary-light: #eef2ff;
            --accent: #7c3aed;
            --success: #059669;
            --success-bg: #ecfdf5;
            --warning: #d97706;
            --warning-bg: #fffbeb;
            --danger: #dc2626;
            --danger-bg: #fef2f2;
            --info: #0284c7;
            --info-bg: #f0f9ff;
            --text: #1f2937;
            --muted: #6b7280;
            --border: #e5e7eb;
            --surface: #ffffff;
            --radius: 14px;
            --shadow: 0 10px 30px rgba(30, 41, 59, 0.08);
            --shadow-sm: 0 2px 10px rgba(30, 41, 59, 0.06);
        }
        * { margin: 0; padding: 0; box-sizing: border-box; }
        html { scroll-behavior: smooth; }
        body {
            font-family: "Segoe UI", "Microsoft YaHei", "PingFang SC", Arial, sans-serif;
            background:
                radial-gradient(900px 420px at 8% -10%, rgba(99, 102, 241, 0.14), transparent 60%),
                radial-gradient(700px 360px at 100% 0%, rgba(124, 58, 237, 0.10), transparent 55%),
                #f4f6fb;
            color: var(--text);
            min-height: 100vh;
            line-height: 1.6;
        }
        a { color: var(--primary); }
        .navbar {
            position: sticky; top: 0; z-index: 50;
            background: linear-gradient(120deg, #1e1b4b 0%, #3730a3 48%, #6d28d9 100%);
            color: #fff; padding: 0 32px; height: 68px;
            display: flex; align-items: center; justify-content: space-between; gap: 18px;
            box-shadow: 0 8px 28px rgba(49, 46, 129, 0.28);
        }
        .navbar .logo {
            display: flex; align-items: center; gap: 8px;
            font-size: 18px; font-weight: 700; letter-spacing: .3px; white-space: nowrap;
            background: rgba(255,255,255,.10); padding: 8px 14px; border-radius: 12px;
            border: 1px solid rgba(255,255,255,.16);
        }
        .navbar .nav { display: flex; align-items: center; gap: 6px; flex-wrap: wrap; }
        .navbar .nav a {
            color: rgba(255,255,255,.86); text-decoration: none; font-size: 14px; font-weight: 500;
            padding: 8px 15px; border-radius: 10px; transition: all .2s ease;
        }
        .navbar .nav a:hover { background: rgba(255,255,255,.15); color: #fff; }
        .navbar .nav a.active {
            background: #fff; color: var(--primary-dark); font-weight: 700;
            box-shadow: 0 4px 12px rgba(15, 23, 42, .18);
        }
        .navbar .user { display: flex; align-items: center; gap: 12px; font-size: 14px; white-space: nowrap; }
        .navbar .user span {
            display: inline-flex; align-items: center; gap: 7px;
            background: rgba(255,255,255,.12); border: 1px solid rgba(255,255,255,.18);
            padding: 6px 12px; border-radius: 999px;
        }
        .navbar .user span::before { content: "👤"; font-size: 13px; }
        .navbar .user a[href$="/logout"] {
            color: #fff !important; margin-left: 0 !important; text-decoration: none;
            background: rgba(255,255,255,.12); padding: 7px 13px; border-radius: 10px;
            border: 1px solid rgba(255,255,255,.18); transition: all .2s;
        }
        .navbar .user a[href$="/logout"]:hover { background: rgba(239, 68, 68, .85); border-color: transparent; }
        .container { max-width: 1240px; margin: 28px auto 40px; padding: 0 22px; }
        .card {
            background: var(--surface); border-radius: var(--radius);
            box-shadow: var(--shadow); padding: 26px; margin-bottom: 22px;
            border: 1px solid rgba(226, 232, 240, .85);
        }
        .card h2 {
            font-size: 19px; margin-bottom: 20px; color: #111827;
            border-bottom: 2px solid var(--primary-light); padding-bottom: 12px;
            display: flex; align-items: center; gap: 10px;
        }
        .card h2::before {
            content: ""; width: 5px; height: 20px; border-radius: 4px;
            background: linear-gradient(180deg, var(--primary), var(--accent));
        }
        .page-hero {
            position: relative; overflow: hidden;
            background: linear-gradient(125deg, #312e81 0%, #4338ca 45%, #7c3aed 100%);
            color: #fff; border-radius: 18px; padding: 30px 32px; margin-bottom: 24px;
            box-shadow: 0 16px 40px rgba(67, 56, 202, .24);
            display: flex; align-items: center; justify-content: space-between; gap: 22px;
        }
        .page-hero::after {
            content: ""; position: absolute; right: -60px; top: -80px;
            width: 260px; height: 260px; border-radius: 50%;
            background: radial-gradient(circle, rgba(255,255,255,.22), transparent 68%);
            pointer-events: none;
        }
        .page-hero .eyebrow {
            display: inline-flex; align-items: center; gap: 6px;
            font-size: 12px; letter-spacing: 1.4px; text-transform: uppercase;
            background: rgba(255,255,255,.14); border: 1px solid rgba(255,255,255,.2);
            padding: 4px 10px; border-radius: 999px; margin-bottom: 10px;
        }
        .page-hero h1 { font-size: 28px; line-height: 1.3; margin-bottom: 6px; letter-spacing: .5px; }
        .page-hero p { color: rgba(255,255,255,.82); font-size: 14px; max-width: 640px; }
        .page-hero .hero-actions { display: flex; gap: 10px; flex-wrap: wrap; position: relative; z-index: 1; }
        .page-hero .btn-default { background: rgba(255,255,255,.16); color: #fff; border: 1px solid rgba(255,255,255,.25); }
        .page-hero .btn-default:hover { background: rgba(255,255,255,.26); }
        .page-hero .btn-primary { background: #fff; color: var(--primary-dark); font-weight: 700; }
        .page-hero .btn-primary:hover { background: #f1f5f9; transform: translateY(-1px); }
        .toolbar { margin-bottom: 18px; display: flex; justify-content: space-between; align-items: center; gap: 14px; flex-wrap: wrap; }
        .btn {
            display: inline-flex; align-items: center; justify-content: center; gap: 6px;
            padding: 9px 18px; border-radius: 10px; text-decoration: none;
            font-size: 14px; font-weight: 600; cursor: pointer; border: 1px solid transparent;
            transition: all .2s ease; white-space: nowrap; font-family: inherit;
        }
        .btn:hover { transform: translateY(-1px); box-shadow: 0 6px 16px rgba(30, 41, 59, .15); }
        .btn:active { transform: translateY(0); }
        .btn-primary { background: linear-gradient(135deg, #4f46e5, #6366f1); color: #fff; }
        .btn-primary:hover { background: linear-gradient(135deg, #4338ca, #4f46e5); }
        .btn-success { background: linear-gradient(135deg, #059669, #10b981); color: #fff; }
        .btn-success:hover { background: linear-gradient(135deg, #047857, #059669); }
        .btn-danger { background: linear-gradient(135deg, #dc2626, #ef4444); color: #fff; }
        .btn-danger:hover { background: linear-gradient(135deg, #b91c1c, #dc2626); }
        .btn-warning { background: linear-gradient(135deg, #d97706, #f59e0b); color: #fff; }
        .btn-warning:hover { background: linear-gradient(135deg, #b45309, #d97706); }
        .btn-info { background: linear-gradient(135deg, #0284c7, #0ea5e9); color: #fff; }
        .btn-default { background: #f1f5f9; color: #475569; border-color: #e2e8f0; }
        .btn-default:hover { background: #e2e8f0; color: #1e293b; }
        .btn-outline { background: transparent; color: var(--primary); border-color: #c7d2fe; }
        .btn-outline:hover { background: var(--primary-light); }
        .btn-sm { padding: 6px 12px; font-size: 12px; border-radius: 8px; }
        .btn-xs { padding: 4px 9px; font-size: 12px; border-radius: 7px; }
        .btn-block { width: 100%; }
        table { width: 100%; border-collapse: separate; border-spacing: 0; font-size: 14px; }
        table th {
            background: #f8faff; padding: 13px 12px; text-align: left; color: #475569;
            font-weight: 700; font-size: 13px; border-bottom: 1px solid #e2e8f0; letter-spacing: .3px;
        }
        table th:first-child { border-radius: 10px 0 0 10px; }
        table th:last-child { border-radius: 0 10px 10px 0; }
        table td { padding: 13px 12px; border-bottom: 1px solid #f1f5f9; vertical-align: middle; }
        table tbody tr { transition: background .18s; }
        table tbody tr:hover { background: #f8faff; }
        .table-wrap { overflow-x: auto; border-radius: 12px; }
        .badge {
            display: inline-flex; align-items: center; gap: 6px;
            padding: 4px 10px; border-radius: 999px; font-size: 12px; font-weight: 600;
            white-space: nowrap;
        }
        .badge::before { content: ""; width: 6px; height: 6px; border-radius: 50%; background: currentColor; opacity: .75; }
        .badge-success { background: var(--success-bg); color: #047857; }
        .badge-warning { background: var(--warning-bg); color: #b45309; }
        .badge-danger { background: var(--danger-bg); color: #b91c1c; }
        .badge-info { background: var(--info-bg); color: #0369a1; }
        .badge-secondary { background: #f1f5f9; color: #475569; }
        .badge-category { background: #eef2ff; color: #4338ca; }
        .badge-category::before { display: none; }
        .form-group { margin-bottom: 18px; }
        .form-group label { display: block; margin-bottom: 8px; color: #374151; font-size: 14px; font-weight: 600; }
        .form-group .req { color: #ef4444; margin-left: 3px; }
        .form-group input, .form-group select, .form-group textarea {
            width: 100%; padding: 11px 13px; border: 1px solid #dbe2ea; border-radius: 10px;
            font-size: 14px; transition: all .2s; font-family: inherit; background: #fff; color: var(--text);
        }
        .form-group input:hover, .form-group select:hover, .form-group textarea:hover { border-color: #c7d2fe; }
        .form-group input:focus, .form-group select:focus, .form-group textarea:focus {
            outline: none; border-color: var(--primary); box-shadow: 0 0 0 4px rgba(79, 70, 229, .12);
        }
        .form-group textarea { resize: vertical; min-height: 96px; }
        .input-hint { margin-top: 6px; color: var(--muted); font-size: 12px; }
        .stats { display: grid; grid-template-columns: repeat(auto-fit, minmax(190px, 1fr)); gap: 18px; margin-bottom: 24px; }
        .stat-box {
            position: relative; overflow: hidden; background: var(--surface); border-radius: var(--radius);
            padding: 22px; box-shadow: var(--shadow-sm); border: 1px solid rgba(226, 232, 240, .8);
            transition: transform .2s, box-shadow .2s;
        }
        .stat-box:hover { transform: translateY(-2px); box-shadow: var(--shadow); }
        .stat-box .num { font-size: 34px; font-weight: 800; color: var(--primary); line-height: 1.2; }
        .stat-box .label { color: var(--muted); font-size: 13px; margin-top: 6px; }
        .stat-box .stat-icon {
            position: absolute; right: 18px; top: 18px; width: 42px; height: 42px;
            display: grid; place-items: center; border-radius: 12px; font-size: 20px;
            background: var(--primary-light);
        }
        .stat-box.success .num { color: var(--success); }
        .stat-box.success .stat-icon { background: var(--success-bg); }
        .stat-box.warning .num { color: var(--warning); }
        .stat-box.warning .stat-icon { background: var(--warning-bg); }
        .stat-box.danger .num { color: var(--danger); }
        .stat-box.danger .stat-icon { background: var(--danger-bg); }
        .msg { padding: 12px 15px; border-radius: 10px; margin-bottom: 16px; font-size: 14px; border: 1px solid transparent; }
        .msg-error { background: var(--danger-bg); color: #b91c1c; border-color: #fecaca; }
        .alert { padding: 12px 16px; border-radius: 12px; margin-bottom: 18px; font-size: 14px; display: flex; align-items: center; gap: 8px; }
        .alert-success { background: var(--success-bg); color: #047857; border: 1px solid #a7f3d0; }
        .alert-info { background: var(--info-bg); color: #0369a1; border: 1px solid #bae6fd; }
        .search-form { display: flex; gap: 10px; flex-wrap: wrap; align-items: center; }
        .search-form input, .search-form select {
            padding: 9px 12px; border: 1px solid #dbe2ea; border-radius: 10px; font-size: 14px;
            background: #fff; font-family: inherit; color: var(--text);
        }
        .search-form input:focus, .search-form select:focus { outline: none; border-color: var(--primary); box-shadow: 0 0 0 3px rgba(79,70,229,.12); }
        .search-form input { width: 260px; }
        .filter-card { padding: 18px 20px; }
        .filter-row { display: flex; justify-content: space-between; align-items: center; gap: 14px; flex-wrap: wrap; }
        .filter-chips { display: flex; gap: 8px; flex-wrap: wrap; }
        .chip {
            display: inline-flex; align-items: center; gap: 5px; text-decoration: none;
            padding: 6px 12px; border-radius: 999px; font-size: 13px; color: #475569;
            background: #f1f5f9; border: 1px solid transparent; transition: all .2s;
        }
        .chip:hover { background: #e0e7ff; color: var(--primary-dark); }
        .chip.active { background: var(--primary); color: #fff; box-shadow: 0 4px 10px rgba(79,70,229,.28); }
        .result-meta { color: var(--muted); font-size: 13px; margin: 4px 0 14px; }
        .empty { text-align: center; padding: 46px 20px; color: #94a3b8; }
        .empty .empty-icon { font-size: 38px; display: block; margin-bottom: 8px; }
        .empty .empty-title { color: #475569; font-weight: 700; margin-bottom: 4px; }
        .eq-cell { display: flex; align-items: center; gap: 11px; }
        .eq-icon {
            width: 40px; height: 40px; flex-shrink: 0; border-radius: 11px;
            display: grid; place-items: center; font-size: 17px; font-weight: 800;
            background: linear-gradient(135deg, #eef2ff, #e0e7ff); color: #4338ca;
        }
        .eq-name { font-weight: 700; color: #1e293b; }
        .eq-sub { color: var(--muted); font-size: 12px; margin-top: 1px; }
        .location-pill {
            display: inline-flex; align-items: center; gap: 4px; font-size: 12.5px;
            background: #f1f5f9; color: #475569; padding: 4px 9px; border-radius: 8px;
        }
        .location-pill::before { content: "📍"; font-size: 11px; }
        .action-group { display: flex; gap: 6px; flex-wrap: wrap; }
        .site-footer {
            text-align: center; color: #94a3b8; font-size: 12.5px;
            padding: 10px 20px 34px;
        }
        .site-footer strong { color: #64748b; font-weight: 600; }
        .form-layout { display: grid; grid-template-columns: minmax(0, 1fr) 340px; gap: 22px; align-items: start; }
        .form-card { padding: 28px; }
        .form-section { padding-bottom: 18px; margin-bottom: 20px; border-bottom: 1px dashed #e2e8f0; }
        .form-section:last-of-type { border-bottom: none; margin-bottom: 8px; padding-bottom: 0; }
        .form-section-title { font-size: 14px; font-weight: 700; color: var(--primary-dark); margin-bottom: 14px; display: flex; align-items: center; gap: 7px; }
        .form-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 0 16px; }
        .quick-tags { display: flex; gap: 7px; flex-wrap: wrap; margin-top: 8px; }
        .quick-tag {
            border: 1px dashed #c7d2fe; background: #f8faff; color: #4f46e5; cursor: pointer;
            padding: 3px 9px; border-radius: 999px; font-size: 12px; font-family: inherit; transition: all .2s;
        }
        .quick-tag:hover { background: var(--primary-light); border-color: var(--primary); }
        .char-count { text-align: right; color: #94a3b8; font-size: 12px; margin-top: 5px; }
        .char-count.warn { color: #dc2626; }
        .status-options { display: grid; grid-template-columns: repeat(3, 1fr); gap: 10px; }
        .status-options input { position: absolute; opacity: 0; pointer-events: none; }
        .status-option {
            display: block; cursor: pointer; border: 1.5px solid #e2e8f0; border-radius: 12px;
            padding: 12px 10px; text-align: center; transition: all .2s; background: #fff;
        }
        .status-option .so-icon { font-size: 20px; display: block; margin-bottom: 3px; }
        .status-option .so-title { font-size: 13px; font-weight: 700; color: #475569; display: block; }
        .status-option .so-desc { font-size: 11px; color: #94a3b8; display: block; margin-top: 2px; }
        .status-option:hover { border-color: #c7d2fe; background: #fafbff; }
        .status-options input:checked + .status-option[data-status="0"] { border-color: var(--success); background: var(--success-bg); box-shadow: 0 0 0 3px rgba(5,150,105,.10); }
        .status-options input:checked + .status-option[data-status="1"] { border-color: var(--warning); background: var(--warning-bg); box-shadow: 0 0 0 3px rgba(217,119,6,.10); }
        .status-options input:checked + .status-option[data-status="2"] { border-color: var(--danger); background: var(--danger-bg); box-shadow: 0 0 0 3px rgba(220,38,38,.10); }
        .form-actions { display: flex; gap: 10px; flex-wrap: wrap; margin-top: 22px; }
        .preview-card { position: sticky; top: 92px; padding: 22px; }
        .preview-label { font-size: 12px; color: #94a3b8; letter-spacing: 1px; text-transform: uppercase; margin-bottom: 12px; }
        .preview-cover {
            border-radius: 14px; padding: 18px; color: #fff; margin-bottom: 14px;
            background: linear-gradient(135deg, #4338ca, #7c3aed);
        }
        .preview-cover .pv-icon {
            width: 46px; height: 46px; border-radius: 13px; display: grid; place-items: center;
            background: rgba(255,255,255,.18); border: 1px solid rgba(255,255,255,.22);
            font-size: 21px; font-weight: 800;
        }
        .preview-cover .pv-name { font-size: 18px; font-weight: 800; margin-top: 8px; word-break: break-all; }
        .preview-cover .pv-model { font-size: 12.5px; opacity: .82; margin-top: 2px; }
        .preview-row { display: flex; justify-content: space-between; gap: 10px; padding: 8px 0; border-bottom: 1px dashed #eef2f7; font-size: 13px; }
        .preview-row .k { color: #94a3b8; }
        .preview-row .v { color: #334155; font-weight: 600; text-align: right; word-break: break-all; }
        .preview-desc { margin-top: 12px; font-size: 12.5px; color: #64748b; background: #f8fafc; border-radius: 10px; padding: 10px 12px; min-height: 48px; }
        .tips-card { padding: 18px 20px; font-size: 13px; color: #475569; }
        .tips-card h3 { font-size: 14px; margin-bottom: 8px; color: #1e293b; }
        .tips-card ul { padding-left: 18px; display: grid; gap: 5px; color: #64748b; }
        .fade-in { animation: fadeIn .32s ease-out both; }
        @keyframes fadeIn { from { transform: translateY(7px); } to { transform: none; } }
        @media (max-width: 980px) {
            .form-layout { grid-template-columns: 1fr; }
            .preview-card { position: static; }
        }
        @media (max-width: 760px) {
            .navbar { height: auto; padding: 12px 16px; flex-wrap: wrap; }
            .navbar .nav { order: 3; width: 100%; justify-content: center; }
            .page-hero { flex-direction: column; align-items: flex-start; padding: 24px 20px; }
            .page-hero h1 { font-size: 23px; }
            .form-grid, .status-options { grid-template-columns: 1fr; }
            .container { margin-top: 18px; padding: 0 14px; }
            .search-form input { width: 100%; }
            .search-form { width: 100%; }
        }
    </style>
</head>
<body>
