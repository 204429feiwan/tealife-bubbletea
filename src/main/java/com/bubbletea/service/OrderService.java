package com.bubbletea.service;

import com.bubbletea.entity.OrderItem;
import com.bubbletea.entity.Orders;
import java.util.List;
import java.util.Map;

public interface OrderService {
    /** 提交订单：购物车 → 订单 + 订单明细 → 清空购物车 */
    int checkout(int userId, int couponId, int usePoints);
    /** 用户订单列表 */
    List<Orders> getOrders(int userId);
    /** 订单详情（含明细） */
    Orders getOrderDetail(int orderId);
    /** 获取订单明细 */
    List<OrderItem> getOrderItems(int orderId);
    /** 结算预览：计算所有折扣后的明细 */
    Map<String, Object> calculateDiscount(int userId);
}
