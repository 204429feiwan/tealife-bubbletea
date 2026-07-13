<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.bubbletea.entity.*, java.util.*" %>
<%
    List<Brand>    brands    = (List<Brand>)    request.getAttribute("brands");
    List<Category> categories = (List<Category>) request.getAttribute("categories");
    List<Drink>    hotDrinks  = (List<Drink>)    request.getAttribute("hotDrinks");
    List<Drink>    cfDrinks   = (List<Drink>)    request.getAttribute("cfDrinks");
    User user = (User) session.getAttribute("user");
    Boolean hasPref = (Boolean) request.getAttribute("hasPreference");
    String timeHint = (String) request.getAttribute("timeHint");
    String toast = (String) session.getAttribute("toast");
    if (toast != null) session.removeAttribute("toast");
    String ctx = request.getContextPath();
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>TeaLife - 多品牌茶饮在线点单与推荐系统</title>
    <link rel="stylesheet" href="<%= ctx %>/css/style.css">
</head>
<body>
<nav class="navbar">
    <a href="<%= ctx %>/home" class="brand"><span class="icon">🍵</span> TeaLife</a>
    <div class="nav-links">
        <a href="<%= ctx %>/home" class="active">首页</a>
        <a href="<%= ctx %>/drink/list">发现茶饮</a>
        <a href="<%= ctx %>/recommend">我的推荐</a>
        <a href="<%= ctx %>/cart/list">🛒 购物车</a>
        <a href="<%= ctx %>/order/list">📦 订单</a>
        <% if (user != null) { %><a href="<%= ctx %>/favorite/list">❤️ 收藏</a><% } %>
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

<section class="banner" style="background:
    linear-gradient(180deg, rgba(0,0,0,.55) 0%, rgba(0,0,0,.35) 100%),
    url('<%= ctx %>/images/banner/banner1.png') center/cover no-repeat;">
    <div class="banner-slide" style="display:block;text-shadow:0 2px 12px rgba(0,0,0,.5);">
        <h1 style="text-shadow:0 3px 16px rgba(0,0,0,.6);">🍵 发现你的专属茶饮</h1>
        <p style="text-shadow:0 2px 8px rgba(0,0,0,.5);">五大品牌 · 四十三款茶饮 · 智能推荐 · 找到属于你的那杯茶</p>
        <a href="<%= ctx %>/drink/list" class="btn btn-white btn-lg">开始探索 →</a>
    </div>
    <div class="banner-slide" style="display:none;text-shadow:0 2px 12px rgba(0,0,0,.5);">
        <h1 style="text-shadow:0 3px 16px rgba(0,0,0,.6);">✨ 喜茶 · 灵感之茶</h1>
        <p style="text-shadow:0 2px 8px rgba(0,0,0,.5);">芝士奶盖系列，每一口都是心动</p>
        <a href="<%= ctx %>/drink/list?brand_id=1" class="btn btn-white btn-lg">探索喜茶 →</a>
    </div>
    <div class="banner-slide" style="display:none;text-shadow:0 2px 12px rgba(0,0,0,.5);">
        <h1 style="text-shadow:0 3px 16px rgba(0,0,0,.6);">🌸 茶颜悦色 · 国风茶饮</h1>
        <p style="text-shadow:0 2px 8px rgba(0,0,0,.5);">声声乌龙、桂花弄，中式茶韵新体验</p>
        <a href="<%= ctx %>/drink/list?brand_id=3" class="btn btn-white btn-lg">探索茶颜悦色 →</a>
    </div>
    <div class="banner-dots"></div>
</section>

