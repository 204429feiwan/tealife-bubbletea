<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.bubbletea.entity.*, java.util.*" %>
<%
    Drink drink = (Drink) request.getAttribute("drink");
    User user = (User) session.getAttribute("user");
    String ctx = request.getContextPath();
    List<Review> reviews = (List<Review>) request.getAttribute("reviews");
    Map<String, Object> rating = (Map<String, Object>) request.getAttribute("rating");
    List<Drink> alsoBought = (List<Drink>) request.getAttribute("alsoBought");
    Boolean isFavorited = (Boolean) request.getAttribute("isFavorited");
    long reviewCount = (rating != null && rating.get("count") != null) ? ((Number)rating.get("count")).longValue() : 0;
    double avgRating = (rating != null && rating.get("avg") != null) ? ((Number)rating.get("avg")).doubleValue() : 0;
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title><%= drink.getName() %> · TeaLife</title>
    <link rel="stylesheet" href="<%= ctx %>/css/style.css">
    <style>
        .fav-btn { cursor:pointer; font-size:22px; background:none; border:none; transition:transform .2s; padding:8px; }
        .fav-btn:hover { transform:scale(1.3); }
        .fav-btn.favorited { color:#e74c3c; }
        .review-item { padding:16px 0; border-bottom:1px solid #f5f0ea; }
        .review-item .stars { color:#f0a050; font-size:14px; }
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

<div class="container" style="padding-top:40px;">
    <a href="javascript:history.back()" style="color:var(--green-500);font-size:14px;">← 返回</a>

    <div class="detail-layout" style="margin-top:24px;">
        <div class="detail-img-box">
            <img src="<%= ctx %>/images/<%= drink.getImage() != null ? drink.getImage() : "default/drink.svg" %>"
                 alt="<%= drink.getName() %>"
                 onerror="this.style.display='none';this.nextElementSibling.style.display='flex';">
            <span style="display:none;font-size:80px;position:absolute;">🧋</span>
        </div>
        <div class="detail-info anim-fade-up">
            <div class="brand-line">
                <%= drink.getBrandName() %>
                <% if (user != null) { %>
                <button class="fav-btn <%= isFavorited != null && isFavorited ? "favorited" : "" %>"
                        id="favBtn" title="<%= isFavorited != null && isFavorited ? "已收藏" : "收藏" %>"
                        onclick="toggleFav(<%= drink.getId() %>)">
                    <%= isFavorited != null && isFavorited ? "❤️" : "🤍" %>
                </button>
                <% } %>
            </div>
            <h2><%= drink.getName() %></h2>
            <div class="meta-tags">
                <span>📂 <%= drink.getCategoryName() %></span>
                <span>📊 已售 <%= drink.getSales() %></span>
                <% if (reviewCount > 0) { %>
                <span>⭐ <%= String.format("%.1f", avgRating) %> (<%= reviewCount %>条评价)</span>
                <% } %>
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

    <!-- 协同过滤：大家也买了 -->
    <% if (alsoBought != null && !alsoBought.isEmpty()) { %>
    <div class="page-section">
        <div class="section-title">👥 购买此饮品的用户也买了</div>
        <div class="grid-4">
            <% for (Drink ab : alsoBought) { %>
            <a href="<%= ctx %>/drink/detail?id=<%= ab.getId() %>" class="drink-card">
                <div class="card-img">
                    <img src="<%= ctx %>/images/<%= ab.getImage() != null ? ab.getImage() : "default/drink.svg" %>"
                         alt="<%= ab.getName() %>"
                         onerror="this.style.display='none';this.nextElementSibling.style.display='block';">
                    <span class="img-fallback" style="display:none;">🧋</span>
                </div>
                <div class="card-body">
                    <div class="brand-line"><%= ab.getBrandName() %></div>
                    <div class="drink-name"><%= ab.getName() %></div>
                    <div class="card-footer">
                        <span class="price">¥<%= ab.getPrice() %></span>
                        <span class="sales">已售 <%= ab.getSales() %></span>
                    </div>
                </div>
            </a>
            <% } %>
        </div>
    </div>
    <% } %>

    <!-- 评论区 -->
    <div class="page-section">
        <div class="section-title">📝 用户评价
            <% if (reviewCount > 0) { %>
            <span style="font-size:16px;font-weight:400;color:var(--text-muted);">
                ⭐ <%= String.format("%.1f", avgRating) %> (<%= reviewCount %>条)
            </span>
            <% } %>
        </div>
        <% if (reviews != null && !reviews.isEmpty()) { %>
            <% for (Review rv : reviews) { %>
            <div class="review-item">
                <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:6px;">
                    <span style="font-weight:600;font-size:14px;"><%= rv.getUsername() %></span>
                    <span class="stars"><% for (int i=0;i<rv.getRating();i++) out.print("★"); %><% for (int i=rv.getRating();i<5;i++) out.print("☆"); %></span>
                </div>
                <% if (rv.getContent() != null && !rv.getContent().isEmpty()) { %>
                <p style="color:var(--text-light);font-size:14px;line-height:1.6;"><%= rv.getContent() %></p>
                <% } %>
                <span style="font-size:11px;color:var(--text-muted);"><%= new java.text.SimpleDateFormat("yyyy-MM-dd").format(rv.getCreateTime()) %></span>
            </div>
            <% } %>
        <% } else { %>
        <div style="text-align:center;padding:30px;color:var(--text-muted);">
            <p>暂无评价，成为第一个评价的人吧~</p>
        </div>
        <% } %>
    </div>
</div>

<div id="toast" class="toast"></div>
<script src="<%= ctx %>/js/main.js"></script>
<script>
function toggleFav(drinkId) {
    fetch('<%= ctx %>/favorite/toggle', {
        method:'POST',
        headers:{'Content-Type':'application/x-www-form-urlencoded'},
        body:'drinkId='+drinkId
    }).then(r=>r.json()).then(data=>{
        var btn = document.getElementById('favBtn');
        if (data.favorited) { btn.innerHTML='❤️'; btn.classList.add('favorited'); }
        else { btn.innerHTML='🤍'; btn.classList.remove('favorited'); }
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
