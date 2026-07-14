<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.bubbletea.entity.*, java.util.*, java.math.BigDecimal" %>
<%
    List<Cart> cartItems = (List<Cart>) request.getAttribute("cartItems");
    BigDecimal total = (BigDecimal) request.getAttribute("total");
    if (total == null) total = BigDecimal.ZERO;
    User user = (User) session.getAttribute("user");
    String ctx = request.getContextPath();
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>购物车 · TeaLife</title>
    <link rel="stylesheet" href="<%= ctx %>/css/style.css">
    <style>
        .cart-card { background:#fff; border-radius:12px; padding:24px; box-shadow:0 2px 16px rgba(0,0,0,.06); }
        .cart-item { display:flex; align-items:center; gap:20px; padding:20px 0; border-bottom:1px solid #f5f0ea; }
        .cart-item:last-child { border-bottom:none; }
        .cart-item .item-img { width:72px; height:72px; background:linear-gradient(135deg,#e8f0e3,#d4e8c5); border-radius:12px; display:flex; align-items:center; justify-content:center; font-size:32px; flex-shrink:0; }
        .cart-item .item-info { flex:1; min-width:0; }
        .cart-item .item-name { font-size:15px; font-weight:600; margin-bottom:4px; }
        .cart-item .item-spec { font-size:12px; color:#8c8075; }
        .cart-item .item-price { font-size:16px; font-weight:700; color:#d4843a; text-align:right; min-width:90px; }
        .cart-item .item-subtotal { font-size:16px; font-weight:700; color:#d4843a; text-align:right; min-width:90px; }
        .cart-item .qty-cell { min-width:120px; text-align:center; }
        .delete-link { color:#c0392b; font-size:13px; cursor:pointer; }
        .delete-link:hover { text-decoration:underline; }
        .empty-state { text-align:center; padding:80px 0; }
        .empty-state .icon { font-size:64px; margin-bottom:16px; }
    </style>
</head>
<body>
<nav class="navbar">
    <a href="<%= ctx %>/home" class="brand"><span class="icon">🍵</span> TeaLife</a>
    <div class="nav-links">
        <a href="<%= ctx %>/home">首页</a>
        <a href="<%= ctx %>/drink/list">发现茶饮</a>
        <a href="<%= ctx %>/recommend">我的推荐</a>
        <a href="<%= ctx %>/cart/list" class="active">🛒 购物车</a>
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

<div class="container" style="padding-top:36px;">
    <a href="<%= ctx %>/home" style="color:#5b8c5a;font-size:14px;">← 继续选购</a>
    <div class="section-title" style="margin-top:20px;">🛒 我的购物车</div>

    <% if (cartItems == null || cartItems.isEmpty()) { %>
    <div class="empty-state">
        <div class="icon">🛒</div>
        <p style="font-size:16px;color:#8c8075;">购物车是空的</p>
        <a href="<%= ctx %>/home" class="btn btn-primary" style="margin-top:16px;">去逛逛</a>
    </div>
    <% } else { %>
    <div class="cart-card">
        <% for (Cart c : cartItems) { %>
        <div class="cart-item">
            <div class="cart-item-img">
                <img src="<%= ctx %>/images/<%= c.getDrinkImage() != null ? c.getDrinkImage() : "default/drink.svg" %>"
                     alt="<%= c.getDrinkName() %>"
                     onerror="this.style.display='none';this.nextElementSibling.style.display='block';">
                <span class="img-fallback" style="display:none;">🧋</span>
            </div>
            <div class="item-info">
                <div class="item-name"><%= c.getDrinkName() %></div>
                <div class="item-spec">
                    <%= c.getSweetness() != null ? c.getSweetness() : "-" %> /
                    <%= c.getTemperature() != null ? c.getTemperature() : "-" %>
                    <% if (c.getRemark() != null && !c.getRemark().isEmpty()) { %> / <%= c.getRemark() %><% } %>
                </div>
            </div>
            <div class="item-price">¥<%= c.getDrinkPrice() %></div>
            <div class="qty-cell">
                <form action="<%= ctx %>/cart/update" method="post" style="display:inline-flex;align-items:center;gap:6px;">
                    <input type="hidden" name="cartId" value="<%= c.getId() %>">
                    <div class="qty-stepper">
                        <button type="button" class="qty-minus">−</button>
                        <input type="text" name="number" value="<%= c.getNumber() %>" readonly>
                        <button type="button" class="qty-plus">+</button>
                    </div>
                    <button type="submit" class="btn-sm btn-primary" style="margin-left:6px;">更新</button>
                </form>
            </div>
            <div class="item-subtotal">¥<%= c.getSubtotal() %></div>
            <a href="<%= ctx %>/cart/delete?cartId=<%= c.getId() %>" class="delete-link" data-confirm="确定删除该商品？">删除</a>
        </div>
        <% } %>

        <div class="footer-bar">
            <div></div>
            <div style="display:flex;align-items:center;gap:24px;">
                <span style="font-size:15px;color:#8c8075;">合计</span>
                <span class="total">¥<%= total %></span>
                <a href="<%= ctx %>/order/confirm" class="btn btn-accent btn-lg">去结算</a>
            </div>
        </div>
    </div>
    <% } %>
</div>
<script src="<%= ctx %>/js/main.js"></script>
</body>
</html>
