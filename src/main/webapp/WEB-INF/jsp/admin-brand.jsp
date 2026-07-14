<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.bubbletea.entity.*, java.util.*" %>
<%
    List<Brand> brands = (List<Brand>) request.getAttribute("brands");
    Brand editBrand = (Brand) request.getAttribute("brand");
    String ctx = request.getContextPath();
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>品牌管理 · TeaLife 后台</title>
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
        .form-card { background:#fff; border-radius:8px; padding:20px; margin-bottom:24px; }
    </style>
</head>
<body>
<div class="admin-layout">
    <aside class="sidebar">
        <div class="brand">🍵 TeaLife 后台</div>
        <a href="<%= ctx %>/admin/home">📊 控制台</a>
        <a href="<%= ctx %>/admin/dashboard">📈 数据大屏</a>
        <a href="<%= ctx %>/admin/drink">🧋 饮品管理</a>
        <a href="<%= ctx %>/admin/brand" class="active">🏷️ 品牌管理</a>
        <a href="<%= ctx %>/admin/order">📦 订单管理</a>
        <a href="<%= ctx %>/admin/user">👥 用户管理</a>
        <a href="<%= ctx %>/home">← 返回前台</a>
    </aside>
    <main class="main">
        <h2><%= editBrand != null ? "编辑品牌" : "🏷️ 品牌管理" %></h2>

        <div class="form-card">
            <form action="<%= ctx %>/admin/brandSave" method="post">
                <input type="hidden" name="id" value="<%= editBrand != null ? editBrand.getId() : "" %>">
                <div style="display:flex;gap:12px;">
                    <input type="text" name="name" class="form-control" placeholder="品牌名称" style="flex:2;" value="<%= editBrand != null ? editBrand.getName() : "" %>">
                    <input type="text" name="logo" class="form-control" placeholder="Logo文件名" style="flex:1;" value="<%= editBrand != null && editBrand.getLogo() != null ? editBrand.getLogo() : "" %>">
                    <button type="submit" class="btn btn-primary"><%= editBrand != null ? "更新" : "新增" %></button>
                    <% if (editBrand != null) { %><a href="<%= ctx %>/admin/brand" class="btn btn-outline">取消</a><% } %>
                </div>
                <input type="text" name="description" class="form-control" placeholder="品牌描述" style="margin-top:8px;" value="<%= editBrand != null && editBrand.getDescription() != null ? editBrand.getDescription() : "" %>">
            </form>
        </div>

        <table>
            <thead><tr><th>ID</th><th>名称</th><th>Logo</th><th>描述</th><th>操作</th></tr></thead>
            <tbody>
            <% if (brands != null) for (Brand b : brands) { %>
            <tr>
                <td><%= b.getId() %></td>
                <td><b><%= b.getName() %></b></td>
                <td><%= b.getLogo() != null ? b.getLogo() : "-" %></td>
                <td><%= b.getDescription() != null && b.getDescription().length() > 20 ? b.getDescription().substring(0,20)+"…" : (b.getDescription() != null ? b.getDescription() : "-") %></td>
                <td>
                    <a href="<%= ctx %>/admin/brandEdit?id=<%= b.getId() %>" class="btn-sm btn-edit" style="background:#5b8c5a;color:#fff;padding:4px 10px;border-radius:4px;">编辑</a>
                    <a href="<%= ctx %>/admin/brandDelete?id=<%= b.getId() %>" class="btn-sm btn-del" style="background:#c0392b;color:#fff;padding:4px 10px;border-radius:4px;" onclick="return confirm('确定删除？')">删除</a>
                </td>
            </tr>
            <% } %>
            </tbody>
        </table>
    </main>
</div>
</body>
</html>
