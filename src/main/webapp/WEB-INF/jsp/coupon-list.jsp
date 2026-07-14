<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.bubbletea.entity.*, java.util.*" %>
<%
    List<Coupon> availableCoupons = (List<Coupon>) request.getAttribute("availableCoupons");
    List<UserCoupon> myCoupons = (List<UserCoupon>) request.getAttribute("myCoupons");
    User user = (User) session.getAttribute("user");
    String toast = (String) request.getAttribute("toast");
    String ctx = request.getContextPath();
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>优惠券中心 · TeaLife</title>
    <link rel="stylesheet" href="<%= ctx %>/css/style.css">
    <style>
        .coupon-grid { display:grid; grid-template-columns:repeat(auto-fill,minmax(280px,1fr)); gap:16px; margin-top:20px; }
        .coupon-card { background:#fff; border-radius:14px; padding:0; overflow:hidden; box-shadow:0 2px 16px rgba(0,0,0,.06); position:relative; transition:all .25s; border:1px solid #f0ebe3; }
        .coupon-card:hover { transform:translateY(-4px); box-shadow:0 8px 28px rgba(0,0,0,.12); }
        .coupon-card .top { padding:20px 20px 14px; }
        .coupon-card .name { font-size:16px; font-weight:700; color:#3d3226; margin-bottom:4px; }
        .coupon-card .desc { font-size:13px; color:#8c8075; margin-bottom:6px; }
        .coupon-card .amount { font-size:28px; font-weight:800; color:#d4843a; }
        .coupon-card .amount small { font-size:14px; }
        .coupon-card .bottom { background:#faf7f2; padding:12px 20px; display:flex; justify-content:space-between; align-items:center; font-size:12px; color:#8c8075; }
        .coupon-card .claim-btn { display:block; background:#5b8c5a; color:#fff; text-align:center; padding:10px 0; font-size:14px; font-weight:600; text-decoration:none; transition:all .2s; cursor:pointer; border:none; width:100%; }
        .coupon-card .claim-btn:hover { background:#4a6741; }
        .coupon-card .claim-btn.claimed { background:#c0c0c0; cursor:default; }
        .status-badge { display:inline-block; padding:2px 10px; border-radius:10px; font-size:11px; font-weight:600; }
        .status-UNUSED { background:#e8f5e9; color:#2e7d32; }
        .status-USED { background:#f5f5f5; color:#9e9e9e; }
        .status-EXPIRED { background:#fbe9e7; color:#c62828; }
        .section-title { font-size:20px; font-weight:700; margin:32px 0 8px; }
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
        <% if (user != null) { %><a href="<%= ctx %>/coupon/list" class="active">🎫 优惠券</a><% } %>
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

<div class="container" style="padding-top:32px;max-width:960px;">
    <% if (toast != null) { %>
    <div class="alert alert-ok" style="margin-bottom:16px;"><%= toast %></div>
    <% } %>

    <h2 style="font-size:24px;">🎫 优惠券中心</h2>
    <p style="color:var(--text-muted);font-size:14px;">领取优惠券，下单更划算</p>

    <!-- 我的优惠券 -->
    <% if (myCoupons != null && !myCoupons.isEmpty()) { %>
    <div class="section-title">📋 我的优惠券 (<%= myCoupons.size() %>)</div>
    <div class="coupon-grid">
        <% for (UserCoupon uc : myCoupons) {
            Coupon c = uc.getCoupon();
            if (c == null) continue;
        %>
        <div class="coupon-card">
            <div class="top">
                <div class="name"><%= c.getName() %></div>
                <div class="desc"><%= c.getDiscountDesc() %></div>
                <div class="amount">
                    <% if ("FIXED".equals(c.getType())) { %>
                        ¥<%= c.getValue().intValue() %><small> 元</small>
                    <% } else { %>
                        <%= new java.math.BigDecimal("1").subtract(c.getValue()).multiply(new java.math.BigDecimal("100")).intValue() %>% <small>off</small>
                    <% } %>
                </div>
            </div>
            <div class="bottom">
                <span><%= new java.text.SimpleDateFormat("MM/dd").format(c.getStartDate()) %> ~ <%= new java.text.SimpleDateFormat("MM/dd").format(c.getEndDate()) %></span>
                <span class="status-badge status-<%= uc.getStatus() %>"><%= uc.getStatusBadge() %></span>
            </div>
        </div>
        <% } %>
    </div>
    <% } %>

    <!-- 可领取优惠券 -->
    <div class="section-title">🎁 可领取优惠券</div>
    <% if (availableCoupons != null && !availableCoupons.isEmpty()) { %>
    <div class="coupon-grid">
        <% for (Coupon c : availableCoupons) { %>
        <div class="coupon-card">
            <div class="top">
                <div class="name"><%= c.getName() %></div>
                <div class="desc"><%= c.getDiscountDesc() %> | 剩 <%= c.getRemainingQty() %> 张</div>
                <div class="amount">
                    <% if ("FIXED".equals(c.getType())) { %>
                        ¥<%= c.getValue().intValue() %><small> 元</small>
                    <% } else { %>
                        <%= new java.math.BigDecimal("1").subtract(c.getValue()).multiply(new java.math.BigDecimal("100")).intValue() %>% <small>off</small>
                    <% } %>
                </div>
            </div>
            <div class="bottom" style="justify-content:flex-end;">
                <span><%= new java.text.SimpleDateFormat("MM/dd").format(c.getStartDate()) %> ~ <%= new java.text.SimpleDateFormat("MM/dd").format(c.getEndDate()) %></span>
            </div>
            <form action="<%= ctx %>/coupon/claim" method="post" style="margin:0;">
                <input type="hidden" name="couponId" value="<%= c.getId() %>">
                <button type="submit" class="claim-btn">🎁 立即领取</button>
            </form>
        </div>
        <% } %>
    </div>
    <% } else { %>
    <div class="empty-state" style="padding:60px 0;">
        <div class="icon" style="font-size:48px;">🎫</div>
        <p style="font-size:15px;color:#8c8075;">暂时没有可领取的优惠券，请稍后再来~</p>
    </div>
    <% } %>
</div>
</body>
</html>
