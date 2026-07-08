package com.bubbletea.entity;

import java.io.Serializable;
import java.math.BigDecimal;

/**
 * 订单详情实体（对应 tb_order_item 表）
 */
public class OrderItem implements Serializable {

    private Integer    id;
    private Integer    orderId;
    private Integer    drinkId;
    private Integer    number;
    private BigDecimal price;
    private String     remark;

    /* 关联字段 */
    private String drinkName;
    private String drinkImage;

    public OrderItem() {}

    public Integer getId() { return id; }
    public void setId(Integer id) { this.id = id; }

    public Integer getOrderId() { return orderId; }
    public void setOrderId(Integer orderId) { this.orderId = orderId; }

    public Integer getDrinkId() { return drinkId; }
    public void setDrinkId(Integer drinkId) { this.drinkId = drinkId; }

    public Integer getNumber() { return number; }
    public void setNumber(Integer number) { this.number = number; }

    public BigDecimal getPrice() { return price; }
    public void setPrice(BigDecimal price) { this.price = price; }

    public String getRemark() { return remark; }
    public void setRemark(String remark) { this.remark = remark; }

    public String getDrinkName() { return drinkName; }
    public void setDrinkName(String drinkName) { this.drinkName = drinkName; }

    public String getDrinkImage() { return drinkImage; }
    public void setDrinkImage(String drinkImage) { this.drinkImage = drinkImage; }

    /** 小计 */
    public BigDecimal getSubtotal() {
        if (price != null && number != null) {
            return price.multiply(BigDecimal.valueOf(number));
        }
        return BigDecimal.ZERO;
    }
}
