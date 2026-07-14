package com.bubbletea.dao.impl;

import com.bubbletea.dao.CouponDao;
import com.bubbletea.entity.Coupon;
import com.bubbletea.util.DBUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class CouponDaoImpl implements CouponDao {

    @Override
    public List<Coupon> findAvailable() {
        List<Coupon> list = new ArrayList<>();
        String sql = "SELECT * FROM tb_coupon WHERE status=1 AND NOW() BETWEEN start_date AND end_date AND remaining_qty>0 ORDER BY value DESC";
        try (Connection conn = DBUtil.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            while (rs.next()) {
                list.add(mapRow(rs));
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return list;
    }

    @Override
    public Coupon findById(int id) {
        String sql = "SELECT * FROM tb_coupon WHERE id=?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return null;
    }

    @Override
    public int decrementRemaining(int id) {
        String sql = "UPDATE tb_coupon SET remaining_qty = remaining_qty - 1 WHERE id=? AND remaining_qty > 0";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate();
        } catch (SQLException e) { e.printStackTrace(); }
        return 0;
    }

    private Coupon mapRow(ResultSet rs) throws SQLException {
        Coupon c = new Coupon();
        c.setId(rs.getInt("id"));
        c.setName(rs.getString("name"));
        c.setType(rs.getString("type"));
        c.setValue(rs.getBigDecimal("value"));
        c.setMinAmount(rs.getBigDecimal("min_amount"));
        c.setTotalQty(rs.getInt("total_qty"));
        c.setRemainingQty(rs.getInt("remaining_qty"));
        c.setStartDate(rs.getTimestamp("start_date"));
        c.setEndDate(rs.getTimestamp("end_date"));
        c.setStatus(rs.getInt("status"));
        c.setCreateTime(rs.getTimestamp("create_time"));
        return c;
    }
}
