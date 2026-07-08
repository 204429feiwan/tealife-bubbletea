package com.bubbletea.dao;

import com.bubbletea.entity.Orders;
import java.util.List;

public interface OrderDao {
    int create(Orders order);
    List<Orders> findByUserId(int userId);
    Orders findById(int orderId);
    List<Orders> findAll();
    int updateStatus(int orderId, String status);
}
