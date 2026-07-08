<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.bubbletea.entity.User" %>
<%
    User user = (User) session.getAttribute("user");
    String ctx = request.getContextPath();
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>TeaLife - 多品牌茶饮在线点单与推荐系统</title>
    <link rel="stylesheet" href="<%= ctx %>/css/style.css">
    <style>
        .hero { text-align:center; padding:80px 20px; }
        .hero .logo-big { font-size:56px; margin-bottom:16px; }
        .hero h1 { font-size:36px; font-weight:800; color:#3d3226; margin-bottom:12px; }
        .hero p { font-size:17px; color:#8c8075; margin-bottom:32px; max-width:480px; margin-left:auto; margin-right:auto; }
        .hero .actions { display:flex; gap:16px; justify-content:center; }
    </style>
</head>
<body>
<nav class="navbar">
    <a href="<%= ctx %>/home" class="brand"><span class="icon">🍵</span> TeaLife</a>
    <div class="nav-links">
        <a href="<%= ctx %>/home">首页</a>
        <a href="<%= ctx %>/drink/list">发现茶饮</a>
        <a href="<%= ctx %>/recommend">我的推荐</a>
        <a href="<%= ctx %>/cart/list">🛒 购物车</a>
        <a href="<%= ctx %>/order/list">📦 订单</a>
    </div>
    <div class="nav-right">
        <% if (user != null) { %>
            <span class="user">👤 <%= user.getUsername() %></span>
            <a href="<%= ctx %>/user/logout" class="btn-sm btn-login">退出</a>
        <% } else { %>
            <a href="<%= ctx %>/user/login" class="btn-sm btn-login">登录</a>
            <a href="<%= ctx %>/user/register" class="btn-sm btn-register">注册</a>
        <% } %>
    </div>
</nav>

<div class="hero">
    <div class="logo-big">🍵</div>
    <h1>TeaLife</h1>
    <p>多品牌 · 多口味 · 个性化推荐<br>发现属于你的那杯茶</p>
    <div class="actions">
        <% if (user != null) { %>
            <a href="<%= ctx %>/home" class="btn btn-primary btn-lg">进入首页</a>
            <a href="<%= ctx %>/recommend" class="btn btn-outline btn-lg">查看推荐</a>
        <% } else { %>
            <a href="<%= ctx %>/user/login" class="btn btn-primary btn-lg">登录</a>
            <a href="<%= ctx %>/user/register" class="btn btn-outline btn-lg">注册</a>
        <% } %>
    </div>
</div>

<script src="<%= ctx %>/js/main.js"></script>
</body>
</html>
