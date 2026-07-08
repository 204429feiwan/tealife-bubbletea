package com.bubbletea.util;

import javax.naming.Context;
import javax.naming.InitialContext;
import javax.sql.DataSource;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

/**
 * 数据库连接工具类
 *
 * 优先使用 JNDI 数据源（Tomcat 连接池），
 * 当 JNDI 不可用时回退到 JDBC 直连方式。
 */
public class DBUtil {

    /** JNDI 数据源名称 */
    private static final String JNDI_NAME = "java:/comp/env/jdbc/CourseDesignDB";

    /** 直连备选参数 */
    private static final String JDBC_URL      = "jdbc:mysql://localhost:3306/course_design_001?useUnicode=true&characterEncoding=UTF-8&serverTimezone=Asia/Shanghai";
    private static final String JDBC_USERNAME = "root";
    private static final String JDBC_PASSWORD = "204429";

    private static DataSource dataSource;
    private static volatile boolean jndiAvailable = true;

    static {
        try {
            // 1. 尝试 JNDI 数据源
            Context ctx = new InitialContext();
            dataSource = (DataSource) ctx.lookup(JNDI_NAME);
            System.out.println("[DBUtil] ✅ JNDI 数据源已就绪：" + JNDI_NAME);
        } catch (Exception e) {
            jndiAvailable = false;
            System.err.println("[DBUtil] ⚠️ JNDI 不可用，回退 JDBC 直连：" + e.getMessage());
        }
        // 2. 确保 JDBC 驱动已加载（JNDI/直连都需要）
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new RuntimeException("[DBUtil] ❌ MySQL 驱动未找到", e);
        }
    }

    /**
     * 获取数据库连接
     */
    public static Connection getConnection() throws SQLException {
        if (jndiAvailable && dataSource != null) {
            return dataSource.getConnection();
        }
        return java.sql.DriverManager.getConnection(JDBC_URL, JDBC_USERNAME, JDBC_PASSWORD);
    }

    /**
     * 关闭资源（Connection, Statement, ResultSet）
     */
    public static void close(AutoCloseable... resources) {
        for (AutoCloseable res : resources) {
            if (res != null) {
                try {
                    res.close();
                } catch (Exception e) {
                    System.err.println("[DBUtil] 关闭资源失败：" + e.getMessage());
                }
            }
        }
    }

    /**
     * 关闭 ResultSet, Statement, Connection（兼容旧代码）
     */
    public static void closeAll(Connection conn, Statement stmt, ResultSet rs) {
        close(rs, stmt, conn);
    }
}
