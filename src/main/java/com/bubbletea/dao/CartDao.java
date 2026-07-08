package com.bubbletea.dao;

import com.bubbletea.entity.Cart;
import java.util.List;

public interface CartDao {
    List<Cart> findByUserId(int userId);
    int add(Cart cart);
    int updateNumber(int cartId, int number);
    int delete(int cartId);
    int clear(int userId);
}
