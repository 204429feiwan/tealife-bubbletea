<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.bubbletea.entity.*, java.util.*" %>
<%
    List<Category> categories = (List<Category>) request.getAttribute("categories");
    User user = (User) session.getAttribute("user");
    String ctx = request.getContextPath();
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>口味偏好 · TeaLife</title>
    <link rel="stylesheet" href="<%= ctx %>/css/style.css">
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

<div class="container" style="padding-top:36px;max-width:680px;">
    <a href="<%= ctx %>/home" style="color:#5b8c5a;font-size:14px;">← 返回首页</a>
    <div class="section-title" style="margin-top:20px;">🎯 设置你的口味偏好</div>
    <p style="color:#8c8075;font-size:14px;margin-bottom:28px;">告诉我们你喜欢什么，帮你找到最合适的茶饮</p>

    <div class="card" style="padding:32px;">
        <form action="<%= ctx %>/preference/save" method="post">
            <div style="background:#fafaf9;border-radius:8px;padding:24px;margin-bottom:20px;">
                <div style="display:flex;gap:16px;">
                    <div class="form-group" style="flex:1;">
                        <label>口味偏好</label>
                        <select name="taste" class="form-control">
                            <option value="果香">果香</option>
                            <option value="花香">花香</option>
                            <option value="醇厚">醇厚</option>
                            <option value="清爽">清爽</option>
                            <option value="纯粹">纯粹</option>
                        </select>
                    </div>
                    <div class="form-group" style="flex:1;">
                        <label>甜度</label>
                        <select name="sweetness" class="form-control">
                            <option value="正常糖">正常糖</option>
                            <option value="七分糖" selected>七分糖</option>
                            <option value="五分糖">五分糖</option>
                            <option value="三分糖">三分糖</option>
                            <option value="无糖">无糖</option>
                        </select>
                    </div>
                </div>
                <div style="display:flex;gap:16px;">
                    <div class="form-group" style="flex:1;">
                        <label>温度</label>
                        <select name="temperature" class="form-control">
                            <option value="热">热</option>
                            <option value="温">温</option>
                            <option value="常温" selected>常温</option>
                            <option value="少冰">少冰</option>
                            <option value="去冰">去冰</option>
                        </select>
                    </div>
                    <div class="form-group" style="flex:1;">
                        <label>偏好分类</label>
                        <select name="categoryId" class="form-control">
                            <option value="">不限</option>
                            <% for (Category c : categories) { %>
                            <option value="<%= c.getId() %>"><%= c.getName() %></option>
                            <% } %>
                        </select>
                    </div>
                </div>
            </div>
            <button type="submit" class="btn btn-primary btn-lg" style="width:100%;">💾 保存偏好</button>
        </form>
    </div>
</div>
<script src="<%= ctx %>/js/main.js"></script>
</body>
</html>
