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
        .rec-hero { background:linear-gradient(135deg,#fff9f0,#fff3e0,#faf7f2); border-radius:16px; padding:36px 32px; margin-bottom:32px; text-align:center; }
        .rec-hero h2 { font-size:26px; color:#3d3226; margin-bottom:6px; }
        .rec-hero p { color:#8c8075; font-size:14px; }
        .rec-grid { display:flex; flex-direction:column; gap:20px; }
        .rec-row { display:flex; align-items:stretch; background:#fff; border-radius:14px; box-shadow:0 2px 16px rgba(0,0,0,.05); overflow:hidden; transition:.25s; }
        .rec-row:hover { transform:translateY(-3px); box-shadow:0 8px 28px rgba(0,0,0,.1); }
        .rec-row .rank-col { width:80px; min-width:80px; display:flex; flex-direction:column; align-items:center; justify-content:center; font-size:28px; gap:4px; }
        .rec-row .rank-num { font-size:14px; color:#8c8075; font-weight:600; }
        .rec-row .img-col { width:140px; min-width:140px; background:#f5f0ea; display:flex; align-items:center; justify-content:center; overflow:hidden; }
        .rec-row .img-col img { width:100%; height:100%; object-fit:cover; }
        .rec-row .img-col .fallback { font-size:48px; }
        .rec-row .info-col { flex:1; padding:20px 24px; display:flex; flex-direction:column; justify-content:center; }
        .rec-row .brand-line { font-size:12px; color:#5b8c5a; font-weight:600; margin-bottom:4px; }
        .rec-row .drink-name { font-size:19px; font-weight:700; margin-bottom:6px; }
        .rec-row .score-line { display:flex; align-items:center; gap:8px; margin-bottom:8px; }
        .rec-row .score-bar { flex:1; height:6px; background:#eee; border-radius:3px; overflow:hidden; max-width:180px; }
        .rec-row .score-fill { height:100%; border-radius:3px; background:linear-gradient(90deg,#5b8c5a,#7cb342); transition:width .8s ease; }
        .rec-row .reasons { display:flex; flex-wrap:wrap; gap:6px; }
        .rec-row .reasons span { font-size:11px; background:#f0f7e8; color:#4a6741; padding:2px 10px; border-radius:10px; }
        .rec-row .action-col { width:140px; min-width:140px; display:flex; align-items:center; justify-content:center; padding:20px; }
        .rec-row .price { font-size:24px; font-weight:700; color:#d4843a; }
        .rec-row .btn { white-space:nowrap; }
        .tag-sales { background:#fff3e0; color:#e65100; }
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
        <p>根据你的口味偏好，智能评分排序</p>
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
                <div class="score-line">
                    <span style="font-size:13px;color:#8c8075;">匹配度</span>
                    <b style="color:#d4843a;font-size:16px;"><%= score %>%</b>
                    <div class="score-bar"><div class="score-fill" style="width:<%= score %>%"></div></div>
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
