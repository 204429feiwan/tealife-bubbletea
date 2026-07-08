<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String error = (String) request.getAttribute("error");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>注册 · TeaLife</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <style>
        .auth-wrap { display:flex; align-items:center; justify-content:center; min-height:100vh; background:linear-gradient(135deg,#faf7f2,#e8f0e3); }
        .auth-card { background:#fff; width:400px; padding:44px 40px; border-radius:16px; box-shadow:0 8px 40px rgba(0,0,0,.08); }
        .auth-card .logo { text-align:center; font-size:28px; font-weight:700; color:#4a6741; margin-bottom:6px; }
        .auth-card .sub { text-align:center; font-size:13px; color:#8c8075; margin-bottom:28px; }
        .auth-card .form-group { margin-bottom:20px; }
        .auth-card .form-control { width:100%; height:46px; }
        .auth-card .btn { width:100%; height:46px; font-size:15px; margin-top:8px; }
        .auth-card .tip { text-align:center; margin-top:20px; font-size:13px; color:#8c8075; }
        .auth-card .tip a { color:#5b8c5a; font-weight:600; }
        .alert { text-align:center; padding:10px; border-radius:8px; margin-bottom:16px; font-size:13px; }
        .alert-err { background:#fff0f0; color:#c0392b; }
    </style>
</head>
<body>
<div class="auth-wrap">
    <div class="auth-card">
        <div class="logo">🍵 TeaLife</div>
        <div class="sub">创建你的专属茶饮账户</div>
        <% if (error != null) { %><div class="alert alert-err"><%= error %></div><% } %>
        <form action="${pageContext.request.contextPath}/user/register" method="post" class="auth-form">
            <div class="form-group"><input type="text" name="username" class="form-control" placeholder="用户名" required></div>
            <div class="form-group"><input type="password" name="password" class="form-control" placeholder="密码" required></div>
            <div class="form-group"><input type="text" name="phone" class="form-control" placeholder="手机号（选填）"></div>
            <button type="submit" class="btn btn-primary">注 册</button>
        </form>
        <div class="tip">已有账号？<a href="${pageContext.request.contextPath}/user/login">去登录</a></div>
    </div>
</div>
</body>
</html>
