<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.bubbletea.entity.*, java.util.*, java.math.BigDecimal" %>
<%
    List<Cart> items = (List<Cart>) request.getAttribute("cartItems");
    BigDecimal total = (BigDecimal) request.getAttribute("total");
    if (total == null) total = BigDecimal.ZERO;
    User user = (User) session.getAttribute("user");
    String ctx = request.getContextPath();
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>确认订单 · TeaLife</title>
    <link rel="stylesheet" href="<%= ctx %>/css/style.css">
    <style>
        .confirm-card { background:#fff; border-radius:12px; padding:32px; box-shadow:0 2px 16px rgba(0,0,0,.06); }
        .confirm-item { display:flex; justify-content:space-between; align-items:center; padding:16px 0; border-bottom:1px solid #f5f0ea; }
        .confirm-item .name { font-weight:600; }
        .confirm-item .spec { font-size:12px; color:#8c8075; }
        .confirm-item .amount { font-weight:700; color:#d4843a; }
        .total-section { display:flex; justify-content:space-between; align-items:center; padding-top:24px; margin-top:24px; border-top:2px solid #f5f0ea; }
        .total-section .total-label { font-size:18px; font-weight:600; }
        .total-section .total-price { font-size:28px; font-weight:700; color:#d4843a; }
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
        <% } %>
    </div>
</nav>

<div class="container" style="padding-top:36px;max-width:700px;">
    <a href="<%= ctx %>/cart/list" style="color:#5b8c5a;font-size:14px;">← 返回购物车</a>
    <div class="section-title" style="margin-top:20px;">📋 确认订单</div>

    <div class="confirm-card">
        <% for (Cart c : items) { %>
        <div class="confirm-item">
            <div>
                <div class="name"><%= c.getDrinkName() %> × <%= c.getNumber() %></div>
                <div class="spec"><%= c.getSweetness() %> / <%= c.getTemperature() %>
                <% if (c.getRemark() != null && !c.getRemark().isEmpty()) { %> / <%= c.getRemark() %><% } %></div>
            </div>
            <div class="amount">¥<%= c.getSubtotal() %></div>
        </div>
        <% } %>

        <div class="total-section">
            <span class="total-label">合计</span>
            <span class="total-price">¥<%= total %></span>
        </div>

        <form action="<%= ctx %>/order/create" method="post" style="margin-top:28px;">
            <button type="submit" class="btn btn-accent btn-lg" style="width:100%;">✅ 确认下单</button>
        </form>
    </div>
</div>
<script src="<%= ctx %>/js/main.js"></script>
</body>
</html>