<div class="container">
    <% if (user != null) { %>
    <div class="pref-bar">
        <div style="display:flex;align-items:center;gap:12px;">
            <% if (hasPref != null && hasPref) { %>
                <span>✨ 根据你的口味偏好，已为你<span class="highlight">精选推荐</span>茶饮</span>
                <a href="<%= ctx %>/recommend" class="btn btn-accent btn-sm">查看推荐</a>
                <a href="<%= ctx %>/recommend/surprise" class="btn btn-primary btn-sm">🎲 随便喝啥</a>
            <% } else { %>
                <span style="color:var(--text-muted);">🎯 设置口味偏好，获得个性化茶饮推荐</span>
                <a href="<%= ctx %>/preference/page" class="btn btn-primary btn-sm">设置偏好</a>
                <a href="<%= ctx %>/recommend/learn" class="btn btn-outline btn-sm">🤖 智能学习我的口味</a>
            <% } %>
        </div>
        <span style="font-size:13px;color:var(--text-muted);"><%= timeHint != null ? timeHint : "" %></span>
    </div>
    <% } %>

    <!-- 猜你喜欢 -->
    <%
        List<Map<String, Object>> homeRec = (List<Map<String, Object>>) request.getAttribute("homeRecommend");
        if (homeRec != null && !homeRec.isEmpty()) {
    %>
    <div class="page-section" style="padding-bottom:24px;">
        <div class="section-title">💝 猜你喜欢</div>
        <div class="grid-4">
            <% for (Map<String, Object> item : homeRec) {
                Drink rd = (Drink) item.get("drink");
                int rscore = (Integer) item.get("score"); %>
            <a href="<%= ctx %>/drink/detail?id=<%= rd.getId() %>" class="drink-card">
                <div class="card-img">
                    <img src="<%= ctx %>/images/<%= rd.getImage() != null ? rd.getImage() : "default/drink.svg" %>"
                         alt="<%= rd.getName() %>"
                         onerror="this.style.display='none';this.nextElementSibling.style.display='block';">
                    <span class="img-fallback" style="display:none;">🧋</span>
                </div>
                <div class="card-body">
                    <div class="brand-line"><%= rd.getBrandName() %> · 匹配 <%= rscore %>%</div>
                    <div class="drink-name"><%= rd.getName() %></div>
                    <div class="card-footer">
                        <span class="price">¥<%= rd.getPrice() %></span>
                    </div>
                </div>
            </a>
            <% } %>
        </div>
    </div>
    <% } %>

    <!-- 协同过滤：根据你的口味发现 -->
    <% if (cfDrinks != null && !cfDrinks.isEmpty()) { %>
    <div class="page-section" style="padding-top:0;padding-bottom:24px;">
        <div class="section-title">🔍 根据你的口味发现更多</div>
        <div class="grid-4">
            <% for (Drink cd : cfDrinks) { %>
            <a href="<%= ctx %>/drink/detail?id=<%= cd.getId() %>" class="drink-card">
                <div class="card-img">
                    <img src="<%= ctx %>/images/<%= cd.getImage() != null ? cd.getImage() : "default/drink.svg" %>"
                         alt="<%= cd.getName() %>"
                         onerror="this.style.display='none';this.nextElementSibling.style.display='block';">
                    <span class="img-fallback" style="display:none;">🧋</span>
                </div>
                <div class="card-body">
                    <div class="brand-line"><%= cd.getBrandName() %> · 和你口味相似的人也喜欢</div>
                    <div class="drink-name"><%= cd.getName() %></div>
                    <div class="card-footer">
                        <span class="price">¥<%= cd.getPrice() %></span>
                    </div>
                </div>
            </a>
            <% } %>
        </div>
    </div>
    <% } %>

    <!-- 热销排行榜 -->
    <%
        List<Drink> topSales = (List<Drink>) request.getAttribute("topSales");
        if (topSales != null && !topSales.isEmpty()) {
    %>
    <div class="page-section" style="padding-top:0;padding-bottom:24px;">
        <div class="section-title">🔥 热销排行榜</div>
        <div class="grid-5">
            <% String[] topMedals = {"🥇","🥈","🥉","4️⃣","5️⃣"};
               for (int ti = 0; ti < topSales.size(); ti++) {
                   Drink ts = topSales.get(ti); %>
            <a href="<%= ctx %>/drink/detail?id=<%= ts.getId() %>" class="drink-card">
                <div class="card-img">
                    <img src="<%= ctx %>/images/<%= ts.getImage() != null ? ts.getImage() : "default/drink.svg" %>"
                         alt="<%= ts.getName() %>"
                         onerror="this.style.display='none';this.nextElementSibling.style.display='block';">
                    <span class="img-fallback" style="display:none;">🧋</span>
                </div>
                <div class="card-body">
                    <div class="brand-line"><%= topMedals[ti] %> TOP <%= ti+1 %> · 已售 <%= ts.getSales() %></div>
                    <div class="drink-name"><%= ts.getName() %></div>
                    <div class="card-footer">
                        <span class="price">¥<%= ts.getPrice() %></span>
                        <span class="sales"><%= ts.getBrandName() %></span>
                    </div>
                </div>
            </a>
            <% } %>
        </div>
    </div>
    <% } %>

    <div class="page-section" style="padding-top:0;">
        <div class="section-title">🏷️ 热门品牌</div>
        <div class="grid-5">
            <% for (Brand b : brands) { %>
            <a href="<%= ctx %>/drink/list?brand_id=<%= b.getId() %>" class="tag-card">
                <img src="<%= ctx %>/images/<%= b.getLogo() != null ? b.getLogo() : "brand/default.png" %>" alt="<%= b.getName() %>" style="width:40px;height:40px;border-radius:50%;object-fit:cover;">
                <span><%= b.getName() %></span>
            </a>
            <% } %>
        </div>
    </div>

    <div class="page-section" style="padding-top:0;">
        <div class="section-title">📂 按分类浏览</div>
        <div class="grid-5">
            <a href="<%= ctx %>/drink/list?category_id=1" class="tag-card"><span class="emoji">🍊</span>果茶</a>
            <a href="<%= ctx %>/drink/list?category_id=2" class="tag-card"><span class="emoji">🥛</span>奶茶</a>
            <a href="<%= ctx %>/drink/list?category_id=3" class="tag-card"><span class="emoji">🍃</span>纯茶</a>
            <a href="<%= ctx %>/drink/list?category_id=4" class="tag-card"><span class="emoji">☕</span>咖啡</a>
            <a href="<%= ctx %>/drink/list?category_id=5" class="tag-card"><span class="emoji">🧃</span>鲜榨果汁</a>
        </div>
    </div>

    <!-- 热门茶饮 -->
    <% if (hotDrinks != null && !hotDrinks.isEmpty()) { %>
    <div class="page-section" style="padding-top:0;">
        <div class="section-title">🔥 热门茶饮</div>
        <div class="grid-4">
            <% for (Drink d : hotDrinks) { %>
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
    </div>
    <% } %>
</div>

<!-- Toast -->
<div id="toast" class="toast"></div>

<footer style="background:#3d3226;color:rgba(255,255,255,.6);text-align:center;padding:32px 20px;margin-top:48px;font-size:13px;">
    <p style="color:#fff;font-size:16px;font-weight:600;margin-bottom:6px;">🍵 TeaLife</p>
    <p>多品牌茶饮在线点单与推荐系统 · 发现属于你的那杯茶</p>
    <p style="margin-top:8px;">© 2026 TeaLife. All rights reserved.</p>
</footer>

<script src="<%= ctx %>/js/main.js"></script>
<script>
<% if (toast != null) { %>
showToast('<%= toast %>');
<% } %>
</script>
</body>
</html>
