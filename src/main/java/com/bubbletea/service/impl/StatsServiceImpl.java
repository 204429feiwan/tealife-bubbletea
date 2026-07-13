package com.bubbletea.service.impl;

import com.bubbletea.service.StatsService;
import com.bubbletea.util.DBUtil;

import java.sql.*;
import java.util.*;

public class StatsServiceImpl implements StatsService {

    @Override
    public Map<String, Object> getOverview() {
        Map<String, Object> result = new LinkedHashMap<>();
        try (Connection conn = DBUtil.getConnection()) {
            // 今日销售额
            try (PreparedStatement ps = conn.prepareStatement(
                    "SELECT COALESCE(SUM(total_price),0) FROM tb_order WHERE DATE(create_time)=CURDATE() AND status != '已取消'");
                 ResultSet rs = ps.executeQuery()) {
                result.put("todaySales", rs.next() ? rs.getDouble(1) : 0);
            }
            // 本周销售额
            try (PreparedStatement ps = conn.prepareStatement(
                    "SELECT COALESCE(SUM(total_price),0) FROM tb_order WHERE YEARWEEK(create_time)=YEARWEEK(CURDATE()) AND status != '已取消'");
                 ResultSet rs = ps.executeQuery()) {
                result.put("weekSales", rs.next() ? rs.getDouble(1) : 0);
            }
            // 总订单数
            try (PreparedStatement ps = conn.prepareStatement("SELECT COUNT(*) FROM tb_order");
                 ResultSet rs = ps.executeQuery()) {
                result.put("orderCount", rs.next() ? rs.getInt(1) : 0);
            }
            // 总用户数
            try (PreparedStatement ps = conn.prepareStatement("SELECT COUNT(*) FROM tb_user");
                 ResultSet rs = ps.executeQuery()) {
                result.put("userCount", rs.next() ? rs.getInt(1) : 0);
            }
            // 总饮品数
            try (PreparedStatement ps = conn.prepareStatement("SELECT COUNT(*) FROM tb_drink WHERE status=1");
                 ResultSet rs = ps.executeQuery()) {
                result.put("drinkCount", rs.next() ? rs.getInt(1) : 0);
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return result;
    }

    @Override
    public List<Map<String, Object>> getSalesTrend(int days) {
        List<Map<String, Object>> list = new ArrayList<>();
        String sql = "SELECT DATE(create_time) as dt, COALESCE(SUM(total_price),0) as total " +
                     "FROM tb_order WHERE create_time >= DATE_SUB(CURDATE(), INTERVAL ? DAY) AND status != '已取消' " +
                     "GROUP BY dt ORDER BY dt";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, days - 1);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> m = new LinkedHashMap<>();
                    m.put("date", rs.getString("dt"));
                    m.put("total", rs.getDouble("total"));
                    list.add(m);
                }
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return list;
    }

    @Override
    public List<Map<String, Object>> getCategoryPie() {
        List<Map<String, Object>> list = new ArrayList<>();
        String sql = "SELECT c.name, COALESCE(SUM(oi.number),0) as cnt " +
                     "FROM tb_order_item oi JOIN tb_drink d ON oi.drink_id=d.id " +
                     "JOIN tb_category c ON d.category_id=c.id GROUP BY c.name ORDER BY cnt DESC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Map<String, Object> m = new LinkedHashMap<>();
                m.put("name", rs.getString("name"));
                m.put("value", rs.getInt("cnt"));
                list.add(m);
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return list;
    }

    @Override
    public List<Map<String, Object>> getBrandBar() {
        List<Map<String, Object>> list = new ArrayList<>();
        String sql = "SELECT b.name, COALESCE(SUM(oi.price * oi.number),0) as total " +
                     "FROM tb_order_item oi JOIN tb_drink d ON oi.drink_id=d.id " +
                     "JOIN tb_brand b ON d.brand_id=b.id GROUP BY b.name ORDER BY total DESC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Map<String, Object> m = new LinkedHashMap<>();
                m.put("name", rs.getString("name"));
                m.put("value", rs.getDouble("total"));
                list.add(m);
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return list;
    }

    @Override
    public List<Map<String, Object>> getTop10() {
        List<Map<String, Object>> list = new ArrayList<>();
        String sql = "SELECT d.name, COALESCE(SUM(oi.number),0) as cnt " +
                     "FROM tb_order_item oi JOIN tb_drink d ON oi.drink_id=d.id " +
                     "GROUP BY d.name ORDER BY cnt DESC LIMIT 10";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Map<String, Object> m = new LinkedHashMap<>();
                m.put("name", rs.getString("name"));
                m.put("value", rs.getInt("cnt"));
                list.add(m);
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return list;
    }

    @Override
    public List<Map<String, Object>> getTasteDist() {
        List<Map<String, Object>> list = new ArrayList<>();
        String sql = "SELECT taste, COUNT(*) as cnt FROM tb_user_preference " +
                     "WHERE taste IS NOT NULL GROUP BY taste ORDER BY cnt DESC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Map<String, Object> m = new LinkedHashMap<>();
                m.put("name", rs.getString("taste"));
                m.put("value", rs.getInt("cnt"));
                list.add(m);
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return list;
    }

    @Override
    public List<Map<String, Object>> getHourHeatmap() {
        List<Map<String, Object>> list = new ArrayList<>();
        String sql = "SELECT HOUR(create_time) as hr, DAYOFWEEK(create_time) as dw, COUNT(*) as cnt " +
                     "FROM tb_order WHERE status != '已取消' GROUP BY hr, dw";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Map<String, Object> m = new LinkedHashMap<>();
                m.put("hour", rs.getInt("hr"));
                m.put("day", rs.getInt("dw"));
                m.put("value", rs.getInt("cnt"));
                list.add(m);
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return list;
    }

    @Override
    public Map<String, Object> getUserTasteRadar(int userId) {
        Map<String, Object> result = new LinkedHashMap<>();
        // 基于用户历史订单分析口味画像
        String sql = "SELECT " +
                "COALESCE(SUM(CASE WHEN c.id=1 THEN oi.number ELSE 0 END),0) as fruit, " +
                "COALESCE(SUM(CASE WHEN c.id=2 THEN oi.number ELSE 0 END),0) as milk, " +
                "COALESCE(SUM(CASE WHEN c.id=3 THEN oi.number ELSE 0 END),0) as pure, " +
                "COALESCE(SUM(CASE WHEN c.id=4 THEN oi.number ELSE 0 END),0) as coffee, " +
                "COALESCE(SUM(CASE WHEN c.id=5 THEN oi.number ELSE 0 END),0) as juice, " +
                "COALESCE(AVG(d.price),0) as avg_price " +
                "FROM tb_order_item oi " +
                "JOIN tb_order o ON oi.order_id = o.id " +
                "JOIN tb_drink d ON oi.drink_id = d.id " +
                "JOIN tb_category c ON d.category_id = c.id " +
                "WHERE o.user_id = ? AND o.status != '已取消'";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    result.put("果茶", rs.getInt("fruit"));
                    result.put("奶茶", rs.getInt("milk"));
                    result.put("纯茶", rs.getInt("pure"));
                    result.put("咖啡", rs.getInt("coffee"));
                    result.put("鲜榨果汁", rs.getInt("juice"));
                    result.put("均价", Math.round(rs.getDouble("avg_price") * 100) / 100.0);
                }
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return result;
    }
}
