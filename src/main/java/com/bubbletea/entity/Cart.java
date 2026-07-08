package com.bubbletea.entity;

import java.io.Serializable;
import java.math.BigDecimal;

/**
 * 购物车实体（对应 tb_cart 表）
 */
public class Cart implements Serializable {

    private Integer id;
    private Integer userId;
    private Integer drinkId;
    private Integer number;
    private String  sweetness;
    private String  temperature;
    private String  remark;

    /* 关联 tb_drink 字段 */
    private String     drinkName;
    private BigDecimal drinkPrice;
    private String     drinkImage;

    public Cart() {}

    public Integer getId() { return id; }
    public void setId(Integer id) { this.id = id; }

    public Integer getUserId() { return userId; }
    public void setUserId(Integer userId) { this.userId = userId; }

    public Integer getDrinkId() { return drinkId; }
    public void setDrinkId(Integer drinkId) { this.drinkId = drinkId; }

    public Integer getNumber() { return number; }
    public void setNumber(Integer number) { this.number = number; }

    public String getSweetness() { return sweetness; }
    public void setSweetness(String sweetness) { this.sweetness = sweetness; }

    public String getTemperature() { return temperature; }
    public void setTemperature(String temperature) { this.temperature = temperature; }

    public String getRemark() { return remark; }
    public void setRemark(String remark) { this.remark = remark; }

    public String getDrinkName() { return drinkName; }
    public void setDrinkName(String drinkName) { this.drinkName = drinkName; }

    public BigDecimal getDrinkPrice() { return drinkPrice; }
    public void setDrinkPrice(BigDecimal drinkPrice) { this.drinkPrice = drinkPrice; }

    public String getDrinkImage() { return drinkImage; }
    public void setDrinkImage(String drinkImage) { this.drinkImage = drinkImage; }

    /** 小计 */
    public BigDecimal getSubtotal() {
        if (drinkPrice != null && number != null) {
            return drinkPrice.multiply(BigDecimal.valueOf(number));
        }
        return BigDecimal.ZERO;
    }
}
