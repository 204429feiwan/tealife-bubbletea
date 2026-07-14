<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.bubbletea.entity.*, java.util.*" %>
<%
    List<Map<String, Object>> scoredList = (List<Map<String, Object>>) request.getAttribute("scoredList");
    List<Drink> timeRec = (List<Drink>) request.getAttribute("timeRec");
    Map<String, Object> tasteRadar = (Map<String, Object>) request.getAttribute("tasteRadar");
    String timeHint = (String) request.getAttribute("timeHint");
    Drink surpriseDrink = (Drink) request.getAttribute("surpriseDrink");
    Integer surpriseScore = (Integer) request.getAttribute("surpriseScore");
    List<String> surpriseReasons = (List<String>) request.getAttribute("surpriseReasons");
    String surpriseTimeHint = (String) request.getAttribute("timeHint");

    User user = (User) session.getAttribute("user");
    String toast = (String) session.getAttribute("toast");
    if (toast != null) session.removeAttribute("toast");
    String ctx = request.getContextPath();
    String[] medals = {"🥇","🥈","🥉","4️⃣","5️⃣"};
    boolean isSurprise = surpriseDrink != null;
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title><%= isSurprise ? "随便喝啥" : "为你推荐" %> · TeaLife</title>
    <link rel="stylesheet" href="<%= ctx %>/css/style.css">
    <script src="https://cdn.jsdelivr.net/npm/echarts@5.5.0/dist/echarts.min.js"></script>
    <style>
        .rec-hero {
            background: linear-gradient(135deg, #2e3d2e 0%, #4a6741 50%, #5b8c5a 100%);
            border-radius: 20px; padding: 48px 40px; margin-bottom: 36px;
            text-align: center; position: relative; overflow: hidden;
            box-shadow: 0 12px 40px rgba(61,50,38,.15);
        }
        .rec-hero::before { content:''; position:absolute; top:-50%; right:-20%; width:400px; height:400px; background:radial-gradient(circle, rgba(255,255,255,.08) 0%, transparent 70%); border-radius:50%; }
        .rec-hero h2 { font-size:28px; color:#fff; margin-bottom:8px; position:relative; z-index:1; }
        .rec-hero p { color:rgba(255,255,255,.75); font-size:15px; position:relative; z-index:1; }
        .rec-grid { display:flex; flex-direction:column; gap:20px; }
        .rec-row { display:flex; align-items:stretch; background:#fff; border-radius:16px; box-shadow:0 2px 20px rgba(0,0,0,.04); overflow:hidden; transition:all .3s; border:1px solid #f0ebe3; }
        .rec-row:hover { transform:translateY(-4px); box-shadow:0 12px 36px rgba(0,0,0,.1); }
        .rec-row:nth-child(1) { border-left:4px solid #f5c842; }
        .rec-row:nth-child(2) { border-left:4px solid #c0c0c0; }
        .rec-row:nth-child(3) { border-left:4px solid #cd7f32; }
        .rec-row .rank-col { width:90px; min-width:90px; display:flex; flex-direction:column; align-items:center; justify-content:center; font-size:32px; background:linear-gradient(180deg,#fdfcf9,#faf7f2); }
        .rec-row .img-col { width:150px; min-width:150px; background:#f5f0ea; display:flex; align-items:center; justify-content:center; overflow:hidden; }
        .rec-row .img-col img { width:100%; height:100%; object-fit:cover; }
        .rec-row .info-col { flex:1; padding:24px 28px; display:flex; flex-direction:column; justify-content:center; gap:10px; }
        .rec-row .brand-line { font-size:12px; color:#5b8c5a; font-weight:600; }
        .rec-row .drink-name { font-size:20px; font-weight:700; color:#3d3226; }
        .rec-row .desc { font-size:13px; color:#8c8075; line-height:1.5; }
        .rec-row .score-line { display:flex; align-items:center; gap:10px; }
        .rec-row .score-bar { flex:1; height:8px; background:#eee; border-radius:4px; overflow:hidden; max-width:200px; }
        .rec-row .score-fill { height:100%; border-radius:4px; background:linear-gradient(90deg,#5b8c5a,#7cb342); }
        .rec-row .score-val { font-size:18px; font-weight:700; color:#d4843a; }
        .rec-row .reasons { display:flex; flex-wrap:wrap; gap:6px; }
        .rec-row .reasons span { font-size:11px; background:#f0f7e8; color:#4a6741; padding:3px 12px; border-radius:12px; }
        .rec-row .action-col { width:140px; display:flex; flex-direction:column; align-items:center; justify-content:center; gap:14px; padding:24px 20px; background:linear-gradient(180deg,#fdfcf9,#faf7f2); }
        .rec-row .action-col .price { font-size:24px; font-weight:700; color:#d4843a; }
        .surprise-card { text-align:center; background:#fff; border-radius:20px; padding:48px; box-shadow:0 8px 40px rgba(0,0,0,.1); animation:scaleIn .6s ease; }
        .surprise-card .drink-name { font-size:32px; font-weight:800; margin:16px 0 8px; }
        .surprise-card .price { font-size:40px; font-weight:800; color:var(--accent); margin-bottom:12px; }
        .spin-again { margin-top:24px; }
        .radar-box { background:#fff; border-radius:16px; padding:24px; box-shadow:0 2px 16px rgba(0,0,0,.06); margin-bottom:24px; }
    </style>
</head>
<body>
<nav class="navbar">
    <a href="<%= ctx %>/home" class="brand"><span class="icon">🍵</span> TeaLife</a>
    <div class="nav-links">
        <a href="<%= ctx %>/home">首页</a>
        <a href="<%= ctx %>/drink/list">发现茶饮</a>
        <a href="<%= ctx %>/recommend" class="active">我的推荐</a>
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

<div class="container" style="padding-top:32px;max-width:960px;">
    <a href="<%= ctx %>/home" style="color:var(--green-500);font-size:14px;">← 返回首页</a>

    <% if (toast != null) { %>
    <div class="alert alert-ok" style="margin-top:16px;"><%= toast %></div>
    <% } %>

    <% if (isSurprise) { %>
    <!-- ===== 随便喝啥 结果 ===== -->
    <div class="surprise-card" style="margin-top:28px;">
        <div style="font-size:48px;">🎲</div>
        <div style="color:var(--green-500);font-weight:600;margin-top:8px;"><%= surpriseTimeHint %></div>
        <div class="drink-name"><%= surpriseDrink.getName() %></div>
        <div style="color:var(--text-muted);"><%= surpriseDrink.getBrandName() %> · <%= surpriseDrink.getCategoryName() %></div>
        <div class="price">¥<%= surpriseDrink.getPrice() %></div>
        <% if (surpriseReasons != null) { %>
        <div style="display:flex;justify-content:center;gap:6px;flex-wrap:wrap;margin-bottom:16px;">
            <% for (String r : surpriseReasons) { %>
            <span style="font-size:11px;background:#f0f7e8;color:#4a6741;padding:3px 12px;border-radius:12px;">✓ <%= r %></span>
            <% } %>
        </div>
        <% } %>
        <a href="<%= ctx %>/drink/detail?id=<%= surpriseDrink.getId() %>" class="btn btn-accent btn-lg">查看详情</a>
        <div class="spin-again">
            <a href="<%= ctx %>/recommend/surprise" class="btn btn-outline">🔄 再来一杯</a>
            <a href="<%= ctx %>/recommend" class="btn btn-outline">📋 查看全部推荐</a>
        </div>
    </div>
    <% } else { %>

    <div class="rec-hero" style="margin-top:20px;">
        <h2>✨ 为你专属推荐</h2>
        <p>根据你的口味偏好与历史购买记录，AI 智能评分排序</p>
        <div class="pref-tags" style="display:flex;justify-content:center;gap:8px;margin-top:16px;">
            <span style="background:rgba(255,255,255,.15);color:rgba(255,255,255,.9);padding:4px 14px;border-radius:14px;font-size:12px;">🎯 个性化匹配</span>
            <span style="background:rgba(255,255,255,.15);color:rgba(255,255,255,.9);padding:4px 14px;border-radius:14px;font-size:12px;">📊 智能评分</span>
            <span style="background:rgba(255,255,255,.15);color:rgba(255,255,255,.9);padding:4px 14px;border-radius:14px;font-size:12px;">💡 多维度分析</span>
        </div>
        <div style="margin-top:20px;position:relative;z-index:1;">
            <a href="<%= ctx %>/recommend/surprise" class="btn btn-white btn-lg">🎲 随便喝啥</a>
            <a href="<%= ctx %>/recommend/learn" class="btn btn-outline btn-lg" style="border-color:rgba(255,255,255,.5);color:#fff;">🤖 智能学习我的口味</a>
        </div>
    </div>

    <!-- 口味雷达图 -->
    <% if (tasteRadar != null && !tasteRadar.isEmpty()) { %>
    <div class="radar-box">
        <h3 style="font-size:16px;margin-bottom:16px;">🎯 你的口味画像</h3>
        <div id="chartRadar" style="height:300px;"></div>
    </div>
    <% } %>

    <!-- 时段推荐 -->
    <% if (timeRec != null && !timeRec.isEmpty()) { %>
    <div class="page-section" style="padding-top:0;padding-bottom:16px;">
        <div class="section-title"><%= timeHint != null ? timeHint : "⏰ 当下推荐" %></div>
        <div class="grid-4">
            <% for (Drink tr : timeRec) { %>
            <a href="<%= ctx %>/drink/detail?id=<%= tr.getId() %>" class="drink-card">
                <div class="card-img">
                    <img src="<%= ctx %>/images/<%= tr.getImage() != null ? tr.getImage() : "default/drink.svg" %>"
                         alt="<%= tr.getName() %>" onerror="this.style.display='none';this.nextElementSibling.style.display='block';">
                    <span class="img-fallback" style="display:none;">🧋</span>
                </div>
                <div class="card-body">
                    <div class="brand-line"><%= tr.getBrandName() %> · 应季推荐</div>
                    <div class="drink-name"><%= tr.getName() %></div>
                    <div class="card-footer"><span class="price">¥<%= tr.getPrice() %></span></div>
                </div>
            </a>
            <% } %>
        </div>
    </div>
    <% } %>

    <!-- TOP5 推荐排行 -->
    <% if (scoredList == null || scoredList.isEmpty()) { %>
    <div class="empty-state"><div class="icon">🔍</div><p>还没有推荐数据</p><a href="<%= ctx %>/preference/page" class="btn btn-primary">设置偏好</a></div>
    <% } else { %>
    <div class="rec-grid">
        <% for (Map<String, Object> item : scoredList) {
            Drink d = (Drink) item.get("drink");
            int score = (Integer) item.get("score");
            int rank = (Integer) item.get("rank");
            List<String> reasons = (List<String>) item.get("reasons"); %>
        <div class="rec-row" style="animation:fadeInUp .5s ease both;animation-delay:<%= (rank-1)*.1 %>s;">
            <div class="rank-col"><%= medals[rank-1] %><span style="font-size:12px;color:#8c8075;font-weight:700;">TOP <%= rank %></span></div>
            <div class="img-col">
                <img src="<%= ctx %>/images/<%= d.getImage() != null ? d.getImage() : "default/drink.svg" %>"
                     alt="<%= d.getName() %>" onerror="this.style.display='none';this.nextElementSibling.style.display='block';">
                <span style="display:none;font-size:52px;">🧋</span>
            </div>
            <div class="info-col">
                <div class="brand-line"><%= d.getBrandName() %> · <%= d.getCategoryName() %></div>
                <div class="drink-name"><%= d.getName() %></div>
                <% if (d.getDescription() != null && !d.getDescription().isEmpty()) { %>
                <div class="desc"><%= d.getDescription().length() > 60 ? d.getDescription().substring(0,60)+"…" : d.getDescription() %></div>
                <% } %>
                <div class="score-line">
                    <span style="font-size:12px;color:#8c8075;">匹配度</span>
                    <div class="score-bar"><div class="score-fill" style="width:<%= Math.min(score,100) %>%"></div></div>
                    <span class="score-val"><%= score %>%</span>
                </div>
                <div class="reasons">
                    <% if (reasons != null) for (String r : reasons) { %>
                    <span>✓ <%= r %></span>
                    <% } %>
                </div>
            </div>
            <div class="action-col">
                <div class="price">¥<%= d.getPrice() %></div>
                <a href="<%= ctx %>/drink/detail?id=<%= d.getId() %>" class="btn btn-accent btn-sm">立即查看</a>
            </div>
        </div>
        <% } %>
    </div>
    <% } %>

    <% } /* end if not surprise */ %>
</div>

<div id="toast" class="toast"></div>
<script src="<%= ctx %>/js/main.js"></script>
<% if (toast != null) { %><script>showToast('<%= toast %>');</script><% } %>

<% if (tasteRadar != null && !tasteRadar.isEmpty()) { %>
<script>
var radarChart = echarts.init(document.getElementById('chartRadar'));
var radarData = [
    <%= tasteRadar.getOrDefault("果茶", 0) %>,
    <%= tasteRadar.getOrDefault("奶茶", 0) %>,
    <%= tasteRadar.getOrDefault("纯茶", 0) %>,
    <%= tasteRadar.getOrDefault("咖啡", 0) %>,
    <%= tasteRadar.getOrDefault("鲜榨果汁", 0) %>,
    <%= tasteRadar.getOrDefault("均价", 0) %>
];
var maxVal = Math.max.apply(null, radarData.filter(function(v){return v < 1000})) || 10;
radarChart.setOption({
    radar: {
        indicator: [
            {name:'果茶', max:Math.max(maxVal,5)},
            {name:'奶茶', max:Math.max(maxVal,5)},
            {name:'纯茶', max:Math.max(maxVal,5)},
            {name:'咖啡', max:Math.max(maxVal,5)},
            {name:'鲜榨果汁', max:Math.max(maxVal,5)}
        ],
        center:['50%','55%'],
        radius:'65%'
    },
    series: [{
        type:'radar',
        data:[{value:radarData,name:'你的口味画像',
            areaStyle:{color:'rgba(91,140,90,.2)'},
            lineStyle:{color:'#5b8c5a',width:2},
            itemStyle:{color:'#5b8c5a'}}]
    }]
});
</script>
<% } %>
</body>
</html>
