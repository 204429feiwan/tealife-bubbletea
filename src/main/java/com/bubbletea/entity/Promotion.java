package com.bubbletea.entity;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class Promotion implements Serializable {

    private Integer    id;
    private String     name;
    private String     description;
    private String     type;           // DATE_DISCOUNT / SPEND_DISCOUNT
    private String     discountType;   // FIXED / PERCENT
    private BigDecimal discountValue;
    private BigDecimal minAmount;
    private Date       startDate;
    private Date       endDate;
    private Integer    status;
    private Date       createTime;

    public Promotion() {}

    /** 获取折扣描述文本 */
    public String getDiscountDesc() {
        if ("SPEND_DISCOUNT".equals(type)) {
            return "满" + minAmount.intValue() + "减" + discountValue.intValue() + "元";
        } else {
            int pct = new BigDecimal("1").subtract(discountValue).multiply(new BigDecimal("100")).intValue();
            return "全场" + pct + "折";
        }
    }

    /** 计算给定金额下的折扣 */
    public BigDecimal calculateDiscount(BigDecimal orderAmount) {
        if ("SPEND_DISCOUNT".equals(type)) {
            if (orderAmount.compareTo(minAmount) >= 0) {
                return discountValue;
            }
            return BigDecimal.ZERO;
        } else {
            // DATE_DISCOUNT or any percentage
            return orderAmount.multiply(BigDecimal.ONE.subtract(discountValue));
        }
    }

    /** 检查是否在有效期内 */
    public boolean isActive() {
        Date now = new Date();
        return status == 1 && !now.before(startDate) && !now.after(endDate);
    }

    // ===== Getters & Setters =====

    public Integer getId() { return id; }
    public void setId(Integer id) { this.id = id; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public String getType() { return type; }
    public void setType(String type) { this.type = type; }

    public String getDiscountType() { return discountType; }
    public void setDiscountType(String discountType) { this.discountType = discountType; }

    public BigDecimal getDiscountValue() { return discountValue; }
    public void setDiscountValue(BigDecimal discountValue) { this.discountValue = discountValue; }

    public BigDecimal getMinAmount() { return minAmount; }
    public void setMinAmount(BigDecimal minAmount) { this.minAmount = minAmount; }

    public Date getStartDate() { return startDate; }
    public void setStartDate(Date startDate) { this.startDate = startDate; }

    public Date getEndDate() { return endDate; }
    public void setEndDate(Date endDate) { this.endDate = endDate; }

    public Integer getStatus() { return status; }
    public void setStatus(Integer status) { this.status = status; }

    public Date getCreateTime() { return createTime; }
    public void setCreateTime(Date createTime) { this.createTime = createTime; }
}
