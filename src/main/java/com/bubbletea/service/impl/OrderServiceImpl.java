package com.bubbletea.service.impl;

import com.bubbletea.dao.*;
import com.bubbletea.dao.impl.*;
import com.bubbletea.entity.*;
import com.bubbletea.service.*;
import com.bubbletea.util.DBUtil;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.*;

public class OrderServiceImpl implements OrderService {

    private final CartDao          cartDao          = new CartDaoImpl();
    private final OrderDao         orderDao         = new OrderDaoImpl();
    private final OrderItemDao     itemDao          = new OrderItemDaoImpl();
    private final UserDao          userDao          = new UserDaoImpl();
    private final PromotionService promotionService = new PromotionServiceImpl();
    private final CouponService    couponService    = new CouponServiceImpl();
    private final UserCouponDao    userCouponDao    = new UserCouponDaoImpl();

    @Override
    public int checkout(int userId, int couponId, int usePoints) {
        // 1. 获取购物车
        List<Cart> cartItems = cartDao.findByUserId(userId);
        if (cartItems.isEmpty()) return -1;

        // 2. 计算原始总价
        BigDecimal originalTotal = cartItems.stream()
                .map(Cart::getSubtotal)
                .reduce(BigDecimal.ZERO, BigDecimal::add);

        // 3. 获取用户信息
        User user = userDao.findById(userId);
        if (user == null) return -3;

        // 4. 会员折扣
        BigDecimal memberRate = user.getMemberDiscountRate();
        BigDecimal memberDiscount = originalTotal.multiply(BigDecimal.ONE.subtract(memberRate)).setScale(2, RoundingMode.HALF_UP);

        // 5. 促销折扣（自动选最优）
        Promotion bestPromo = promotionService.getBestPromotion(originalTotal);
        BigDecimal promoDiscount = BigDecimal.ZERO;
        if (bestPromo != null) {
            promoDiscount = bestPromo.calculateDiscount(originalTotal).setScale(2, RoundingMode.HALF_UP);
        }

        // 6. 优惠券折扣
        BigDecimal couponDiscount = BigDecimal.ZERO;
        if (couponId > 0) {
            UserCoupon uc = userCouponDao.findById(couponId);
            if (uc != null && uc.getUserId() == userId && "UNUSED".equals(uc.getStatus())) {
                Coupon c = uc.getCoupon();
                if (c != null && !c.isExpired() && originalTotal.compareTo(c.getMinAmount()) >= 0) {
                    if ("FIXED".equals(c.getType())) {
                        couponDiscount = c.getValue();
                    } else {
                        couponDiscount = originalTotal.multiply(BigDecimal.ONE.subtract(c.getValue())).setScale(2, RoundingMode.HALF_UP);
                    }
                }
            }
        }

        // 7. 积分抵现（100积分 = 1元）
        BigDecimal pointsDiscount = BigDecimal.ZERO;
        if (usePoints > 0 && user.getPoints() != null && usePoints <= user.getPoints()) {
            pointsDiscount = new BigDecimal(usePoints).divide(new BigDecimal("100"), 2, RoundingMode.DOWN);
            // 积分抵扣不能超过订单总价
            if (pointsDiscount.compareTo(originalTotal) > 0) {
                pointsDiscount = originalTotal;
                usePoints = originalTotal.multiply(new BigDecimal("100")).intValue();
            }
        }

        // 8. 最终应付
        BigDecimal finalTotal = originalTotal
                .subtract(memberDiscount)
                .subtract(promoDiscount)
                .subtract(couponDiscount)
                .subtract(pointsDiscount)
                .max(BigDecimal.ZERO)
                .setScale(2, RoundingMode.HALF_UP);

        // 9-11. 在同一事务中创建订单、明细并清空购物车，避免半完成订单。
        int orderId = createOrderAndClearCart(userId, finalTotal, cartItems);
        if (orderId <= 0) return -2;

        // 12. 扣减积分
        if (usePoints > 0) {
            deductPoints(userId, usePoints, "积分抵现（订单#" + orderId + "）");
        }

        // 13. 标记优惠券已使用
        if (couponId > 0) {
            userCouponDao.markUsed(couponId, orderId);
        }

        // 14. 赠送积分（按实付金额）
        int earnedPoints = finalTotal.intValue();
        if (earnedPoints > 0) {
            addPoints(userId, earnedPoints, "消费赠送积分（订单#" + orderId + "）");
        }

        // 15. 更新会员等级
        updateMembership(userId);

        return orderId;
    }

