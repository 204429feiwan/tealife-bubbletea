<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.bubbletea.entity.*, java.util.*" %>
<%
    List<Orders> orders = (List<Orders>) request.getAttribute("orders");
    Orders detail = (Orders) request.getAttribute("order");
    String ctx = request.getContextPath();
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>订单管理 · TeaLife 后台</title>
    <link rel="stylesheet" href="<%= ctx %>/css/style.css">
    <style>
        .admin-layout { display:flex; min-height:100vh; }
        .sidebar { width:220px; background:#3d3226; color:#fff; padding:24px 0; flex-shrink:0; }
        .sidebar .brand { padding:0 24px 24px; font-size:20px; font-weight:700; border-bottom:1px solid rgba(255,255,255,.1); margin-bottom:16px; }
        .sidebar a { display:block; padding:12px 24px; color:rgba(255,255,255,.75); font-size:14px; transition:.2s; }
        .sidebar a:hover, .sidebar a.active { background:rgba(255,255,255,.1); color:#fff; }
        .main { flex:1; background:#f5f0ea; padding:32px; }
        .main h2 { font-size:22px; margin-bottom:24px; }
        table { width:100%; border-collapse:collapse; background:#fff; border-radius:8px; overflow:hidden; }
        th { background:#3d3226; color:#fff; padding:12px; font-size:13px; text-align:left; }
        td { padding:10px 12px; border-bottom:1px solid #eee; font-size:13px; }
    </style>
</head>
<body>
<div class="admin-layout">
    <aside class="sidebar">
        <div class="brand">🍵 TeaLife 后台</div>
        <a href="<%= ctx %>/admin/home">📊 控制台</a>
        <a href="<%= ctx %>/admin/dashboard">📈 数据大屏</a>
        <a href="<%= ctx %>/admin/drink">🧋 饮品管理</a>
        <a href="<%= ctx %>/admin/brand">🏷️ 品牌管理</a>
        <a href="<%= ctx %>/admin/order" class="active">📦 订单管理</a>
        <a href="<%= ctx %>/admin/user">👥 用户管理</a>
        <a href="<%= ctx %>/home">← 返回前台</a>
    </aside>
    <main class="main">
        <% if (detail != null) {
            int sc = detail.getStatusCode(); %>
        <h2>订单 #<%= detail.getId() %> 详情</h2>
        <a href="<%= ctx %>/admin/order" style="font-size:14px;color:#5b8c5a;">← 返回列表</a>
        <div style="background:#fff;border-radius:12px;padding:24px;margin-top:16px;">
            <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:20px;">
                <span style="font-size:14px;color:#8c8075;"><%= new java.text.SimpleDateFormat("yyyy-MM-dd HH:mm:ss").format(detail.getCreateTime()) %></span>
                <form action="<%= ctx %>/admin/orderStatus" method="post" style="display:flex;gap:8px;align-items:center;">
                    <input type="hidden" name="id" value="<%= detail.getId() %>">
                    <select name="status" class="form-control" style="width:120px;height:36px;font-size:13px;">
                        <option value="待制作" <%= "待制作".equals(detail.getStatus()) ? "selected" : "" %>>待制作</option>
                        <option value="制作中" <%= "制作中".equals(detail.getStatus()) ? "selected" : "" %>>制作中</option>
                        <option value="已完成" <%= "已完成".equals(detail.getStatus()) ? "selected" : "" %>>已完成</option>
                    </select>
                    <button type="submit" class="btn btn-accent btn-sm">更新状态</button>
                </form>
            </div>
            <div class="steps" style="margin-bottom:24px;">
                <div class="step done"><div class="circle">✅</div><div class="label">待制作</div></div>
                <div class="step <%= sc >= 1 ? "done" : (sc == 0 ? "active" : "pending") %>"><div class="circle"><%= sc >= 1 ? "✅" : "2" %></div><div class="label">制作中</div></div>
                <div class="step <%= sc >= 2 ? "done" : "pending" %>"><div class="circle"><%= sc >= 2 ? "✅" : "3" %></div><div class="label">已完成</div></div>
            </div>
            <% for (OrderItem oi : detail.getItems()) { %>
            <div style="display:flex;justify-content:space-between;padding:12px 0;border-bottom:1px solid #eee;">
                <span><b><%= oi.getDrinkName() %></b> ×<%= oi.getNumber() %></span>
                <span style="color:#d4843a;font-weight:600;">¥<%= oi.getSubtotal() %></span>
            </div>
            <% } %>
            <div style="text-align:right;margin-top:16px;font-size:20px;font-weight:700;color:#d4843a;">合计 ¥<%= detail.getTotalPrice() %></div>
        </div>
        <% } else { %>
        <h2>📦 订单管理</h2>
        <table>
            <thead><tr><th>ID</th><th>用户ID</th><th>金额</th><th>状态</th><th>时间</th><th>操作</th></tr></thead>
            <tbody>
            <% if (orders != null) for (Orders o : orders) {
                int sc = o.getStatusCode(); %>
            <tr>
                <td><b>#<%= o.getId() %></b></td>
                <td><%= o.getUserId() %></td>
                <td>¥<%= o.getTotalPrice() %></td>
                <td><span class="badge <%= sc == 0 ? "badge-orange" : (sc == 1 ? "badge-blue" : "badge-green") %>"><%= o.getStatus() %></span></td>
                <td><%= new java.text.SimpleDateFormat("MM-dd HH:mm").format(o.getCreateTime()) %></td>
                <td><a href="<%= ctx %>/admin/orderDetail?id=<%= o.getId() %>" style="color:#5b8c5a;font-weight:600;">查看详情</a></td>
            </tr>
            <% } %>
            </tbody>
        </table>
        <% } %>
    </main>
</div>
</body>
</html>
