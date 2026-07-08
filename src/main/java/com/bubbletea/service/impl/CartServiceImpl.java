package com.bubbletea.service.impl;

import com.bubbletea.dao.CartDao;
import com.bubbletea.dao.impl.CartDaoImpl;
import com.bubbletea.entity.Cart;
import com.bubbletea.service.CartService;

import java.math.BigDecimal;
import java.util.List;

public class CartServiceImpl implements CartService {

    private final CartDao cartDao = new CartDaoImpl();

    @Override
    public List<Cart> getCartItems(int userId) {
        return cartDao.findByUserId(userId);
    }

    @Override
    public boolean addToCart(Cart cart) {
        return cartDao.add(cart) > 0;
    }

    @Override
    public boolean updateNumber(int cartId, int number) {
        return cartDao.updateNumber(cartId, number) > 0;
    }

    @Override
    public boolean deleteItem(int cartId) {
        return cartDao.delete(cartId) > 0;
    }

    @Override
    public boolean clearCart(int userId) {
        return cartDao.clear(userId) > 0;
    }

    @Override
    public BigDecimal getTotal(int userId) {
        return getCartItems(userId).stream()
                .map(Cart::getSubtotal)
                .reduce(BigDecimal.ZERO, BigDecimal::add);
    }
}
