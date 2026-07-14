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
        .feature-grid { display:grid; grid-template-columns:repeat(3,1fr); gap:24px; margin-top:48px; max-width:900px; margin-left:auto; margin-right:auto; }
        .feature-card { background:#fff; border-radius:16px; padding:28px; text-align:center; box-shadow:0 2px 16px rgba(0,0,0,.06); transition:all .3s; }
        .feature-card:hover { transform:translateY(-6px); box-shadow:0 12px 36px rgba(0,0,0,.1); }
        .feature-card .icon { font-size:40px; margin-bottom:12px; }
        .feature-card h3 { font-size:16px; margin-bottom:6px; }
        .feature-card p { font-size:13px; color:var(--text-muted); }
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
        <% if (user != null) { %><a href="<%= ctx %>/favorite/list">❤️ 收藏</a><% } %>
        <% if (user != null) { %><a href="<%= ctx %>/coupon/list">🎫 优惠券</a><% } %>
    </div>
    <div class="nav-right">
        <% if (user != null) { %>
            <span class="user">
                <%= user.getMembership() != null ? "["+user.getMembership()+"]" : "" %> 👤 <%= user.getUsername() %>
                <% if (user.getPoints() != null && user.getPoints() > 0) { %>
                <span style="color:var(--accent);margin-left:4px;">💰<%= user.getPoints() %>分</span>
                <% } %>
            </span>
            <% if (user.isAdmin()) { %><a href="<%= ctx %>/admin/home" class="btn-sm btn-outline">后台</a><% } %>
            <a href="<%= ctx %>/user/logout" class="btn-sm btn-outline">退出</a>
        <% } else { %>
            <a href="<%= ctx %>/user/login" class="btn-sm btn-outline">登录</a>
            <a href="<%= ctx %>/user/register" class="btn-sm btn-primary">注册</a>
        <% } %>
        <button id="themeToggle" class="btn-sm btn-outline" style="font-size:16px;" title="切换深色模式">🌙</button>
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
            <a href="<%= ctx %>/recommend/surprise" class="btn btn-accent btn-lg">🎲 随便喝啥</a>
        <% } else { %>
            <a href="<%= ctx %>/user/login" class="btn btn-primary btn-lg">登录</a>
            <a href="<%= ctx %>/user/register" class="btn btn-outline btn-lg">注册</a>
        <% } %>
    </div>

    <div class="feature-grid">
        <div class="feature-card">
            <div class="icon">🧠</div>
            <h3>AI 智能推荐</h3>
            <p>协同过滤 + 多因素评分，精准匹配你的口味</p>
        </div>
        <div class="feature-card">
            <div class="icon">📊</div>
            <h3>数据可视化大屏</h3>
            <p>ECharts 实时监控销售趋势与用户画像</p>
        </div>
        <div class="feature-card">
            <div class="icon">⭐</div>
            <h3>互动评价体系</h3>
            <p>评分评论 · 积分会员 · 收藏夹 · 饮品对比</p>
        </div>
    </div>
</div>

<script src="<%= ctx %>/js/main.js"></script>
</body>
</html>
