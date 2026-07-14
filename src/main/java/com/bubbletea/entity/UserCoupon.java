package com.bubbletea.entity;

import java.io.Serializable;
import java.util.Date;

public class UserCoupon implements Serializable {

    private Integer id;
    private Integer userId;
    private Integer couponId;
    private String  status;       // UNUSED / USED / EXPIRED
    private Date    claimTime;
    private Date    usedTime;
    private Integer orderId;

    /* 关联 tb_coupon 字段（JOIN查询时填充） */
    private Coupon coupon;

    public UserCoupon() {}

    public String getStatusBadge() {
        if ("UNUSED".equals(status)) return "✅ 可用";
        if ("USED".equals(status))   return "☑️ 已使用";
        return "⏰ 已过期";
    }

    // ===== Getters & Setters =====

    public Integer getId() { return id; }
    public void setId(Integer id) { this.id = id; }

    public Integer getUserId() { return userId; }
    public void setUserId(Integer userId) { this.userId = userId; }

    public Integer getCouponId() { return couponId; }
    public void setCouponId(Integer couponId) { this.couponId = couponId; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public Date getClaimTime() { return claimTime; }
    public void setClaimTime(Date claimTime) { this.claimTime = claimTime; }

    public Date getUsedTime() { return usedTime; }
    public void setUsedTime(Date usedTime) { this.usedTime = usedTime; }

    public Integer getOrderId() { return orderId; }
    public void setOrderId(Integer orderId) { this.orderId = orderId; }

    public Coupon getCoupon() { return coupon; }
    public void setCoupon(Coupon coupon) { this.coupon = coupon; }
}
