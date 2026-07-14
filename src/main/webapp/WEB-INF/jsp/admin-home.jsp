<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.bubbletea.entity.User" %>
<%
    int userCount  = (Integer) request.getAttribute("userCount");
    int drinkCount = (Integer) request.getAttribute("drinkCount");
    int orderCount = (Integer) request.getAttribute("orderCount");
    String ctx = request.getContextPath();
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>管理后台 · TeaLife</title>
    <link rel="stylesheet" href="<%= ctx %>/css/style.css">
</head>
<body>
<div class="admin-layout">
    <aside class="sidebar">
        <div class="brand">🍵 TeaLife</div>
        <a href="<%= ctx %>/admin/home" class="active">📊 控制台</a>
        <a href="<%= ctx %>/admin/dashboard">📈 数据大屏</a>
        <a href="<%= ctx %>/admin/drink">🧋 饮品管理</a>
        <a href="<%= ctx %>/admin/brand">🏷️ 品牌管理</a>
        <a href="<%= ctx %>/admin/order">📦 订单管理</a>
        <a href="<%= ctx %>/admin/user">👥 用户管理</a>
        <a href="<%= ctx %>/home" style="margin-top:auto;">← 返回前台</a>
    </aside>
    <main class="admin-main">
        <h2>📊 控制台</h2>
        <div class="stat-grid">
            <div class="stat-card" style="border-top-color:#5b8c5a;">
                <div class="icon" style="font-size:32px;margin-bottom:8px;">👥</div>
                <div class="num"><%= userCount %></div>
                <div class="label">注册用户</div>
            </div>
            <div class="stat-card" style="border-top-color:#d4843a;">
                <div class="icon" style="font-size:32px;margin-bottom:8px;">🧋</div>
                <div class="num"><%= drinkCount %></div>
                <div class="label">茶饮数量</div>
            </div>
            <div class="stat-card" style="border-top-color:#1565c0;">
                <div class="icon" style="font-size:32px;margin-bottom:8px;">📦</div>
                <div class="num"><%= orderCount %></div>
                <div class="label">订单总数</div>
            </div>
        </div>
        <p style="color:var(--text-muted);font-size:13px;">
            登录管理员：<b><%= ((User)session.getAttribute("user")).getUsername() %></b>
            &nbsp;|&nbsp; <a href="<%= ctx %>/home" style="color:var(--green-500);">前往前台 →</a>
        </p>
    </main>
</div>
<script src="<%= ctx %>/js/main.js"></script>
</body>
</html>
