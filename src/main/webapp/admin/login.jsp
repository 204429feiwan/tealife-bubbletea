<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String error = (String) request.getAttribute("error");
    String ctx = request.getContextPath();
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>管理员登录 · TeaLife</title>
    <link rel="stylesheet" href="<%= ctx %>/css/style.css">
    <style>
        .auth-wrap { display:flex; align-items:center; justify-content:center; min-height:100vh; background:linear-gradient(135deg,#3d3226,#4a6741); }
        .auth-card { background:#fff; width:380px; padding:44px 40px; border-radius:16px; box-shadow:0 12px 48px rgba(0,0,0,.2); }
        .auth-card .logo { text-align:center; font-size:28px; font-weight:700; color:#4a6741; margin-bottom:4px; }
        .auth-card .sub { text-align:center; font-size:13px; color:#8c8075; margin-bottom:28px; }
        .auth-card .form-control { width:100%; height:46px; margin-bottom:16px; }
        .auth-card .btn { width:100%; height:46px; }
        .alert { text-align:center; padding:10px; border-radius:8px; margin-bottom:16px; font-size:13px; background:#fff0f0; color:#c0392b; }
        .tip { text-align:center; margin-top:20px; font-size:13px; color:#8c8075; }
        .tip a { color:#5b8c5a; }
    </style>
</head>
<body>
<div class="auth-wrap">
    <div class="auth-card">
        <div class="logo">🍵 TeaLife</div>
        <div class="sub">管理员后台登录</div>
        <% if (error != null) { %><div class="alert"><%= error %></div><% } %>
        <form action="<%= ctx %>/user/login" method="post">
            <input type="hidden" name="redirect" value="admin">
            <input type="text" name="username" class="form-control" placeholder="管理员账号" required>
            <input type="password" name="password" class="form-control" placeholder="密码" required>
            <button type="submit" class="btn btn-primary">登 录</button>
        </form>
        <div class="tip"><a href="<%= ctx %>/home">← 返回前台</a></div>
    </div>
</div>
</body>
</html>
