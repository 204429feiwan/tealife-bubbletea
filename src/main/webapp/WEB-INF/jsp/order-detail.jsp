<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.bubbletea.entity.*, java.util.*" %>
<%
    Orders order = (Orders) request.getAttribute("order");
    User user = (User) session.getAttribute("user");
    String ctx = request.getContextPath();
    java.text.SimpleDateFormat sdf = new java.text.SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
    int sc = order.getStatusCode();
    String toast = (String) session.getAttribute("toast");
    if (toast != null) { session.removeAttribute("toast"); }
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
        .review-section { margin-top:24px; padding-top:24px; border-top:1px solid #eee; }
        .star-rating { display:flex; gap:6px; font-size:32px; cursor:pointer; }
        .star-rating .star { transition:transform .15s; color:#ddd; }
        .star-rating .star.active, .star-rating .star:hover { color:#f0a050; transform:scale(1.1); }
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
    <a href="<%= ctx %>/order/list" style="color:#5b8c5a;font-size:14px;">← 我的订单</a>

    <% if (toast != null) { %>
    <div class="alert alert-ok" style="margin-top:16px;"><%= toast %></div>
    <% } %>

    <div class="detail-card" style="margin-top:20px;">
        <div class="order-header">
            <div>
                <h2 style="font-size:22px;margin-bottom:4px;">订单 #<%= order.getId() %></h2>
                <span style="font-size:13px;color:#8c8075;"><%= sdf.format(order.getCreateTime()) %></span>
            </div>
            <% String badgeClass = sc == 0 ? "badge-orange" : (sc == 1 ? "badge-blue" : "badge-green"); %>
            <span class="badge <%= badgeClass %>" style="font-size:14px;padding:6px 16px;"><%= order.getStatus() %></span>
        </div>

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

        <div class="footer-bar">
            <span style="font-size:15px;color:#8c8075;">实付金额</span>
            <span class="total">¥<%= order.getTotalPrice() %></span>
        </div>

        <!-- 评价区域 -->
        <% if (sc >= 2 && order.getItems() != null && !order.getItems().isEmpty()) { %>
        <div class="review-section" id="reviewSection">
            <h3 style="font-size:16px;margin-bottom:12px;">📝 评价本次消费</h3>
            <% for (OrderItem oi : order.getItems()) { %>
            <div style="margin-bottom:16px;padding:16px;background:#fdfcf9;border-radius:8px;">
                <div style="font-weight:600;margin-bottom:8px;"><%= oi.getDrinkName() %></div>
                <form action="<%= ctx %>/review/submit" method="post">
                    <input type="hidden" name="drinkId" value="<%= oi.getDrinkId() %>">
                    <input type="hidden" name="orderId" value="<%= order.getId() %>">
                    <div class="star-rating" data-rating="5">
                        <span class="star active" data-val="1">★</span>
                        <span class="star active" data-val="2">★</span>
                        <span class="star active" data-val="3">★</span>
                        <span class="star active" data-val="4">★</span>
                        <span class="star active" data-val="5">★</span>
                    </div>
                    <input type="hidden" name="rating" value="5" class="rating-input">
                    <textarea name="content" class="form-control" style="height:60px;margin-top:8px;" placeholder="说点什么吧...（选填）"></textarea>
                    <button type="submit" class="btn btn-primary btn-sm" style="margin-top:8px;">提交评价</button>
                </form>
            </div>
            <% } %>
        </div>
        <% } %>
    </div>
</div>

<div id="toast" class="toast"></div>
<script src="<%= ctx %>/js/main.js"></script>
<script>
// 星级评分交互
document.querySelectorAll('.star-rating').forEach(group => {
    const stars = group.querySelectorAll('.star');
    const input = group.parentElement.querySelector('.rating-input');
    stars.forEach(star => {
        star.addEventListener('click', function() {
            const val = parseInt(this.dataset.val);
            if (input) input.value = val;
            stars.forEach((s, i) => s.classList.toggle('active', i < val));
        });
        star.addEventListener('mouseenter', function() {
            const val = parseInt(this.dataset.val);
            stars.forEach((s, i) => s.classList.toggle('active', i < val));
        });
    });
    group.addEventListener('mouseleave', function() {
        const cur = input ? parseInt(input.value) : 5;
        stars.forEach((s, i) => s.classList.toggle('active', i < cur));
    });
});
</script>
</body>
</html>
