<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>${not empty title ? title : '发现茶饮'} · TeaLife</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<nav class="navbar">
    <a href="${pageContext.request.contextPath}/home" class="brand"><span class="icon">🍵</span> TeaLife</a>
    <div class="nav-links">
        <a href="${pageContext.request.contextPath}/home">首页</a>
        <a href="${pageContext.request.contextPath}/drink/list" class="active">发现茶饮</a>
        <a href="${pageContext.request.contextPath}/recommend">我的推荐</a>
        <a href="${pageContext.request.contextPath}/cart/list">🛒 购物车</a>
        <a href="${pageContext.request.contextPath}/order/list">📦 订单</a>
        <c:if test="${not empty sessionScope.user}">
            <a href="${pageContext.request.contextPath}/favorite/list">❤️ 收藏</a>
            <a href="${pageContext.request.contextPath}/coupon/list">🎫 优惠券</a>
        </c:if>
    </div>
    <div class="nav-right">
        <c:choose>
            <c:when test="${not empty sessionScope.user}">
                <span class="user">
                    ${sessionScope.user.membership != null ? '['.concat(sessionScope.user.membership).concat(']') : ''} 👤 ${sessionScope.user.username}
                    <c:if test="${sessionScope.user.points != null && sessionScope.user.points > 0}">
                        <span style="color:var(--accent);margin-left:4px;">💰${sessionScope.user.points}分</span>
                    </c:if>
                </span>
                <c:if test="${sessionScope.user.role == 1}">
                    <a href="${pageContext.request.contextPath}/admin/home" class="btn-sm btn-outline">后台</a>
                </c:if>
                <a href="${pageContext.request.contextPath}/user/logout" class="btn-sm btn-outline">退出</a>
            </c:when>
            <c:otherwise>
                <a href="${pageContext.request.contextPath}/user/login" class="btn-sm btn-outline">登录</a>
                <a href="${pageContext.request.contextPath}/user/register" class="btn-sm btn-primary">注册</a>
            </c:otherwise>
        </c:choose>
        <button id="themeToggle" class="btn-sm btn-outline" style="font-size:16px;" title="切换深色模式">🌙</button>
    </div>
</nav>

<div class="container" style="padding-top:24px;">
    <a href="${pageContext.request.contextPath}/home" style="color:var(--green-500);font-size:14px;">← 返回首页</a>

    <!-- 搜索栏 -->
    <div class="search-wrap" style="margin-top:16px;">
        <input type="text" id="searchDrink" placeholder="🔍 搜索茶饮..." autocomplete="off">
        <div class="search-suggestions" id="searchSuggestions"></div>
    </div>

    <!-- 品牌筛选 -->
    <div class="filter-bar">
        <span class="filter-label">品牌</span>
        <div class="filter-chips">
            <a href="${pageContext.request.contextPath}/drink/list"
               class="filter-chip ${'all' eq filterType ? 'active' : ''}">📋 全部</a>
            <c:forEach items="${brands}" var="b">
                <a href="${pageContext.request.contextPath}/drink/list?brand_id=${b.id}"
                   class="filter-chip ${'brand' eq filterType && filterId eq b.id ? 'active' : ''}">
                    ${b.name}</a>
            </c:forEach>
        </div>
    </div>

    <!-- 分类筛选 -->
    <div class="filter-bar">
        <span class="filter-label">分类</span>
        <div class="filter-chips">
            <c:forEach items="${categories}" var="c">
                <c:set var="emoji" value="${c.name.contains('果茶') ? '🍊' : c.name.contains('奶茶') ? '🥛' : c.name.contains('纯茶') ? '🍃' : c.name.contains('咖啡') ? '☕' : '🧃'}"/>
                <a href="${pageContext.request.contextPath}/drink/list?category_id=${c.id}"
                   class="filter-chip cat ${'category' eq filterType && filterId eq c.id ? 'active' : ''}">
                    <span class="emoji">${emoji}</span>
                    ${c.name}</a>
            </c:forEach>
        </div>
    </div>

    <div class="section-title" style="margin-top:0;">
        <span class="section-marker" aria-hidden="true"></span>
        ${not empty title ? title : '发现茶饮'}
        <span style="font-size:14px;color:var(--text-muted);font-weight:400;">（共 ${not empty drinks ? drinks.size() : 0} 款）</span>
    </div>

    <c:choose>
        <c:when test="${empty drinks}">
            <div class="empty-state">
                <div class="icon">🔍</div>
                <p><b>该分类暂无饮品</b></p>
                <p style="font-size:13px;color:var(--text-muted);">该分类下暂未上架商品，敬请期待</p>
                <a href="${pageContext.request.contextPath}/drink/list" class="btn btn-primary" style="margin-top:12px;">查看全部饮品</a>
            </div>
        </c:when>
        <c:otherwise>
            <div class="grid-4">
                <c:forEach items="${drinks}" var="d">
                    <a href="${pageContext.request.contextPath}/drink/detail?id=${d.id}" class="drink-card">
                        <div class="card-img">
                            <img src="${pageContext.request.contextPath}/images/${not empty d.image ? d.image : 'default/drink.svg'}"
                                 alt="${d.name}"
                                 onerror="this.onerror=null;this.src='${pageContext.request.contextPath}/images/default/drink.svg';">
                            <span class="img-fallback" style="display:none;">🧋</span>
                        </div>
                        <div class="card-body">
                            <div class="brand-line">${d.brandName} · ${d.categoryName}</div>
                            <div class="drink-name">${d.name}</div>
                            <div class="drink-meta">${d.description.length() > 24 ? d.description.substring(0,24).concat('…') : d.description}</div>
                            <div class="card-footer">
                                <span class="price">¥${d.price}</span>
                                <span class="sales">已售 ${d.sales}</span>
                            </div>
                        </div>
                    </a>
                </c:forEach>
            </div>
        </c:otherwise>
    </c:choose>
</div>
<script>window._ctx = '${pageContext.request.contextPath}';</script>
<script src="${pageContext.request.contextPath}/js/main.js"></script>
</body>
</html>
