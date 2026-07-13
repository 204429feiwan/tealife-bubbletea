package com.bubbletea.service.impl;

import com.bubbletea.dao.*;
import com.bubbletea.dao.impl.*;
import com.bubbletea.entity.*;
import com.bubbletea.service.OrderService;
import com.bubbletea.util.DBUtil;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.util.ArrayList;
import java.util.List;

public class OrderServiceImpl implements OrderService {

    private final CartDao      cartDao      = new CartDaoImpl();
    private final OrderDao     orderDao     = new OrderDaoImpl();
    private final OrderItemDao itemDao      = new OrderItemDaoImpl();

    @Override
    public int checkout(int userId) {
        List<Cart> cartItems = cartDao.findByUserId(userId);
        if (cartItems.isEmpty()) return -1;

        BigDecimal total = cartItems.stream()
                .map(Cart::getSubtotal)
                .reduce(BigDecimal.ZERO, BigDecimal::add);

        Orders order = new Orders();
        order.setUserId(userId);
        order.setTotalPrice(total);
        order.setStatus("待制作");
        int orderId = orderDao.create(order);
        if (orderId <= 0) return -2;

        for (Cart c : cartItems) {
            OrderItem item = new OrderItem();
            item.setOrderId(orderId);
            item.setDrinkId(c.getDrinkId());
            item.setNumber(c.getNumber());
            item.setPrice(c.getDrinkPrice());
            item.setRemark(buildRemark(c));
            itemDao.insert(item);
        }

        cartDao.clear(userId);

        // ===== 积分发放 =====
        int earnedPoints = total.intValue(); // 1元 = 1积分
        addPoints(userId, earnedPoints, "消费赠送积分（订单#" + orderId + "）");

        // 自动升级会员等级
        updateMembership(userId);

        return orderId;
    }

    @Override
    public List<Orders> getOrders(int userId) {
        return orderDao.findByUserId(userId);
    }

    @Override
    public Orders getOrderDetail(int orderId) {
        Orders order = orderDao.findById(orderId);
        if (order != null) {
            order.setItems(itemDao.findByOrderId(orderId));
        }
        return order;
    }

    @Override
    public List<OrderItem> getOrderItems(int orderId) {
        return itemDao.findByOrderId(orderId);
    }

    /** 拼接备注 */
    private String buildRemark(Cart c) {
        List<String> parts = new ArrayList<>();
        if (c.getSweetness() != null) parts.add(c.getSweetness());
        if (c.getTemperature() != null) parts.add(c.getTemperature());
        if (c.getRemark() != null && !c.getRemark().isEmpty()) parts.add("加料:" + c.getRemark());
        return String.join(" / ", parts);
    }

    /** 发放积分 */
    private void addPoints(int userId, int points, String desc) {
        String updateUser = "UPDATE tb_user SET points = points + ? WHERE id = ?";
        String insertLog  = "INSERT INTO tb_points_log (user_id, points, type, description) VALUES (?,?,?,?)";
        try (Connection conn = DBUtil.getConnection()) {
            try (PreparedStatement ps = conn.prepareStatement(updateUser)) {
                ps.setInt(1, points);
                ps.setInt(2, userId);
                ps.executeUpdate();
            }
            try (PreparedStatement ps = conn.prepareStatement(insertLog)) {
                ps.setInt(1, userId);
                ps.setInt(2, points);
                ps.setString(3, "earn");
                ps.setString(4, desc);
                ps.executeUpdate();
            }
        } catch (Exception e) { e.printStackTrace(); }
    }

    /** 根据积分自动升级会员等级 */
    private void updateMembership(int userId) {
        String sql = "UPDATE tb_user SET membership = " +
                "CASE WHEN points >= 2000 THEN '钻石会员' " +
                "     WHEN points >= 500  THEN '金卡会员' " +
                "     WHEN points >= 100  THEN '银卡会员' " +
                "     ELSE '普通会员' END " +
                "WHERE id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.executeUpdate();
        } catch (Exception e) { e.printStackTrace(); }
    }
}
