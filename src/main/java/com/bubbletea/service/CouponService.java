package com.bubbletea.service;

import com.bubbletea.entity.Coupon;
import com.bubbletea.entity.UserCoupon;
import java.util.List;

public interface CouponService {
    List<Coupon> getAvailableCoupons();
    List<UserCoupon> getUserCoupons(int userId);
    List<UserCoupon> getUnusedCoupons(int userId);
    String claimCoupon(int userId, int couponId);
}
