<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.bubbletea.util.DBUtil, java.sql.*" %>
<%
    StringBuilder report = new StringBuilder();
    boolean dbOk = false;

    Connection conn = null;
    Statement stmt = null;
    ResultSet rs = null;
    try {
        // 1. 获取连接
        conn = DBUtil.getConnection();
        dbOk = (conn != null && !conn.isClosed());
        report.append("<tr><td>数据库连接</td><td class='ok'>✅ 成功</td></tr>");

        // 2. 获取数据库名称
        String dbName = conn.getCatalog();
        report.append("<tr><td>当前数据库</td><td class='ok'>").append(dbName != null ? dbName : "N/A").append("</td></tr>");

        // 3. 查询 tb_brand 数量
        stmt = conn.createStatement();
        rs = stmt.executeQuery("SELECT COUNT(*) FROM tb_brand");
        rs.next();
        int brandCount = rs.getInt(1);
        report.append("<tr><td>tb_brand 表</td><td class='ok'>查询成功，共 <b>").append(brandCount).append("</b> 个品牌</td></tr>");
        rs.close();

        // 4. 列出所有品牌名
        rs = stmt.executeQuery("SELECT name FROM tb_brand ORDER BY id");
        StringBuilder brandNames = new StringBuilder();
        while (rs.next()) {
            if (brandNames.length() > 0) brandNames.append("、");
            brandNames.append(rs.getString("name"));
        }
        report.append("<tr><td>品牌列表</td><td>").append(brandNames).append("</td></tr>");

        // 5. 各表统计
        String[] tables = {"tb_user", "tb_category", "tb_drink", "tb_drink_tag", "tb_user_preference", "tb_cart", "tb_order", "tb_order_item"};
        for (String table : tables) {
            rs = stmt.executeQuery("SELECT COUNT(*) FROM " + table);
            rs.next();
            report.append("<tr><td>").append(table).append("</td><td>").append(rs.getInt(1)).append(" 条</td></tr>");
            rs.close();
        }

    } catch (Exception e) {
        report.append("<tr><td colspan='2' class='err'>❌ 错误: ").append(e.getMessage()).append("</td></tr>");
    } finally {
        DBUtil.close(conn, stmt, rs);
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>数据库连接测试 - 茶饮点单系统</title>
    <style>
        * { margin:0; padding:0; box-sizing:border-box; }
        body { font-family: "Microsoft YaHei", sans-serif; background:#f5f0ea; padding:40px 20px; }
        .card { max-width:700px; margin:0 auto; background:#fff; border-radius:12px; box-shadow:0 2px 20px rgba(0,0,0,.08); overflow:hidden; }
        .header { background:linear-gradient(135deg, #5b8c5a, #7cb342); color:#fff; padding:24px 30px; }
        .header h1 { font-size:22px; margin-bottom:4px; }
        .header p { font-size:13px; opacity:.8; }
        table { width:100%; border-collapse:collapse; }
        td { padding:14px 30px; border-bottom:1px solid #f0ebe3; font-size:14px; }
        td:first-child { width:180px; color:#666; font-weight:500; }
        .ok { color:#2e7d32; }
        .err { color:#c62828; font-size:13px; }
        .footer { padding:16px 30px; font-size:12px; color:#999; text-align:center; }
    </style>
</head>
<body>
<div class="card">
    <div class="header">
        <h1>🧋 茶饮点单系统 - 数据库连接测试</h1>
        <p><%= new java.text.SimpleDateFormat("yyyy-MM-dd HH:mm:ss").format(new java.util.Date()) %></p>
    </div>
    <table>
        <%= report.toString() %>
    </table>
    <div class="footer">DBUtil v1.0 · Jakarta Servlet 4.0 · MySQL 8.0</div>
</div>
</body>
</html>
