package com.bubbletea.service;

import com.bubbletea.entity.Cart;
import java.math.BigDecimal;
import java.util.List;

public interface CartService {
    List<Cart> getCartItems(int userId);
    boolean addToCart(Cart cart);
    boolean updateNumber(int cartId, int number);
    boolean deleteItem(int cartId);
    boolean clearCart(int userId);
    BigDecimal getTotal(int userId);
}
