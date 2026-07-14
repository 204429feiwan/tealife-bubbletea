<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.bubbletea.entity.*, java.util.*" %>
<%
    List<Brand>   brands   = (List<Brand>)   request.getAttribute("brands");
    List<Drink>   cfDrinks = (List<Drink>)   request.getAttribute("cfDrinks");
    User user = (User) session.getAttribute("user");
    Boolean hasPref = (Boolean) request.getAttribute("hasPreference");
    String timeHint = (String) request.getAttribute("timeHint");
    String toast = (String) session.getAttribute("toast");
    if (toast != null) session.removeAttribute("toast");
    String ctx = request.getContextPath();
    List<Promotion> activePromotions = (List<Promotion>) request.getAttribute("activePromotions");
    Integer couponCount = (Integer) request.getAttribute("couponCount");
    List<Drink> topSales = (List<Drink>) request.getAttribute("topSales");
    List<Map<String, Object>> homeRec = (List<Map<String, Object>>) request.getAttribute("homeRecommend");

    java.util.Map<Integer,String> taglines = new java.util.HashMap<>();
    taglines.put(1, "新茶饮开创者");
    taglines.put(2, "一杯好茶一口软欧包");
    taglines.put(3, "中式国风鲜茶奶泡");
    taglines.put(4, "高性价比国民茶饮");
    taglines.put(5, "东方茶韵经典传承");
    taglines.put(6, "鲜果茶开创者");

    /* 热门饮品前三名（用于轮播第三张） */
    List<Drink> top3 = (topSales != null && topSales.size() >= 3)
        ? topSales.subList(0, 3) : new ArrayList<Drink>();
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>TeaLife · 多品牌茶饮在线点单与推荐</title>
    <link rel="stylesheet" href="<%= ctx %>/css/style.css">
    <link rel="stylesheet" href="<%= ctx %>/css/home.css">
</head>
<body>

<!-- ===== 导航栏 ===== -->
<nav class="navbar">
    <a href="<%= ctx %>/home" class="brand"><span class="icon">🍵</span> TeaLife</a>
    <div class="nav-links">
        <a href="<%= ctx %>/home" class="active">首页</a>
        <a href="<%= ctx %>/drink/list">发现茶饮</a>
        <a href="<%= ctx %>/recommend">我的推荐</a>
        <a href="<%= ctx %>/cart/list">🛒 购物车</a>
        <a href="<%= ctx %>/order/list">📦 订单</a>
        <% if (user != null) { %><a href="<%= ctx %>/favorite/list">❤️ 收藏</a><% } %>
        <% if (user != null) { %><a href="<%= ctx %>/coupon/list">🎫 优惠券<% if (couponCount != null && couponCount > 0) { %><span class="nav-badge"><%= couponCount %></span><% } %></a><% } %>
    </div>
    <div class="nav-right">
        <% if (user != null) { %>
            <span class="user-group">
                <span class="user"><%= user.getMembership() != null ? "["+user.getMembership()+"]" : "" %> 👤 <%= user.getUsername() %>
                <% if (user.getPoints() != null && user.getPoints() > 0) { %><span class="user-points">💰<%= user.getPoints() %>分</span><% } %></span>
            </span>
            <span class="action-group">
                <% if (user.isAdmin()) { %><a href="<%= ctx %>/admin/home" class="btn-sm btn-outline">后台</a><% } %>
                <a href="<%= ctx %>/user/logout" class="btn-sm btn-outline">退出</a>
            </span>
        <% } else { %>
            <span class="action-group">
                <a href="<%= ctx %>/user/login" class="btn-sm btn-outline">登录</a>
                <a href="<%= ctx %>/user/register" class="btn-sm btn-primary">注册</a>
            </span>
        <% } %>
        <button id="themeToggle" class="btn-sm btn-outline" title="切换深色模式">🌙</button>
    </div>
</nav>

<div class="page-wrap">

<!-- ===== Hero ===== -->
<section class="hero">
    <div class="hero-left">
        <span class="hero-badge">✨ 智能推荐</span>
        <h1>发现你的专属茶饮</h1>
        <p class="hero-sub">根据你的口味，推荐喜欢的每一杯</p>
        <a href="<%= ctx %>/drink/list" class="hero-btn">立即探索 →</a>
        <div class="hero-stat-line">📊 已帮助 10,000+ 用户找到喜欢的茶饮</div>
    </div>

    <div class="hero-right" id="heroCarousel">
        <!-- Slide 1 -->
        <div class="hero-slide ai-slide active"><div class="hs-bg"></div></div>
        <!-- Slide 2 -->
        <div class="hero-slide brand-slide"><div class="hs-bg"></div></div>
        <!-- Slide 3 -->
        <div class="hero-slide hot-slide"><div class="hs-bg"></div></div>
        <div class="hero-dots" id="heroDots"></div>
    </div>
