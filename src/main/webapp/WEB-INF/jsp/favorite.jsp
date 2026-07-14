<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.bubbletea.entity.*, java.util.*" %>
<%
    List<Favorite> favorites = (List<Favorite>) request.getAttribute("favorites");
    User user = (User) session.getAttribute("user");
    String ctx = request.getContextPath();
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>我的收藏 · TeaLife</title>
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
        <a href="<%= ctx %>/favorite/list" class="active">❤️ 收藏</a>
        <% if (user != null) { %><a href="<%= ctx %>/coupon/list">🎫 优惠券</a><% } %>
    </div>
    <div class="nav-right">
        <% if (user != null) { %>
            <span class="user">👤 <%= user.getUsername() %></span>
            <% if (user.isAdmin()) { %><a href="<%= ctx %>/admin/home" class="btn-sm btn-outline">后台</a><% } %>
            <a href="<%= ctx %>/user/logout" class="btn-sm btn-outline">退出</a>
        <% } %>
    </div>
</nav>

<div class="container" style="padding-top:36px;">
    <div class="section-title">❤️ 我的收藏</div>
    <% if (favorites != null && !favorites.isEmpty()) { %>
    <div class="grid-4">
        <% for (Favorite f : favorites) { %>
        <div class="drink-card" style="position:relative;">
            <a href="<%= ctx %>/drink/detail?id=<%= f.getDrinkId() %>">
                <div class="card-img">
                    <img src="<%= ctx %>/images/<%= f.getDrinkImage() != null ? f.getDrinkImage() : "default/drink.svg" %>"
                         alt="<%= f.getDrinkName() %>"
                         onerror="this.style.display='none';this.nextElementSibling.style.display='block';">
                    <span class="img-fallback" style="display:none;">🧋</span>
                </div>
            </a>
            <button onclick="toggleFav(<%= f.getDrinkId() %>, this)" style="position:absolute;top:8px;right:8px;background:rgba(255,255,255,.85);border:none;border-radius:50%;width:32px;height:32px;cursor:pointer;font-size:16px;z-index:2;">❤️</button>
            <div class="card-body">
                <div class="brand-line"><%= f.getBrandName() %></div>
                <div class="drink-name"><%= f.getDrinkName() %></div>
                <div class="card-footer">
                    <span class="price">¥<%= f.getDrinkPrice() %></span>
                    <span class="sales">已售 <%= f.getSales() %></span>
                </div>
            </div>
        </div>
        <% } %>
    </div>
    <% } else { %>
    <div class="empty-state">
        <div class="icon">💔</div>
        <p>还没有收藏任何饮品</p>
        <a href="<%= ctx %>/drink/list">去发现茶饮 →</a>
    </div>
    <% } %>
</div>

<div id="toast" class="toast"></div>
<script>
function toggleFav(drinkId, btn) {
    fetch('<%= ctx %>/favorite/toggle', {
        method:'POST',
        headers:{'Content-Type':'application/x-www-form-urlencoded'},
        body:'drinkId='+drinkId
    }).then(r=>r.json()).then(data=>{
        if (!data.favorited) {
            btn.closest('.drink-card').style.opacity='0';
            setTimeout(function(){ btn.closest('.drink-card').remove(); }, 300);
        }
        showToast(data.msg);
    });
}
function showToast(msg) {
    var t = document.getElementById('toast');
    t.textContent = msg; t.classList.add('show');
    setTimeout(function(){ t.classList.remove('show'); }, 2000);
}
</script>
</body>
</html>
