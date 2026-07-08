package com.bubbletea.service.impl;

import com.bubbletea.dao.*;
import com.bubbletea.dao.impl.*;
import com.bubbletea.entity.*;
import com.bubbletea.service.OrderService;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;

public class OrderServiceImpl implements OrderService {

    private final CartDao      cartDao      = new CartDaoImpl();
    private final OrderDao     orderDao     = new OrderDaoImpl();
    private final OrderItemDao itemDao      = new OrderItemDaoImpl();

    @Override
    public int checkout(int userId) {
        // 1. 读取购物车
        List<Cart> cartItems = cartDao.findByUserId(userId);
        if (cartItems.isEmpty()) return -1;

        // 2. 计算总价
        BigDecimal total = cartItems.stream()
                .map(Cart::getSubtotal)
                .reduce(BigDecimal.ZERO, BigDecimal::add);

        // 3. 生成订单
        Orders order = new Orders();
        order.setUserId(userId);
        order.setTotalPrice(total);
        order.setStatus("待制作");
        int orderId = orderDao.create(order);
        if (orderId <= 0) return -2;

        // 4. 生成订单详情
        for (Cart c : cartItems) {
            OrderItem item = new OrderItem();
            item.setOrderId(orderId);
            item.setDrinkId(c.getDrinkId());
            item.setNumber(c.getNumber());
            item.setPrice(c.getDrinkPrice());
            // 拼接个性化信息
            String remark = buildRemark(c);
            item.setRemark(remark);
            itemDao.insert(item);
        }

        // 5. 清空购物车
        cartDao.clear(userId);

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

    /** 拼接备注：甜度 / 温度 / 加料 */
    private String buildRemark(Cart c) {
        List<String> parts = new ArrayList<>();
        if (c.getSweetness() != null) parts.add(c.getSweetness());
        if (c.getTemperature() != null) parts.add(c.getTemperature());
        if (c.getRemark() != null && !c.getRemark().isEmpty()) parts.add("加料:" + c.getRemark());
        return String.join(" / ", parts);
    }
}
