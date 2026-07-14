<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.bubbletea.entity.*, java.util.*" %>
<%
    List<Orders> orders = (List<Orders>) request.getAttribute("orders");
    User user = (User) session.getAttribute("user");
    String ctx = request.getContextPath();
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>我的订单 · TeaLife</title>
    <link rel="stylesheet" href="<%= ctx %>/css/style.css">
    <style>
        .order-card { background:#fff; border-radius:12px; padding:24px; box-shadow:0 2px 12px rgba(0,0,0,.04); margin-bottom:16px; display:block; text-decoration:none; color:#3d3226; transition:.2s; }
        .order-card:hover { box-shadow:0 4px 20px rgba(0,0,0,.08); }
        .order-card .o-header { display:flex; justify-content:space-between; align-items:center; margin-bottom:12px; }
        .order-card .o-id { font-weight:700; font-size:15px; }
        .order-card .o-footer { display:flex; justify-content:space-between; align-items:center; font-size:14px; color:#8c8075; }
        .order-card .o-price { font-size:18px; font-weight:700; color:#d4843a; }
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
        <a href="<%= ctx %>/order/list" class="active">📦 订单</a>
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

<div class="container" style="padding-top:36px;max-width:700px;">
    <a href="<%= ctx %>/home" style="color:#5b8c5a;font-size:14px;">← 返回首页</a>
    <div class="section-title" style="margin-top:20px;">📦 我的订单</div>

    <% if (orders == null || orders.isEmpty()) { %>
    <div class="empty-state">
        <div class="icon">📋</div>
        <p>暂无订单</p>
        <p style="font-size:13px;">快去挑选喜欢的茶饮吧</p>
        <a href="<%= ctx %>/drink/list" class="btn btn-primary" style="margin-top:8px;">去逛逛</a>
    </div>
    <% } else {
       for (Orders o : orders) {
           int sc = o.getStatusCode();
           String badgeClass = sc == 0 ? "badge-orange" : (sc == 1 ? "badge-blue" : "badge-green");
    %>
    <a href="<%= ctx %>/order/detail?orderId=<%= o.getId() %>" class="order-card">
        <div class="o-header">
            <span class="o-id">订单 #<%= o.getId() %></span>
            <span class="badge <%= badgeClass %>"><%= o.getStatus() %></span>
        </div>
        <div class="o-footer">
            <span><%= new java.text.SimpleDateFormat("yyyy-MM-dd HH:mm").format(o.getCreateTime()) %></span>
            <span class="o-price">¥<%= o.getTotalPrice() %></span>
        </div>
    </a>
    <% }} %>
</div>
<script src="<%= ctx %>/js/main.js"></script>
</body>
</html>