</section>

<!-- ===== 悬浮统计卡片 ===== -->
<div class="stats-float">
    <div class="sf-card">
        <div class="sf-icon">🏷️</div>
        <div>
            <div class="sf-num">6</div>
            <div class="sf-label">合作品牌</div>
        </div>
    </div>
    <div class="sf-card">
        <div class="sf-icon">🧋</div>
        <div>
            <div class="sf-num">50</div>
            <div class="sf-label">精选茶饮</div>
        </div>
    </div>
    <div class="sf-card">
        <div class="sf-icon">😋</div>
        <div>
            <div class="sf-num">10,000+</div>
            <div class="sf-label">累计订单</div>
        </div>
    </div>
</div>

<!-- ===== 快捷入口 ===== -->
<div class="quick-entry">
    <a href="<%= ctx %>/recommend" class="qe-card">
        <div class="qe-icon qe-green">🤖</div>
        <div class="qe-info">
            <div class="qe-title">智能推荐</div>
            <div class="qe-desc">AI 精准匹配你的口味</div>
        </div>
        <span class="qe-arrow">→</span>
    </a>
    <a href="<%= ctx %>/drink/list" class="qe-card">
        <div class="qe-icon qe-amber">🏷️</div>
        <div class="qe-info">
            <div class="qe-title">精选品牌</div>
            <div class="qe-desc">五大品牌一站探索</div>
        </div>
        <span class="qe-arrow">→</span>
    </a>
    <a href="<%= ctx %>/drink/list" class="qe-card">
        <div class="qe-icon qe-blue">📂</div>
        <div class="qe-info">
            <div class="qe-title">分类浏览</div>
            <div class="qe-desc">果茶·奶茶·纯茶·咖啡</div>
        </div>
        <span class="qe-arrow">→</span>
    </a>
</div>

<%-- ===== 促销横幅 ===== --%>
<% if (activePromotions != null && !activePromotions.isEmpty()) { %>
<div class="promo-bar-home home-section">
    <div class="promo-inner">
        🎉
        <% for (Promotion p : activePromotions) { %>
            <span class="promo-tag"><%= p.getName() %></span>
            <%= p.getDescription() %>
        <% } %>
        <a href="<%= ctx %>/drink/list" class="promo-link">立即选购 →</a>
    </div>
</div>
<% } %>

<%-- ===== 偏好栏 ===== --%>
<% if (user != null) { %>
<div class="pref-bar-home home-section">
    <div class="pref-inner">
        <% if (hasPref != null && hasPref) { %>
            <span class="pref-text">✨ 已根据你的口味<span class="highlight">精选推荐</span></span>
            <span class="pref-btns">
                <a href="<%= ctx %>/recommend" class="btn-home-sm btn-home-accent">查看推荐</a>
                <a href="<%= ctx %>/recommend/surprise" class="btn-home-sm btn-home-primary">🎲 随便喝啥</a>
            </span>
        <% } else { %>
            <span class="pref-text">🎯 设置偏好，获取个性化推荐</span>
            <span class="pref-btns">
                <a href="<%= ctx %>/preference/page" class="btn-home-sm btn-home-primary">设置偏好</a>
                <a href="<%= ctx %>/recommend/learn" class="btn-home-sm btn-home-outline">🤖 智能学习</a>
            </span>
        <% } %>
        <span class="pref-hint"><%= timeHint != null ? timeHint : "" %></span>
    </div>
</div>
<% } %>

<%-- ===== 精选品牌 ===== --%>
<div class="home-section">
    <div class="section-header">
        <span class="sh-title">精选品牌</span>
        <a href="<%= ctx %>/drink/list" class="sh-more">查看全部 →</a>
    </div>
    <div class="brand-grid">
    <% if (brands != null) for (Brand b : brands) { %>
        <a href="<%= ctx %>/drink/list?brand_id=<%= b.getId() %>" class="brand-card">
            <div class="brand-img">
                <img src="<%= ctx %>/images/<%= b.getLogo() != null ? b.getLogo() : "default/drink.svg" %>"
                     alt="<%= b.getName() %>" loading="lazy" onerror="this.style.display='none'">
            </div>
            <span class="brand-name"><%= b.getName() %></span>
            <span class="brand-tagline"><%= taglines.getOrDefault(b.getId(), "") %></span>
        </a>
    <% } %>
    </div>
