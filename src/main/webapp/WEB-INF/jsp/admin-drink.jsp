<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.bubbletea.entity.*, java.util.*" %>
<%
    List<Drink> drinks = (List<Drink>) request.getAttribute("drinks");
    Drink editDrink = (Drink) request.getAttribute("drink");
    List<Brand> brands = (List<Brand>) request.getAttribute("brands");
    List<Category> categories = (List<Category>) request.getAttribute("categories");
    String ctx = request.getContextPath();
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>饮品管理 · TeaLife 后台</title>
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
        .btn-sm { padding:4px 10px; font-size:12px; border-radius:4px; text-decoration:none; display:inline-block; }
        .btn-edit { background:#5b8c5a; color:#fff; }
        .btn-del { background:#c0392b; color:#fff; }
        .form-card { background:#fff; border-radius:8px; padding:20px; margin-bottom:24px; }
        .form-card input, .form-card select { height:36px; margin-bottom:10px; }
    </style>
</head>
<body>
<div class="admin-layout">
    <aside class="sidebar">
        <div class="brand">🍵 TeaLife 后台</div>
        <a href="<%= ctx %>/admin/home">📊 控制台</a>
        <a href="<%= ctx %>/admin/dashboard">📈 数据大屏</a>
        <a href="<%= ctx %>/admin/drink" class="active">🧋 饮品管理</a>
        <a href="<%= ctx %>/admin/brand">🏷️ 品牌管理</a>
        <a href="<%= ctx %>/admin/order">📦 订单管理</a>
        <a href="<%= ctx %>/admin/user">👥 用户管理</a>
        <a href="<%= ctx %>/home">← 返回前台</a>
    </aside>
    <main class="main">
        <h2><%= editDrink != null ? "编辑饮品" : "🧋 饮品管理" %></h2>

        <%-- 编辑/新增表单 --%>
        <div class="form-card">
            <form action="<%= ctx %>/admin/drinkSave" method="post">
                <input type="hidden" name="id" value="<%= editDrink != null ? editDrink.getId() : "" %>">
                <div style="display:flex;gap:12px;flex-wrap:wrap;">
                    <select name="brand_id" class="form-control" style="flex:1;min-width:120px;">
                        <option value="">选择品牌</option>
                        <% if (brands != null) for (Brand b : brands) { %>
                        <option value="<%= b.getId() %>" <%= editDrink != null && editDrink.getBrandId().equals(b.getId()) ? "selected" : "" %>><%= b.getName() %></option>
                        <% } %>
                    </select>
                    <select name="category_id" class="form-control" style="flex:1;min-width:120px;">
                        <option value="">选择分类</option>
                        <% if (categories != null) for (Category c : categories) { %>
                        <option value="<%= c.getId() %>" <%= editDrink != null && editDrink.getCategoryId().equals(c.getId()) ? "selected" : "" %>><%= c.getName() %></option>
                        <% } %>
                    </select>
                    <input type="text" name="name" class="form-control" placeholder="饮品名称" style="flex:2;min-width:140px;" value="<%= editDrink != null ? editDrink.getName() : "" %>">
                    <input type="text" name="price" class="form-control" placeholder="价格" style="flex:1;min-width:80px;" value="<%= editDrink != null ? editDrink.getPrice() : "" %>">
                    <input type="text" name="image" class="form-control" placeholder="图片名" style="flex:1;min-width:100px;" value="<%= editDrink != null && editDrink.getImage() != null ? editDrink.getImage() : "" %>">
                    <input type="number" name="sales" class="form-control" placeholder="销量" style="flex:1;min-width:70px;" value="<%= editDrink != null ? editDrink.getSales() : "0" %>">
                    <select name="status" class="form-control" style="flex:0.8;min-width:80px;">
                        <option value="1" <%= editDrink != null && editDrink.getStatus() == 1 ? "selected" : "" %>>上架</option>
                        <option value="0" <%= editDrink != null && editDrink.getStatus() == 0 ? "selected" : "" %>>下架</option>
                    </select>
                </div>
                <input type="text" name="description" class="form-control" placeholder="描述" style="width:100%;margin-top:8px;" value="<%= editDrink != null && editDrink.getDescription() != null ? editDrink.getDescription() : "" %>">
                <button type="submit" class="btn btn-primary btn-sm" style="margin-top:8px;"><%= editDrink != null ? "更新" : "新增" %></button>
                <% if (editDrink != null) { %><a href="<%= ctx %>/admin/drink" class="btn btn-outline btn-sm" style="margin-top:8px;">取消</a><% } %>
            </form>
        </div>

        <%-- 饮品列表 --%>
        <table>
            <thead><tr><th>ID</th><th>名称</th><th>品牌</th><th>分类</th><th>价格</th><th>销量</th><th>状态</th><th>操作</th></tr></thead>
            <tbody>
            <% if (drinks != null) for (Drink d : drinks) { %>
            <tr>
                <td><%= d.getId() %></td>
                <td><b><%= d.getName() %></b></td>
                <td><%= d.getBrandName() %></td>
                <td><%= d.getCategoryName() %></td>
                <td>¥<%= d.getPrice() %></td>
                <td><%= d.getSales() %></td>
                <td><span class="badge <%= d.getStatus() == 1 ? "badge-green" : "badge-gray" %>"><%= d.getStatus() == 1 ? "上架" : "下架" %></span></td>
                <td>
                    <a href="<%= ctx %>/admin/drinkEdit?id=<%= d.getId() %>" class="btn-sm btn-edit">编辑</a>
                    <a href="<%= ctx %>/admin/drinkDelete?id=<%= d.getId() %>" class="btn-sm btn-del" data-confirm="确定删除？" onclick="return confirm('确定删除该饮品？')">删除</a>
                </td>
            </tr>
            <% } %>
            </tbody>
        </table>
    </main>
</div>
</body>
</html>
