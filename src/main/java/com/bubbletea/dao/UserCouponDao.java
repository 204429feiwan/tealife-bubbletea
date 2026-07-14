package com.bubbletea.dao;

import com.bubbletea.entity.UserCoupon;
import java.util.List;

public interface UserCouponDao {
    List<UserCoupon> findByUserId(int userId);
    List<UserCoupon> findUnusedByUserId(int userId);
    int insert(UserCoupon uc);
    boolean hasClaimed(int userId, int couponId);
    int markUsed(int id, int orderId);
    UserCoupon findById(int id);
}
