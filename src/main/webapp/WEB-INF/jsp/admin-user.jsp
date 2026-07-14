<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.bubbletea.entity.*, java.util.*" %>
<%
    List<User> users = (List<User>) request.getAttribute("users");
    User editUser = (User) request.getAttribute("editUser");
    String ctx = request.getContextPath();
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>用户管理 · TeaLife 后台</title>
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
        .badge-role { display:inline-block; padding:2px 10px; border-radius:12px; font-size:12px; font-weight:600; }
        .badge-admin { background:#e74c3c; color:#fff; }
        .badge-user { background:#5b8c5a; color:#fff; }
        .form-row { display:flex; gap:12px; align-items:flex-end; flex-wrap:wrap; }
        .form-row .form-group { display:flex; flex-direction:column; gap:4px; }
        .form-row .form-group label { font-size:12px; color:#8c8075; }
        .form-control { height:38px; padding:0 12px; border:1px solid #ddd; border-radius:6px; font-size:13px; }
        select.form-control { min-width:120px; }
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
        <a href="<%= ctx %>/admin/order">📦 订单管理</a>
        <a href="<%= ctx %>/admin/user" class="active">👥 用户管理</a>
        <a href="<%= ctx %>/home">← 返回前台</a>
    </aside>
    <main class="main">
        <h2><%= editUser != null ? "编辑用户" : "👥 用户管理" %></h2>

        <% if (editUser != null) { %>
        <div class="form-card">
            <form action="<%= ctx %>/admin/userSave" method="post">
                <input type="hidden" name="id" value="<%= editUser.getId() %>">
                <div class="form-row">
                    <div class="form-group">
                        <label>用户名</label>
                        <input type="text" class="form-control" value="<%= editUser.getUsername() %>" disabled style="background:#f5f5f5;">
                    </div>
                    <div class="form-group">
                        <label>角色</label>
                        <select name="role" class="form-control">
                            <option value="0" <%= editUser.getRole() != null && editUser.getRole() == 0 ? "selected" : "" %>>普通用户</option>
                            <option value="1" <%= editUser.getRole() != null && editUser.getRole() == 1 ? "selected" : "" %>>管理员</option>
                        </select>
                    </div>
                    <div class="form-group">
                        <label>会员等级</label>
                        <select name="membership" class="form-control">
                            <option value="普通会员" <%= "普通会员".equals(editUser.getMembership()) ? "selected" : "" %>>普通会员</option>
                            <option value="银卡会员" <%= "银卡会员".equals(editUser.getMembership()) ? "selected" : "" %>>银卡会员</option>
                            <option value="金卡会员" <%= "金卡会员".equals(editUser.getMembership()) ? "selected" : "" %>>金卡会员</option>
                            <option value="钻石会员" <%= "钻石会员".equals(editUser.getMembership()) ? "selected" : "" %>>钻石会员</option>
                        </select>
                    </div>
                    <div class="form-group">
                        <label>积分</label>
                        <input type="number" name="points" class="form-control" value="<%= editUser.getPoints() != null ? editUser.getPoints() : 0 %>" style="width:100px;">
                    </div>
                    <div class="form-group">
                        <label>&nbsp;</label>
                        <button type="submit" class="btn btn-primary">保存</button>
                    </div>
                    <div class="form-group">
                        <label>&nbsp;</label>
                        <a href="<%= ctx %>/admin/user" class="btn btn-outline">取消</a>
                    </div>
                </div>
            </form>
        </div>
        <% } %>

        <table>
            <thead><tr>
                <th>ID</th><th>用户名</th><th>手机号</th><th>会员等级</th><th>积分</th><th>角色</th><th>注册时间</th><th>操作</th>
            </tr></thead>
            <tbody>
            <% if (users != null) for (User u : users) {
                boolean isAdmin = u.isAdmin();
            %>
            <tr>
                <td><%= u.getId() %></td>
                <td><b><%= u.getUsername() %></b></td>
                <td><%= u.getPhone() != null ? u.getPhone() : "-" %></td>
                <td><%= u.getMembership() != null ? u.getMembership() : "普通会员" %></td>
                <td><%= u.getPoints() != null ? u.getPoints() : 0 %></td>
                <td><span class="badge-role <%= isAdmin ? "badge-admin" : "badge-user" %>"><%= isAdmin ? "管理员" : "普通用户" %></span></td>
                <td><%= u.getCreateTime() != null ? new java.text.SimpleDateFormat("yyyy-MM-dd HH:mm").format(u.getCreateTime()) : "-" %></td>
                <td>
                    <a href="<%= ctx %>/admin/userEdit?id=<%= u.getId() %>" style="background:#5b8c5a;color:#fff;padding:4px 10px;border-radius:4px;">编辑</a>
                </td>
            </tr>
            <% } %>
            </tbody>
        </table>
    </main>
</div>
</body>
</html>
