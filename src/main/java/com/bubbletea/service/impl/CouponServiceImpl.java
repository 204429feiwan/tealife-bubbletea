package com.bubbletea.service.impl;

import com.bubbletea.dao.CouponDao;
import com.bubbletea.dao.UserCouponDao;
import com.bubbletea.dao.impl.CouponDaoImpl;
import com.bubbletea.dao.impl.UserCouponDaoImpl;
import com.bubbletea.entity.Coupon;
import com.bubbletea.entity.UserCoupon;
import com.bubbletea.service.CouponService;

import java.util.List;

public class CouponServiceImpl implements CouponService {

    private final CouponDao     couponDao     = new CouponDaoImpl();
    private final UserCouponDao userCouponDao = new UserCouponDaoImpl();

    @Override
    public List<Coupon> getAvailableCoupons() {
        return couponDao.findAvailable();
    }

    @Override
    public List<UserCoupon> getUserCoupons(int userId) {
        return userCouponDao.findByUserId(userId);
    }

    @Override
    public List<UserCoupon> getUnusedCoupons(int userId) {
        return userCouponDao.findUnusedByUserId(userId);
    }

    @Override
    public String claimCoupon(int userId, int couponId) {
        Coupon coupon = couponDao.findById(couponId);
        if (coupon == null) return "优惠券不存在";
        if (coupon.isExpired()) return "优惠券已过期或未生效";
        if (coupon.getRemainingQty() <= 0) return "优惠券已领完";

        if (userCouponDao.hasClaimed(userId, couponId)) return "你已经领取过该优惠券";

        int rows = couponDao.decrementRemaining(couponId);
        if (rows == 0) return "优惠券已领完";

        UserCoupon uc = new UserCoupon();
        uc.setUserId(userId);
        uc.setCouponId(couponId);
        int id = userCouponDao.insert(uc);
        return id > 0 ? null : "领取失败，请重试";
    }
}
