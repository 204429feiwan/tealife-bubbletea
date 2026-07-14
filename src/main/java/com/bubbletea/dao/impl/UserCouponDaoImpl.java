package com.bubbletea.dao.impl;

import com.bubbletea.dao.UserCouponDao;
import com.bubbletea.entity.Coupon;
import com.bubbletea.entity.UserCoupon;
import com.bubbletea.util.DBUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class UserCouponDaoImpl implements UserCouponDao {

    @Override
    public List<UserCoupon> findByUserId(int userId) {
        List<UserCoupon> list = new ArrayList<>();
        String sql = "SELECT uc.*, c.name as c_name, c.type as c_type, c.value as c_value, " +
                     "c.min_amount as c_min, c.start_date as c_start, c.end_date as c_end, " +
                     "c.status as c_status " +
                     "FROM tb_user_coupon uc JOIN tb_coupon c ON uc.coupon_id=c.id " +
                     "WHERE uc.user_id=? ORDER BY uc.claim_time DESC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return list;
    }

    @Override
    public List<UserCoupon> findUnusedByUserId(int userId) {
        List<UserCoupon> list = new ArrayList<>();
        String sql = "SELECT uc.*, c.name as c_name, c.type as c_type, c.value as c_value, " +
                     "c.min_amount as c_min, c.start_date as c_start, c.end_date as c_end, " +
                     "c.status as c_status " +
                     "FROM tb_user_coupon uc JOIN tb_coupon c ON uc.coupon_id=c.id " +
                     "WHERE uc.user_id=? AND uc.status='UNUSED' AND NOW() BETWEEN c.start_date AND c.end_date " +
                     "ORDER BY uc.claim_time DESC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return list;
    }

    @Override
    public int insert(UserCoupon uc) {
        String sql = "INSERT INTO tb_user_coupon (user_id, coupon_id, status) VALUES (?, ?, 'UNUSED')";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, uc.getUserId());
            ps.setInt(2, uc.getCouponId());
            ps.executeUpdate();
            try (ResultSet rs = ps.getGeneratedKeys()) {
                if (rs.next()) return rs.getInt(1);
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return -1;
    }

    @Override
    public boolean hasClaimed(int userId, int couponId) {
        String sql = "SELECT COUNT(*) FROM tb_user_coupon WHERE user_id=? AND coupon_id=?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setInt(2, couponId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() && rs.getInt(1) > 0;
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return false;
    }

    @Override
    public int markUsed(int id, int orderId) {
        String sql = "UPDATE tb_user_coupon SET status='USED', used_time=NOW(), order_id=? WHERE id=?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, orderId);
            ps.setInt(2, id);
            return ps.executeUpdate();
        } catch (SQLException e) { e.printStackTrace(); }
        return 0;
    }

    @Override
    public UserCoupon findById(int id) {
        String sql = "SELECT uc.*, c.name as c_name, c.type as c_type, c.value as c_value, " +
                     "c.min_amount as c_min, c.start_date as c_start, c.end_date as c_end, " +
                     "c.status as c_status " +
                     "FROM tb_user_coupon uc JOIN tb_coupon c ON uc.coupon_id=c.id WHERE uc.id=?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return null;
    }

    private UserCoupon mapRow(ResultSet rs) throws SQLException {
        UserCoupon uc = new UserCoupon();
        uc.setId(rs.getInt("id"));
        uc.setUserId(rs.getInt("user_id"));
        uc.setCouponId(rs.getInt("coupon_id"));
        uc.setStatus(rs.getString("status"));
        uc.setClaimTime(rs.getTimestamp("claim_time"));
        uc.setUsedTime(rs.getTimestamp("used_time"));
        uc.setOrderId(rs.getObject("order_id") != null ? rs.getInt("order_id") : null);

        // 填充关联的 Coupon 对象
        Coupon c = new Coupon();
        c.setId(rs.getInt("coupon_id"));
        c.setName(rs.getString("c_name"));
        c.setType(rs.getString("c_type"));
        c.setValue(rs.getBigDecimal("c_value"));
        c.setMinAmount(rs.getBigDecimal("c_min"));
        c.setStartDate(rs.getTimestamp("c_start"));
        c.setEndDate(rs.getTimestamp("c_end"));
        c.setStatus(rs.getInt("c_status"));
        uc.setCoupon(c);

        return uc;
    }
}