</div>

<%-- ===== 分类浏览 ===== --%>
<div class="home-section">
    <div class="section-header">
        <span class="sh-title">按分类浏览</span>
        <a href="<%= ctx %>/drink/list" class="sh-more">全部茶饮 →</a>
    </div>
    <div class="cat-grid">
        <a href="<%= ctx %>/drink/list?category_id=1" class="cat-card"><span class="cat-emoji">🍊</span>果茶</a>
        <a href="<%= ctx %>/drink/list?category_id=2" class="cat-card"><span class="cat-emoji">🥛</span>奶茶</a>
        <a href="<%= ctx %>/drink/list?category_id=3" class="cat-card"><span class="cat-emoji">🍃</span>纯茶</a>
        <a href="<%= ctx %>/drink/list?category_id=4" class="cat-card"><span class="cat-emoji">☕</span>咖啡</a>
        <a href="<%= ctx %>/drink/list?category_id=5" class="cat-card"><span class="cat-emoji">🥤</span>鲜榨果汁</a>
    </div>
</div>

<%-- ===== AI 推荐模块 ===== --%>
<% if (user != null && homeRec != null && !homeRec.isEmpty()) { %>
<div class="home-section">
    <div class="ai-module">
        <div class="ai-left">
            <span class="ai-badge">🤖 AI 智能推荐</span>
            <h3>你的专属推荐已就绪</h3>
            <p>每款茶饮都有专属匹配度，越喝越懂你</p>
            <div class="ai-tags">
                <% for (int i = 0; i < Math.min(3, homeRec.size()); i++) {
                    Map<String, Object> item = homeRec.get(i);
                    Drink rd = (Drink) item.get("drink"); %>
                    <span class="ai-tag"><%= rd.getName() %></span>
                <% } %>
                <a href="<%= ctx %>/recommend" class="ai-tag" style="background:#4f7c4d;color:#fff;">查看全部 →</a>
            </div>
        </div>
        <div class="ai-scores">
            <% for (int i = 0; i < Math.min(3, homeRec.size()); i++) {
                Map<String, Object> item = homeRec.get(i);
                Drink rd = (Drink) item.get("drink");
                int score = (Integer) item.get("score"); %>
            <div class="ai-score-item">
                <span class="asi-label"><%= rd.getName() %></span>
                <div class="asi-bar-wrap"><div class="asi-bar" style="width:<%= score %>%"></div></div>
                <span class="asi-pct"><%= score %>%</span>
            </div>
            <% } %>
        </div>
    </div>
</div>
<% } %>

<%-- ===== 猜你喜欢 ===== --%>
<% if (homeRec != null && !homeRec.isEmpty()) { %>
<div class="home-section">
    <div class="section-header">
        <span class="sh-title">💝 猜你喜欢</span>
        <a href="<%= ctx %>/recommend" class="sh-more">更多推荐 →</a>
    </div>
    <div class="drink-grid">
    <% for (Map<String, Object> item : homeRec) {
        Drink rd = (Drink) item.get("drink");
        int rscore = (Integer) item.get("score"); %>
        <a href="<%= ctx %>/drink/detail?id=<%= rd.getId() %>" class="drink-card-new">
            <div class="drink-img">
                <img src="<%= ctx %>/images/<%= rd.getImage() != null ? rd.getImage() : "default/drink.svg" %>"
                     alt="<%= rd.getName() %>" loading="lazy"
                     onerror="this.style.display='none';this.nextElementSibling.style.display='flex';">
                <span class="img-fallback">🧋</span>
                <div class="drink-tags"><span class="drink-tag">匹配 <%= rscore %>%</span></div>
            </div>
            <div class="drink-info">
                <div class="drink-brand"><%= rd.getBrandName() %></div>
                <div class="drink-name"><%= rd.getName() %></div>
                <div class="drink-footer"><span class="drink-price">¥<%= rd.getPrice() %></span></div>
            </div>
        </a>
    <% } %>
    </div>
</div>
<% } %>

