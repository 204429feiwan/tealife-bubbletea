<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.bubbletea.entity.*, java.util.*" %>
<%
    List<Drink>    drinks     = (List<Drink>)    request.getAttribute("drinks");
    List<Brand>    brands     = (List<Brand>)    request.getAttribute("brands");
    List<Category> categories = (List<Category>) request.getAttribute("categories");
    String title      = (String) request.getAttribute("title");
    String filterType = (String) request.getAttribute("filterType");
    User user = (User) session.getAttribute("user");
    String ctx = request.getContextPath();
    int count = (drinks != null) ? drinks.size() : 0;
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title><%= title != null ? title : "发现茶饮" %> · TeaLife</title>
    <link rel="stylesheet" href="<%= ctx %>/css/style.css">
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
    </div>
    <div class="nav-right">
        <% if (user != null) { %>
            <span class="user">👤 <%= user.getUsername() %></span>
            <a href="<%= ctx %>/user/logout" class="btn-sm btn-outline">退出</a>
        <% } else { %>
            <a href="<%= ctx %>/user/login" class="btn-sm btn-outline">登录</a>
        <% } %>
    </div>
</nav>

<div class="container" style="padding-top:24px;">
    <a href="<%= ctx %>/home" style="color:var(--green-500);font-size:14px;">← 返回首页</a>

    <!-- 子导航：品牌 + 分类 -->
    <div style="display:flex;gap:10px;flex-wrap:wrap;margin:16px 0 10px;">
        <a href="<%= ctx %>/drink/list" class="badge <%= "all".equals(filterType) ? "badge-green" : "badge-gray" %>">📋 全部</a>
        <% if (brands != null) for (Brand b : brands) { %>
        <a href="<%= ctx %>/drink/list?brand_id=<%= b.getId() %>"
           class="badge <%= "brand".equals(filterType) && request.getAttribute("filterId") != null && ((Integer)request.getAttribute("filterId")) == b.getId() ? "badge-green" : "badge-gray" %>"
           style="text-decoration:none;"><%= b.getName() %></a>
        <% } %>
        <span style="color:#ccc;margin:0 4px;">|</span>
        <% if (categories != null) for (Category c : categories) { %>
        <a href="<%= ctx %>/drink/list?category_id=<%= c.getId() %>"
           class="badge <%= "category".equals(filterType) && request.getAttribute("filterId") != null && ((Integer)request.getAttribute("filterId")) == c.getId() ? "badge-green" : "badge-gray" %>"
           style="text-decoration:none;"><%= c.getName() %></a>
        <% } %>
    </div>

    <!-- 调试信息 -->
    <div style="background:#fdfcf9;border:1px dashed #e0d8ce;border-radius:8px;padding:10px 16px;margin-bottom:20px;font-size:12px;color:var(--text-muted);">
        🔍 筛选类型：<b><%= filterType != null ? filterType : "未知" %></b> &nbsp;|&nbsp;
        当前标题：<b><%= title != null ? title : "无" %></b> &nbsp;|&nbsp;
        商品数量：<b><%= count %> 款</b>
        &nbsp;<span style="color:#ccc;">（调试信息，上线后可移除）</span>
    </div>

    <div class="section-title" style="margin-top:0;">
        <% if ("brand".equals(filterType)) { %>🏷️
        <% } else if ("category".equals(filterType)) { %>📂
        <% } else { %>📋<% } %>
        <%= title != null ? title : "发现茶饮" %>
        <span style="font-size:14px;color:var(--text-muted);font-weight:400;">（共 <%= count %> 款）</span>
    </div>

    <% if (drinks == null || drinks.isEmpty()) { %>
    <div class="empty-state">
        <div class="icon">🔍</div>
        <p><b>该分类暂无饮品</b></p>
        <p style="font-size:13px;color:var(--text-muted);">该分类下暂未上架商品，敬请期待</p>
        <a href="<%= ctx %>/drink/list" class="btn btn-primary" style="margin-top:12px;">查看全部饮品</a>
    </div>
    <% } else { %>
    <div class="grid-4">
        <% for (Drink d : drinks) { %>
        <a href="<%= ctx %>/drink/detail?id=<%= d.getId() %>" class="drink-card">
            <div class="card-img">
                <img src="<%= ctx %>/images/<%= d.getImage() != null ? d.getImage() : "default/drink.svg" %>"
                     alt="<%= d.getName() %>"
                     onerror="this.style.display='none';this.nextElementSibling.style.display='block';">
                <span class="img-fallback" style="display:none;">🧋</span>
            </div>
            <div class="card-body">
                <div class="brand-line"><%= d.getBrandName() %> · <%= d.getCategoryName() %></div>
                <div class="drink-name"><%= d.getName() %></div>
                <div class="drink-meta"><%= d.getDescription() != null && d.getDescription().length() > 24 ? d.getDescription().substring(0,24)+"…" : (d.getDescription() != null ? d.getDescription() : "") %></div>
                <div class="card-footer">
                    <span class="price">¥<%= d.getPrice() %></span>
                    <span class="sales">已售 <%= d.getSales() %></span>
                </div>
            </div>
        </a>
        <% } %>
    </div>
    <% } %>
</div>
<script src="<%= ctx %>/js/main.js"></script>
</body>
</html>
