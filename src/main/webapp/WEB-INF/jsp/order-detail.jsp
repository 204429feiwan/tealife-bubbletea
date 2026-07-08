<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.bubbletea.entity.*, java.util.*" %>
<%
    Orders order = (Orders) request.getAttribute("order");
    User user = (User) session.getAttribute("user");
    String ctx = request.getContextPath();
    java.text.SimpleDateFormat sdf = new java.text.SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
    int sc = order.getStatusCode();
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>订单详情 · TeaLife</title>
    <link rel="stylesheet" href="<%= ctx %>/css/style.css">
    <style>
        .detail-card { background:#fff; border-radius:12px; padding:32px; box-shadow:0 2px 16px rgba(0,0,0,.06); }
        .detail-card .order-header { display:flex; justify-content:space-between; align-items:center; margin-bottom:24px; }
        .item-row { display:flex; justify-content:space-between; align-items:center; padding:14px 0; border-bottom:1px solid #f5f0ea; }
        .item-row .spec { font-size:12px; color:#8c8075; }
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
    </div>
    <div class="nav-right">
        <% if (user != null) { %>
            <span class="user">👤 <%= user.getUsername() %></span>
            <a href="<%= ctx %>/user/logout" class="btn-sm btn-login">退出</a>
        <% } %>
    </div>
</nav>

<div class="container" style="padding-top:36px;max-width:700px;">
    <a href="<%= ctx %>/order/list" style="color:#5b8c5a;font-size:14px;">← 我的订单</a>

    <div class="detail-card" style="margin-top:20px;">
        <div class="order-header">
            <div>
                <h2 style="font-size:22px;margin-bottom:4px;">订单 #<%= order.getId() %></h2>
                <span style="font-size:13px;color:#8c8075;"><%= sdf.format(order.getCreateTime()) %></span>
            </div>
            <% String badgeClass = sc == 0 ? "badge-orange" : (sc == 1 ? "badge-blue" : "badge-green"); %>
            <span class="badge <%= badgeClass %>" style="font-size:14px;padding:6px 16px;"><%= order.getStatus() %></span>
        </div>

        <!-- 制作进度 -->
        <div class="steps" style="justify-content:space-around;padding:0 20px;">
            <div class="step done">
                <div class="circle">✅</div>
                <div class="label">待制作</div>
            </div>
            <div class="step <%= sc >= 1 ? "done" : (sc == 0 ? "active" : "pending") %>">
                <div class="circle"><%= sc >= 1 ? "✅" : "2" %></div>
                <div class="label" style="<%= sc == 0 ? "color:#d4843a;font-weight:700;" : "" %>">制作中</div>
            </div>
            <div class="step <%= sc >= 2 ? "done" : "pending" %>">
                <div class="circle"><%= sc >= 2 ? "✅" : "3" %></div>
                <div class="label">已完成</div>
            </div>
        </div>

        <!-- 商品明细 -->
        <div style="margin-top:24px;padding-top:24px;border-top:1px solid #eee;">
            <% for (OrderItem oi : order.getItems()) { %>
            <div class="item-row">
                <div>
                    <div style="font-weight:600;"><%= oi.getDrinkName() %> × <%= oi.getNumber() %></div>
                    <% if (oi.getRemark() != null && !oi.getRemark().isEmpty()) { %>
                    <div class="spec"><%= oi.getRemark() %></div>
                    <% } %>
                </div>
                <div style="font-weight:700;color:#d4843a;">¥<%= oi.getSubtotal() %></div>
            </div>
            <% } %>
        </div>

        <!-- 合计 -->
        <div class="footer-bar">
            <span style="font-size:15px;color:#8c8075;">实付金额</span>
            <span class="total">¥<%= order.getTotalPrice() %></span>
        </div>
    </div>
</div>
<script src="<%= ctx %>/js/main.js"></script>
</body>
</html>
