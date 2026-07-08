<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.bubbletea.entity.*, java.util.*" %>
<%
    List<Map<String, Object>> scoredList = (List<Map<String, Object>>) request.getAttribute("scoredList");
    User user = (User) session.getAttribute("user");
    String ctx = request.getContextPath();
    String[] medals = {"🥇","🥈","🥉","4️⃣","5️⃣"};
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>为你推荐 · TeaLife</title>
    <link rel="stylesheet" href="<%= ctx %>/css/style.css">
    <style>
        .rec-hero {
            background: linear-gradient(135deg, #2e3d2e 0%, #4a6741 50%, #5b8c5a 100%);
            border-radius: 20px;
            padding: 48px 40px;
            margin-bottom: 36px;
            text-align: center;
            position: relative;
            overflow: hidden;
            box-shadow: 0 12px 40px rgba(61,50,38,.15);
        }
        .rec-hero::before {
            content: '';
            position: absolute;
            top: -50%; right: -20%;
            width: 400px; height: 400px;
            background: radial-gradient(circle, rgba(255,255,255,.08) 0%, transparent 70%);
            border-radius: 50%;
        }
        .rec-hero::after {
            content: '';
            position: absolute;
            bottom: -30%; left: -10%;
            width: 300px; height: 300px;
            background: radial-gradient(circle, rgba(255,255,255,.05) 0%, transparent 70%);
            border-radius: 50%;
        }
        .rec-hero h2 { font-size: 28px; color: #fff; margin-bottom: 8px; position: relative; z-index: 1; }
        .rec-hero p { color: rgba(255,255,255,.75); font-size: 15px; position: relative; z-index: 1; }
        .rec-hero .pref-tags { display: flex; justify-content: center; gap: 8px; margin-top: 16px; position: relative; z-index: 1; flex-wrap: wrap; }
        .rec-hero .pref-tags span { background: rgba(255,255,255,.15); color: rgba(255,255,255,.9); padding: 4px 14px; border-radius: 14px; font-size: 12px; }
        .rec-grid { display: flex; flex-direction: column; gap: 20px; }
        .rec-row {
            display: flex; align-items: stretch;
            background: #fff; border-radius: 16px;
            box-shadow: 0 2px 20px rgba(0,0,0,.04);
            overflow: hidden; transition: all .3s cubic-bezier(.4,0,.2,1);
            border: 1px solid #f0ebe3;
        }
        .rec-row:hover { transform: translateY(-4px); box-shadow: 0 12px 36px rgba(0,0,0,.1); border-color: #d4c8b8; }
        .rec-row:nth-child(1) { border-left: 4px solid #f5c842; }
        .rec-row:nth-child(2) { border-left: 4px solid #c0c0c0; }
        .rec-row:nth-child(3) { border-left: 4px solid #cd7f32; }
        .rec-row .rank-col {
            width: 90px; min-width: 90px;
            display: flex; flex-direction: column;
            align-items: center; justify-content: center;
            font-size: 32px; gap: 4px;
            background: linear-gradient(180deg, #fdfcf9, #faf7f2);
        }
        .rec-row .rank-num { font-size: 12px; color: #8c8075; font-weight: 700; letter-spacing: .04em; }
        .rec-row .img-col { width: 150px; min-width: 150px; background: #f5f0ea; display: flex; align-items: center; justify-content: center; overflow: hidden; position: relative; }
        .rec-row .img-col img { width: 100%; height: 100%; object-fit: cover; transition: transform .4s ease; }
        .rec-row:hover .img-col img { transform: scale(1.05); }
        .rec-row .img-col .fallback { font-size: 52px; }
        .rec-row .info-col { flex: 1; padding: 24px 28px; display: flex; flex-direction: column; justify-content: center; gap: 10px; }
        .rec-row .brand-line { font-size: 12px; color: #5b8c5a; font-weight: 600; text-transform: uppercase; letter-spacing: .04em; }
        .rec-row .drink-name { font-size: 20px; font-weight: 700; color: #3d3226; }
        .rec-row .desc { font-size: 13px; color: #8c8075; line-height: 1.5; }
        .rec-row .score-line { display: flex; align-items: center; gap: 10px; }
        .rec-row .score-label { font-size: 12px; color: #8c8075; white-space: nowrap; }
        .rec-row .score-bar { flex: 1; height: 8px; background: #eee; border-radius: 4px; overflow: hidden; max-width: 200px; }
        .rec-row .score-fill { height: 100%; border-radius: 4px; transition: width .8s ease; }
        .rec-row:nth-child(1) .score-fill { background: linear-gradient(90deg, #f5c842, #d4a017); }
        .rec-row:nth-child(2) .score-fill { background: linear-gradient(90deg, #a0a0a0, #707070); }
        .rec-row .score-fill { background: linear-gradient(90deg, #5b8c5a, #7cb342); }
        .rec-row .score-val { font-size: 18px; font-weight: 700; color: #d4843a; }
        .rec-row .reasons { display: flex; flex-wrap: wrap; gap: 6px; }
        .rec-row .reasons span { font-size: 11px; background: #f0f7e8; color: #4a6741; padding: 3px 12px; border-radius: 12px; font-weight: 500; }
        .rec-row .action-col {
            width: 140px; min-width: 140px;
            display: flex; flex-direction: column;
            align-items: center; justify-content: center;
            gap: 14px; padding: 24px 20px;
            background: linear-gradient(180deg, #fdfcf9, #faf7f2);
        }
        .rec-row .action-col .price { font-size: 24px; font-weight: 700; color: #d4843a; }
        .rec-row .action-col .btn { white-space: nowrap; }
        .rec-row .old-price { text-decoration: line-through; color: #b8a99a; font-size: 13px; }
        .tag-sales { background: #fff3e0!important; color: #e65100!important; font-weight: 600!important; }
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
    </div>
    <div class="nav-right">
        <span class="user">👤 <%= user.getUsername() %></span>
        <a href="<%= ctx %>/user/logout" class="btn-sm btn-outline">退出</a>
    </div>
</nav>

<div class="container" style="padding-top:32px;max-width:960px;">
    <a href="<%= ctx %>/home" style="color:var(--green-500);font-size:14px;">← 返回首页</a>

    <div class="rec-hero" style="margin-top:20px;">
        <h2>✨ 为你专属推荐</h2>
        <p>根据你的口味偏好与历史购买记录，AI 智能评分排序</p>
        <div class="pref-tags">
            <span>🎯 个性化匹配</span>
            <span>📊 智能评分</span>
            <span>💡 多维度分析</span>
        </div>
    </div>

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
            <div class="rank-col"><%= medals[rank-1] %><span class="rank-num">TOP <%= rank %></span></div>
            <div class="img-col">
                <img src="<%= ctx %>/images/<%= d.getImage() != null ? d.getImage() : "default/drink.svg" %>"
                     alt="<%= d.getName() %>"
                     onerror="this.style.display='none';this.nextElementSibling.style.display='block';">
                <span class="fallback" style="display:none;">🧋</span>
            </div>
            <div class="info-col">
                <div class="brand-line"><%= d.getBrandName() %> · <%= d.getCategoryName() %></div>
                <div class="drink-name"><%= d.getName() %></div>
                <% if (d.getDescription() != null && !d.getDescription().isEmpty()) { %>
                <div class="desc"><%= d.getDescription().length() > 60 ? d.getDescription().substring(0,60)+"…" : d.getDescription() %></div>
                <% } %>
                <div class="score-line">
                    <span class="score-label">匹配度</span>
                    <div class="score-bar"><div class="score-fill" style="width:<%= score %>%"></div></div>
                    <span class="score-val"><%= score %>%</span>
                </div>
                <div class="reasons">
                    <% if (reasons != null) for (String r : reasons) {
                        String cls = r.contains("热销") || r.contains("人气") ? "tag-sales" : ""; %>
                    <span class="<%= cls %>">✓ <%= r %></span>
                    <% } %>
                </div>
            </div>
            <div class="action-col" style="flex-direction:column;gap:12px;">
                <div class="price">¥<%= d.getPrice() %></div>
                <a href="<%= ctx %>/drink/detail?id=<%= d.getId() %>" class="btn btn-accent btn-sm">立即查看</a>
            </div>
        </div>
        <% } %>
    </div>
    <% } %>
</div>
<script src="<%= ctx %>/js/main.js"></script>
</body>
</html>