<%-- ===== 相似口味 ===== --%>
<% if (cfDrinks != null && !cfDrinks.isEmpty()) { %>
<div class="home-section">
    <div class="section-header">
        <span class="sh-title">🔍 相似口味的人也喜欢</span>
        <a href="<%= ctx %>/drink/list" class="sh-more">发现更多 →</a>
    </div>
    <div class="drink-grid">
    <% for (Drink cd : cfDrinks) { %>
        <a href="<%= ctx %>/drink/detail?id=<%= cd.getId() %>" class="drink-card-new">
            <div class="drink-img">
                <img src="<%= ctx %>/images/<%= cd.getImage() != null ? cd.getImage() : "default/drink.svg" %>"
                     alt="<%= cd.getName() %>" loading="lazy"
                     onerror="this.style.display='none';this.nextElementSibling.style.display='flex';">
                <span class="img-fallback">🧋</span>
            </div>
            <div class="drink-info">
                <div class="drink-brand"><%= cd.getBrandName() %></div>
                <div class="drink-name"><%= cd.getName() %></div>
                <div class="drink-footer"><span class="drink-price">¥<%= cd.getPrice() %></span></div>
            </div>
        </a>
    <% } %>
    </div>
</div>
<% } %>

<%-- ===== 热销排行 ===== --%>
<% if (topSales != null && !topSales.isEmpty()) { %>
<div class="home-section">
    <div class="section-header">
        <span class="sh-title">🔥 热销排行</span>
        <a href="<%= ctx %>/drink/list" class="sh-more">全部茶饮 →</a>
    </div>
    <div class="drink-grid">
    <% String[] medals = {"🥇","🥈","🥉","4️⃣","5️⃣"};
       for (int i = 0; i < topSales.size(); i++) { Drink ts = topSales.get(i); %>
        <a href="<%= ctx %>/drink/detail?id=<%= ts.getId() %>" class="drink-card-new">
            <div class="drink-img">
                <img src="<%= ctx %>/images/<%= ts.getImage() != null ? ts.getImage() : "default/drink.svg" %>"
                     alt="<%= ts.getName() %>" loading="lazy"
                     onerror="this.style.display='none';this.nextElementSibling.style.display='flex';">
                <span class="img-fallback">🧋</span>
                <div class="drink-tags"><span class="drink-tag hot"><%= medals[i] %> TOP<%= i+1 %></span></div>
            </div>
            <div class="drink-info">
                <div class="drink-brand">已售 <%= ts.getSales() %> 杯 · <%= ts.getBrandName() %></div>
                <div class="drink-name"><%= ts.getName() %></div>
                <div class="drink-footer"><span class="drink-price">¥<%= ts.getPrice() %></span></div>
            </div>
        </a>
    <% } %>
    </div>
</div>
<% } %>

</div><!-- /.page-wrap -->

<!-- ===== 页脚 ===== -->
<footer class="home-footer-new">
    <div class="ft-brand">🍵 TeaLife</div>
    <p>多品牌茶饮在线点单与推荐系统 · 发现属于你的那杯茶</p>
    <div class="ft-line"></div>
    <p class="ft-copy">© 2026 TeaLife. All rights reserved.</p>
</footer>

<script src="<%= ctx %>/js/main.js"></script>
<script>
/* ===== Hero 轮播 ===== */
(function(){
    var slides = document.querySelectorAll('#heroCarousel .hero-slide');
    var dotsEl = document.getElementById('heroDots');
    if (slides.length < 2 || !dotsEl) return;

    var current = 0, timer;
    var DURATION = 4000;

    /* 创建圆点 */
    slides.forEach(function(_, i){
        var d = document.createElement('span');
        d.className = 'hero-dot' + (i === 0 ? ' active' : '');
        d.addEventListener('click', function(){ goTo(i); resetTimer(); });
        dotsEl.appendChild(d);
    });

    function goTo(idx) {
        slides.forEach(function(s){ s.classList.remove('active'); });
        slides[idx].classList.add('active');
        dotsEl.querySelectorAll('.hero-dot').forEach(function(d, i){
            d.classList.toggle('active', i === idx);
        });
        current = idx;
    }
    function next(){ goTo((current + 1) % slides.length); }
    function resetTimer(){ clearInterval(timer); timer = setInterval(next, DURATION); }

    /* 鼠标悬停暂停 */
    var hero = document.getElementById('heroCarousel');
    hero.addEventListener('mouseenter', function(){ clearInterval(timer); });
    hero.addEventListener('mouseleave', function(){ resetTimer(); });

    resetTimer();
})();
</script>
<% if (toast != null) { %><script>showToast('<%= toast %>');</script><% } %>
</body>
</html>
