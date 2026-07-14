<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.bubbletea.entity.*, java.util.*" %>
<%
    List<Drink> compareList = (List<Drink>) request.getAttribute("compareList");
    User user = (User) session.getAttribute("user");
    String ctx = request.getContextPath();
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>饮品对比 · TeaLife</title>
    <link rel="stylesheet" href="<%= ctx %>/css/style.css">
    <style>
        .compare-table { width:100%; border-collapse:collapse; background:#fff; border-radius:14px; overflow:hidden; box-shadow:0 2px 16px rgba(0,0,0,.06); }
        .compare-table th { background:var(--green-900); color:#fff; padding:16px; font-size:14px; text-align:center; width:25%; }
        .compare-table th:first-child { text-align:left; width:25%; }
        .compare-table td { padding:14px 16px; border-bottom:1px solid #f5f0ea; text-align:center; font-size:14px; }
        .compare-table td:first-child { text-align:left; font-weight:600; color:var(--text-light); }
        .compare-table tr:last-child td { border-bottom:none; }
        .compare-table img { width:100px; height:100px; object-fit:cover; border-radius:8px; }
        .compare-name { font-size:16px; font-weight:700; margin-top:8px; }
    </style>
</head>
<body>
<nav class="navbar">
    <a href="<%= ctx %>/home" class="brand"><span class="icon">🍵</span> TeaLife</a>
    <div class="nav-links">
        <a href="<%= ctx %>/home">首页</a>
        <a href="<%= ctx %>/drink/list" class="active">发现茶饮</a>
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

<div class="container" style="padding-top:36px;">
    <div class="section-title">⚖️ 饮品对比</div>
    <% if (compareList != null && !compareList.isEmpty()) { %>
    <table class="compare-table">
        <tr>
            <th>对比维度</th>
            <% for (Drink d : compareList) { %>
            <th>
                <img src="<%= ctx %>/images/<%= d.getImage() != null ? d.getImage() : "default/drink.svg" %>"
                     alt="<%= d.getName() %>" onerror="this.style.display='none'">
                <div class="compare-name"><%= d.getName() %></div>
            </th>
            <% } %>
        </tr>
        <tr><td>品牌</td><% for (Drink d : compareList) { %><td><%= d.getBrandName() %></td><% } %></tr>
        <tr><td>分类</td><% for (Drink d : compareList) { %><td><%= d.getCategoryName() %></td><% } %></tr>
        <tr><td>价格</td><% for (Drink d : compareList) { %><td style="color:var(--accent);font-weight:700;font-size:18px;">¥<%= d.getPrice() %></td><% } %></tr>
        <tr><td>销量</td><% for (Drink d : compareList) { %><td><%= d.getSales() %></td><% } %></tr>
        <tr><td>描述</td><% for (Drink d : compareList) { %><td style="font-size:12px;color:var(--text-light);"><%= d.getDescription() != null ? d.getDescription() : "-" %></td><% } %></tr>
    </table>
    <div style="text-align:center;margin-top:24px;">
        <a href="<%= ctx %>/drink/list" class="btn btn-outline">返回饮品列表</a>
    </div>
    <% } else { %>
    <div class="empty-state"><p>请选择饮品进行对比</p><a href="<%= ctx %>/drink/list">去选择 →</a></div>
    <% } %>
</div>
</body>
</html>
