package com.bubbletea.dao;

import com.bubbletea.entity.OrderItem;
import java.util.List;

public interface OrderItemDao {
    int insert(OrderItem item);
    List<OrderItem> findByOrderId(int orderId);
}
