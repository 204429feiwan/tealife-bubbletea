package com.bubbletea.service;

import com.bubbletea.entity.OrderItem;
import com.bubbletea.entity.Orders;
import java.util.List;

public interface OrderService {
    /** 提交订单：购物车 → 订单 + 订单明细 → 清空购物车 */
    int checkout(int userId);
    /** 用户订单列表 */
    List<Orders> getOrders(int userId);
    /** 订单详情（含明细） */
    Orders getOrderDetail(int orderId);
    /** 获取订单明细 */
    List<OrderItem> getOrderItems(int orderId);
}
