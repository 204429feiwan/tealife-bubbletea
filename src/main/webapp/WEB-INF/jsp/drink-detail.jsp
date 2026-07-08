<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.bubbletea.entity.*" %>
<%
    Drink drink = (Drink) request.getAttribute("drink");
    User user = (User) session.getAttribute("user");
    String ctx = request.getContextPath();
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title><%= drink.getName() %> · TeaLife</title>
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

<div class="container" style="padding-top:40px;">
    <a href="javascript:history.back()" style="color:var(--green-500);font-size:14px;">← 返回</a>

    <div class="detail-layout" style="margin-top:24px;">
        <div class="detail-img-box">
            <img src="<%= ctx %>/images/<%= drink.getImage() != null ? drink.getImage() : "default/drink.svg" %>"
                 alt="<%= drink.getName() %>" style="width:100%;height:100%;object-fit:cover;border-radius:20px;"
                 onerror="this.style.display='none';this.nextElementSibling.style.display='flex';">
            <span style="display:none;font-size:80px;position:absolute;">🧋</span>
        </div>
        <div class="detail-info anim-fade-up">
            <div class="brand-line"><%= drink.getBrandName() %></div>
            <h2><%= drink.getName() %></h2>
            <div class="meta-tags">
                <span>📂 <%= drink.getCategoryName() %></span>
                <span>📊 已售 <%= drink.getSales() %></span>
            </div>
            <div class="price-big"><span class="yen">¥</span><%= drink.getPrice() %></div>
            <div class="desc-text"><%= drink.getDescription() != null ? drink.getDescription() : "精心制作，甄选原料，每一口都是享受。" %></div>

            <% if (user != null) { %>
            <form action="<%= ctx %>/cart/add" method="post" class="add-cart-form">
                <input type="hidden" name="drinkId" value="<%= drink.getId() %>">
                <div style="display:flex;gap:16px;margin-bottom:16px;">
                    <div class="form-group" style="flex:1;">
                        <label>甜度</label>
                        <select name="sweetness" class="form-control">
                            <option value="正常糖">正常糖</option><option value="七分糖" selected>七分糖</option>
                            <option value="五分糖">五分糖</option><option value="三分糖">三分糖</option>
                        </select>
                    </div>
                    <div class="form-group" style="flex:1;">
                        <label>温度</label>
                        <select name="temperature" class="form-control">
                            <option value="正常冰" selected>正常冰</option><option value="少冰">少冰</option>
                            <option value="去冰">去冰</option><option value="常温">常温</option>
                        </select>
                    </div>
                    <div class="form-group" style="flex:1;">
                        <label>数量</label>
                        <div class="qty-stepper" style="width:100%;">
                            <button type="button" class="qty-minus">−</button>
                            <input type="text" name="number" value="1" readonly>
                            <button type="button" class="qty-plus">+</button>
                        </div>
                    </div>
                </div>
                <div class="form-group">
                    <label>加料备注（选填）</label>
                    <input type="text" name="remark" class="form-control" placeholder="如：加珍珠、加椰果、加脆波波">
                </div>
                <button type="submit" class="btn btn-accent btn-lg" style="width:100%;">🛒 加入购物车</button>
            </form>
            <% } else { %>
            <a href="<%= ctx %>/user/login" class="btn btn-primary btn-lg" style="width:100%;">登录后购买</a>
            <% } %>
        </div>
    </div>
</div>
<script src="<%= ctx %>/js/main.js"></script>
</body>
</html>
