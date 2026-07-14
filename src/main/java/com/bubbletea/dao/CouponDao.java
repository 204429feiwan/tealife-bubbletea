package com.bubbletea.dao;

import com.bubbletea.entity.Coupon;
import java.util.List;

public interface CouponDao {
    List<Coupon> findAvailable();
    Coupon findById(int id);
    int decrementRemaining(int id);
}
