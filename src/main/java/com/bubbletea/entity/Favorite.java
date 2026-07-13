package com.bubbletea.entity;

import java.io.Serializable;
import java.util.Date;

/**
 * 收藏实体（对应 tb_favorite 表）
 */
public class Favorite implements Serializable {

    private Integer id;
    private Integer userId;
    private Integer drinkId;
    private Date    createTime;

    /* 关联字段 */
    private String  drinkName;
    private String  drinkImage;
    private java.math.BigDecimal drinkPrice;
    private String  brandName;
    private Integer sales;

    public Favorite() {}

    public Integer getId() { return id; }
    public void setId(Integer id) { this.id = id; }

    public Integer getUserId() { return userId; }
    public void setUserId(Integer userId) { this.userId = userId; }

    public Integer getDrinkId() { return drinkId; }
    public void setDrinkId(Integer drinkId) { this.drinkId = drinkId; }

    public Date getCreateTime() { return createTime; }
    public void setCreateTime(Date createTime) { this.createTime = createTime; }

    public String getDrinkName() { return drinkName; }
    public void setDrinkName(String drinkName) { this.drinkName = drinkName; }

    public String getDrinkImage() { return drinkImage; }
    public void setDrinkImage(String drinkImage) { this.drinkImage = drinkImage; }

    public java.math.BigDecimal getDrinkPrice() { return drinkPrice; }
    public void setDrinkPrice(java.math.BigDecimal drinkPrice) { this.drinkPrice = drinkPrice; }

    public String getBrandName() { return brandName; }
    public void setBrandName(String brandName) { this.brandName = brandName; }

    public Integer getSales() { return sales; }
    public void setSales(Integer sales) { this.sales = sales; }
}
