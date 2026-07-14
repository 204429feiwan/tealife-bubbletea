package com.bubbletea.entity;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class Coupon implements Serializable {

    private Integer    id;
    private String     name;
    private String     type;          // FIXED / PERCENT
    private BigDecimal value;         // 面值(元)或折扣率(0.85)
    private BigDecimal minAmount;     // 最低消费门槛
    private Integer    totalQty;
    private Integer    remainingQty;
    private Date       startDate;
    private Date       endDate;
    private Integer    status;        // 1=启用 0=停用
    private Date       createTime;

    public Coupon() {}

    /** 获取折扣描述文本 */
    public String getDiscountDesc() {
        if ("FIXED".equals(type)) {
            return "满" + minAmount.intValue() + "减" + value.intValue() + "元";
        } else {
            int pct = new BigDecimal("1").subtract(value).multiply(new BigDecimal("100")).intValue();
            return (pct) + "折";
        }
    }

    /** 检查是否在有效期内（null-safe） */
    public boolean isExpired() {
        if (status != null && status == 0) return true;
        Date now = new Date();
        if (startDate != null && now.before(startDate)) return true;
        if (endDate != null && now.after(endDate)) return true;
        return false;
    }

    // ===== Getters & Setters =====

    public Integer getId() { return id; }
    public void setId(Integer id) { this.id = id; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public String getType() { return type; }
    public void setType(String type) { this.type = type; }

    public BigDecimal getValue() { return value; }
    public void setValue(BigDecimal value) { this.value = value; }

    public BigDecimal getMinAmount() { return minAmount; }
    public void setMinAmount(BigDecimal minAmount) { this.minAmount = minAmount; }

    public Integer getTotalQty() { return totalQty; }
    public void setTotalQty(Integer totalQty) { this.totalQty = totalQty; }

    public Integer getRemainingQty() { return remainingQty; }
    public void setRemainingQty(Integer remainingQty) { this.remainingQty = remainingQty; }

    public Date getStartDate() { return startDate; }
    public void setStartDate(Date startDate) { this.startDate = startDate; }

    public Date getEndDate() { return endDate; }
    public void setEndDate(Date endDate) { this.endDate = endDate; }

    public Integer getStatus() { return status; }
    public void setStatus(Integer status) { this.status = status; }

    public Date getCreateTime() { return createTime; }
    public void setCreateTime(Date createTime) { this.createTime = createTime; }
}
