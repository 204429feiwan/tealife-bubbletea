package com.bubbletea.dao.impl;

import com.bubbletea.dao.ReviewDao;
import com.bubbletea.entity.Review;
import com.bubbletea.util.DBUtil;

import java.sql.*;
import java.util.*;

public class ReviewDaoImpl implements ReviewDao {

    @Override
    public int insert(Review review) {
        String sql = "INSERT INTO tb_review (user_id, drink_id, order_id, rating, content) VALUES (?,?,?,?,?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, review.getUserId());
            ps.setInt(2, review.getDrinkId());
            ps.setInt(3, review.getOrderId());
            ps.setInt(4, review.getRating());
            ps.setString(5, review.getContent());
            ps.executeUpdate();
            try (ResultSet rs = ps.getGeneratedKeys()) {
                if (rs.next()) return rs.getInt(1);
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return -1;
    }

    @Override
    public List<Review> findByDrinkId(int drinkId) {
        String sql = "SELECT r.*, u.username FROM tb_review r " +
                     "JOIN tb_user u ON r.user_id = u.id " +
                     "WHERE r.drink_id = ? ORDER BY r.create_time DESC";
        List<Review> list = new ArrayList<>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, drinkId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return list;
    }

    @Override
    public List<Review> findByUserId(int userId) {
        String sql = "SELECT r.*, u.username FROM tb_review r " +
                     "JOIN tb_user u ON r.user_id = u.id " +
                     "WHERE r.user_id = ? ORDER BY r.create_time DESC";
        List<Review> list = new ArrayList<>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return list;
    }

    @Override
    public Map<String, Object> getAvgRating(int drinkId) {
        String sql = "SELECT COUNT(*) as cnt, COALESCE(AVG(rating), 0) as avg_rating FROM tb_review WHERE drink_id = ?";
        Map<String, Object> result = new LinkedHashMap<>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, drinkId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    result.put("count", rs.getInt("cnt"));
                    result.put("avg", Math.round(rs.getDouble("avg_rating") * 10) / 10.0);
                }
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return result;
    }

    @Override
    public boolean existsByOrderId(int orderId) {
        String sql = "SELECT COUNT(*) FROM tb_review WHERE order_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, orderId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt(1) > 0;
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return false;
    }

    @Override
    public Review findByOrderId(int orderId) {
        String sql = "SELECT r.*, u.username FROM tb_review r " +
                     "JOIN tb_user u ON r.user_id = u.id WHERE r.order_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, orderId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return null;
    }

    private Review mapRow(ResultSet rs) throws SQLException {
        Review r = new Review();
        r.setId(rs.getInt("id"));
        r.setUserId(rs.getInt("user_id"));
        r.setDrinkId(rs.getInt("drink_id"));
        r.setOrderId(rs.getInt("order_id"));
        r.setRating(rs.getInt("rating"));
        r.setContent(rs.getString("content"));
        r.setCreateTime(rs.getTimestamp("create_time"));
        try { r.setUsername(rs.getString("username")); } catch (SQLException ignored) {}
        return r;
    }
}
