package com.bubbletea.dao.impl;

import com.bubbletea.dao.OrderItemDao;
import com.bubbletea.entity.OrderItem;
import com.bubbletea.util.DBUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class OrderItemDaoImpl implements OrderItemDao {

    @Override
    public int insert(OrderItem item) {
        String sql = "INSERT INTO tb_order_item (order_id, drink_id, number, price, remark) VALUES (?, ?, ?, ?, ?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, item.getOrderId());
            ps.setInt(2, item.getDrinkId());
            ps.setInt(3, item.getNumber());
            ps.setBigDecimal(4, item.getPrice());
            ps.setString(5, item.getRemark());
            ps.executeUpdate();
            try (ResultSet rs = ps.getGeneratedKeys()) {
                if (rs.next()) return rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return -1;
    }

    @Override
    public List<OrderItem> findByOrderId(int orderId) {
        List<OrderItem> list = new ArrayList<>();
        String sql = "SELECT i.id, i.order_id, i.drink_id, i.number, i.price, i.remark, " +
                     "d.name AS drink_name " +
                     "FROM tb_order_item i " +
                     "JOIN tb_drink d ON i.drink_id = d.id " +
                     "WHERE i.order_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, orderId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    OrderItem oi = new OrderItem();
                    oi.setId(rs.getInt("id"));
                    oi.setOrderId(rs.getInt("order_id"));
                    oi.setDrinkId(rs.getInt("drink_id"));
                    oi.setNumber(rs.getInt("number"));
                    oi.setPrice(rs.getBigDecimal("price"));
                    oi.setRemark(rs.getString("remark"));
                    oi.setDrinkName(rs.getString("drink_name"));
                    list.add(oi);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }
}
