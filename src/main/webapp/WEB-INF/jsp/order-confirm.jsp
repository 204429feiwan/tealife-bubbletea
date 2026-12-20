<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.bubbletea.entity.*, java.util.*, java.math.BigDecimal" %>
<%
    List<Cart> items = (List<Cart>) request.getAttribute("cartItems");
    BigDecimal total = (BigDecimal) request.getAttribute("total");
    if (total == null) total = BigDecimal.ZERO;
    User user = (User) session.getAttribute("user");
    String ctx = request.getContextPath();

    // 折扣信息
    Map<String, Object> discountInfo = (Map<String, Object>) request.getAttribute("discountInfo");
    BigDecimal originalTotal = total;
    BigDecimal memberDiscount = BigDecimal.ZERO;
    BigDecimal promoDiscount = BigDecimal.ZERO;
    List<UserCoupon> availableCoupons = new ArrayList<>();
    BigDecimal memberRate = BigDecimal.ONE;
    String membership = "";
    Integer userPoints = 0;
    Promotion bestPromotion = null;
    List<Promotion> activePromotions = new ArrayList<>();
    if (discountInfo != null) {
        originalTotal = (BigDecimal) discountInfo.getOrDefault("originalTotal", total);
        memberDiscount = (BigDecimal) discountInfo.getOrDefault("memberDiscount", BigDecimal.ZERO);
        promoDiscount = (BigDecimal) discountInfo.getOrDefault("promoDiscount", BigDecimal.ZERO);
        availableCoupons = (List<UserCoupon>) discountInfo.getOrDefault("availableCoupons", new ArrayList<>());
        memberRate = (BigDecimal) discountInfo.getOrDefault("memberRate", BigDecimal.ONE);
        membership = (String) discountInfo.getOrDefault("membership", "");
        userPoints = (Integer) discountInfo.getOrDefault("userPoints", 0);
        bestPromotion = (Promotion) discountInfo.get("bestPromotion");
        activePromotions = (List<Promotion>) discountInfo.getOrDefault("activePromotions", new ArrayList<>());
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>确认订单 · TeaLife</title>
    <link rel="stylesheet" href="<%= ctx %>/css/style.css">
    <style>
        .confirm-card { background:#fff; border-radius:12px; padding:32px; box-shadow:0 2px 16px rgba(0,0,0,.06); }
        .confirm-item { display:flex; justify-content:space-between; align-items:center; padding:16px 0; border-bottom:1px solid #f5f0ea; }
        .confirm-item .name { font-weight:600; }
        .confirm-item .spec { font-size:12px; color:#8c8075; }
        .confirm-item .amount { font-weight:700; color:#d4843a; }
        .total-section { display:flex; justify-content:space-between; align-items:center; padding-top:24px; margin-top:24px; border-top:2px solid #f5f0ea; }
        .total-section .total-label { font-size:18px; font-weight:600; }
        .total-section .total-price { font-size:28px; font-weight:700; color:#d4843a; }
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

<div class="container" style="padding-top:36px;max-width:700px;">
    <a href="<%= ctx %>/cart/list" style="color:#5b8c5a;font-size:14px;">← 返回购物车</a>
    <div class="section-title" style="margin-top:20px;">📋 确认订单</div>

    <div class="confirm-card">
        <% for (Cart c : items) { %>
        <div class="confirm-item">
            <div>
                <div class="name"><%= c.getDrinkName() %> × <%= c.getNumber() %></div>
                <div class="spec"><%= c.getSweetness() %> / <%= c.getTemperature() %>
                <% if (c.getRemark() != null && !c.getRemark().isEmpty()) { %> / <%= c.getRemark() %><% } %></div>
            </div>
            <div class="amount">¥<%= c.getSubtotal() %></div>
        </div>
        <% } %>

        <!-- 折扣明细 -->
        <div style="background:#faf7f2;border-radius:10px;padding:20px;margin-top:24px;">
            <div style="display:flex;justify-content:space-between;padding:6px 0;font-size:14px;color:#3d3226;">
                <span>商品小计</span>
                <span style="font-weight:600;">¥<span id="subtotalVal"><%= originalTotal %></span></span>
            </div>

            <%-- 会员折扣 --%>
            <% if (memberDiscount.compareTo(BigDecimal.ZERO) > 0) { %>
            <div style="display:flex;justify-content:space-between;padding:6px 0;font-size:14px;color:#d4843a;">
                <span>👑 <%= membership %> (<%= new BigDecimal("1").subtract(memberRate).multiply(new BigDecimal("100")).intValue() %>%off)</span>
                <span style="font-weight:600;">-¥<span id="memberVal"><%= memberDiscount %></span></span>
            </div>
            <% } %>

            <%-- 促销优惠 --%>
            <% if (bestPromotion != null && promoDiscount.compareTo(BigDecimal.ZERO) > 0) { %>
            <div style="display:flex;justify-content:space-between;padding:6px 0;font-size:14px;color:#e65100;">
                <span>🎉 <%= bestPromotion.getName() %></span>
                <span style="font-weight:600;">-¥<span id="promoVal"><%= promoDiscount %></span></span>
            </div>
            <% } %>

            <%-- 优惠券选择 --%>
            <% if (availableCoupons != null && !availableCoupons.isEmpty()) { %>
            <div style="padding:6px 0;border-top:1px dashed #e0d8ce;margin-top:6px;">
                <label style="font-size:13px;color:#5b8c5a;font-weight:600;">🎫 选择优惠券</label>
                <select name="couponId" id="couponSelect" style="width:100%;margin-top:4px;padding:8px;border:1px solid #ddd;border-radius:8px;font-size:13px;" onchange="recalc()">
                    <option value="0">不使用优惠券</option>
                    <% for (UserCoupon uc : availableCoupons) {
                        Coupon cpn = uc.getCoupon();
                        if (cpn == null) continue;
                    %>
                    <option value="<%= uc.getId() %>" data-type="<%= cpn.getType() %>" data-value="<%= cpn.getValue() %>" data-min="<%= cpn.getMinAmount() %>">
                        <%= cpn.getName() %> (<%= cpn.getDiscountDesc() %>)
                    </option>
                    <% } %>
                </select>
            </div>
            <% } %>

            <%-- 积分抵现 --%>
            <% if (userPoints != null && userPoints >= 100) { %>
            <div style="padding:6px 0;border-top:1px dashed #e0d8ce;margin-top:6px;">
                <label style="font-size:13px;color:#5b8c5a;font-weight:600;">💰 积分抵现（100分=1元，当前 <%= userPoints %> 分）</label>
                <input type="number" name="usePoints" id="usePoints" min="0" max="<%= userPoints %>" step="100" value="0" style="width:100%;margin-top:4px;padding:8px;border:1px solid #ddd;border-radius:8px;font-size:13px;" onchange="recalc()" placeholder="输入使用的积分（100的倍数）">
            </div>
            <% } %>

            <div style="display:flex;justify-content:space-between;padding-top:14px;margin-top:10px;border-top:2px solid #e0d8ce;">
                <span style="font-size:18px;font-weight:700;">应付</span>
                <span style="font-size:26px;font-weight:800;color:#d4843a;">¥<span id="finalTotal"><%= originalTotal.subtract(memberDiscount).subtract(promoDiscount).max(BigDecimal.ZERO) %></span></span>
            </div>
        </div>

        <form action="<%= ctx %>/order/create" method="post" style="margin-top:20px;">
            <input type="hidden" name="couponId" id="couponIdInput" value="0">
            <input type="hidden" name="usePoints" id="usePointsInput" value="0">
            <button type="submit" class="btn btn-accent btn-lg" style="width:100%;">✅ 确认下单</button>
        </form>
    </div>
</div>

<script>
var origTotal = <%= originalTotal %>;

function recalc() {
    var finalTotal = origTotal;
    var memberVal = <%= memberDiscount %>;
    var promoVal = <%= promoDiscount %>;
    var couponDiscount = 0;

    // 优惠券折扣
    var sel = document.getElementById('couponSelect');
    if (sel && sel.value > 0) {
        var opt = sel.options[sel.selectedIndex];
        var type = opt.getAttribute('data-type');
        var value = parseFloat(opt.getAttribute('data-value'));
        var min = parseFloat(opt.getAttribute('data-min'));

        if (origTotal >= min) {
            if (type === 'FIXED') {
                couponDiscount = value;
            } else {
                couponDiscount = Math.round(origTotal * (1 - value) * 100) / 100;
            }
        }
        document.getElementById('couponIdInput').value = sel.value;
    } else {
        document.getElementById('couponIdInput').value = '0';
    }

    // 积分抵现
    var pointsDiscount = 0;
    var ptsInput = document.getElementById('usePoints');
    if (ptsInput && ptsInput.value > 0) {
        pointsDiscount = Math.round(parseInt(ptsInput.value) / 100 * 100) / 100;
    }

    var usePointsInput = document.getElementById("usePointsInput");
    if (usePointsInput) usePointsInput.value = ptsInput ? ptsInput.value : "0";

    finalTotal = origTotal - memberVal - promoVal - couponDiscount - pointsDiscount;
    if (finalTotal < 0) finalTotal = 0;

    document.getElementById('finalTotal').textContent = finalTotal.toFixed(2);
}
</script>
<script src="<%= ctx %>/js/main.js"></script>
</body>
</html>