    @Override
    public Map<String, Object> calculateDiscount(int userId) {
        Map<String, Object> result = new LinkedHashMap<>();
        User user = userDao.findById(userId);
        List<Cart> cartItems = cartDao.findByUserId(userId);
        BigDecimal originalTotal = cartItems.stream()
                .map(Cart::getSubtotal)
                .reduce(BigDecimal.ZERO, BigDecimal::add);

        result.put("originalTotal", originalTotal);

        // 会员折扣
        if (user != null) {
            BigDecimal memberRate = user.getMemberDiscountRate();
            result.put("memberRate", memberRate);
            result.put("memberDiscount",
                    originalTotal.multiply(BigDecimal.ONE.subtract(memberRate)).setScale(2, RoundingMode.HALF_UP));
            result.put("membership", user.getMembership());
            result.put("userPoints", user.getPoints());
        }

        // 活跃促销
        List<Promotion> promotions = promotionService.getActivePromotions();
        result.put("activePromotions", promotions);

        // 最优促销
        Promotion bestPromo = promotionService.getBestPromotion(originalTotal);
        result.put("bestPromotion", bestPromo);
        if (bestPromo != null) {
            result.put("promoDiscount", bestPromo.calculateDiscount(originalTotal).setScale(2, RoundingMode.HALF_UP));
        }

        // 可用优惠券
        List<UserCoupon> coupons = couponService.getUnusedCoupons(userId);
        result.put("availableCoupons", coupons);

        return result;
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

    private int createOrderAndClearCart(int userId, BigDecimal total, List<Cart> items) {
        String orderSql = "INSERT INTO tb_order (user_id, total_price, status) VALUES (?, ?, ?)";
        String itemSql = "INSERT INTO tb_order_item (order_id, drink_id, number, price, remark) VALUES (?, ?, ?, ?, ?)";
        String clearSql = "DELETE FROM tb_cart WHERE user_id = ?";
        try (Connection conn = DBUtil.getConnection()) {
            boolean autoCommit = conn.getAutoCommit();
            conn.setAutoCommit(false);
            try {
                int orderId;
                try (PreparedStatement ps = conn.prepareStatement(orderSql, Statement.RETURN_GENERATED_KEYS)) {
                    ps.setInt(1, userId);
                    ps.setBigDecimal(2, total);
                    ps.setString(3, "待制作");
                    ps.executeUpdate();
                    try (java.sql.ResultSet keys = ps.getGeneratedKeys()) {
                        if (!keys.next()) throw new SQLException("未生成订单编号");
                        orderId = keys.getInt(1);
                    }
                }
                try (PreparedStatement ps = conn.prepareStatement(itemSql)) {
                    for (Cart cart : items) {
                        ps.setInt(1, orderId);
                        ps.setInt(2, cart.getDrinkId());
                        ps.setInt(3, cart.getNumber());
                        ps.setBigDecimal(4, cart.getDrinkPrice());
                        ps.setString(5, buildRemark(cart));
                        ps.addBatch();
                    }
                    ps.executeBatch();
                }
                try (PreparedStatement ps = conn.prepareStatement(clearSql)) {
                    ps.setInt(1, userId);
                    ps.executeUpdate();
                }
                conn.commit();
                return orderId;
            } catch (SQLException e) {
                conn.rollback();
                e.printStackTrace();
                return -1;
            } finally {
                conn.setAutoCommit(autoCommit);
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return -1;
        }
    }
    private String buildRemark(Cart c) {
        List<String> parts = new ArrayList<>();
        if (c.getSweetness() != null) parts.add(c.getSweetness());
        if (c.getTemperature() != null) parts.add(c.getTemperature());
        if (c.getRemark() != null && !c.getRemark().isEmpty()) parts.add("加料:" + c.getRemark());
        return String.join(" / ", parts);
    }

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

    private void deductPoints(int userId, int points, String desc) {
        String updateUser = "UPDATE tb_user SET points = points - ? WHERE id = ?";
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
                ps.setString(3, "redeem");
                ps.setString(4, desc);
                ps.executeUpdate();
            }
        } catch (Exception e) { e.printStackTrace(); }
    }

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
