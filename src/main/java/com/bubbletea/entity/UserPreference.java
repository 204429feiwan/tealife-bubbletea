package com.bubbletea.entity;

import java.io.Serializable;

/**
 * 用户偏好实体（对应 tb_user_preference 表）
 */
public class UserPreference implements Serializable {

    private Integer id;
    private Integer userId;
    private String  taste;
    private String  sweetness;
    private String  temperature;
    private Integer categoryId;

    /* 关联查询 */
    private String categoryName;

    public UserPreference() {}

    public Integer getId() { return id; }
    public void setId(Integer id) { this.id = id; }

    public Integer getUserId() { return userId; }
    public void setUserId(Integer userId) { this.userId = userId; }

    public String getTaste() { return taste; }
    public void setTaste(String taste) { this.taste = taste; }

    public String getSweetness() { return sweetness; }
    public void setSweetness(String sweetness) { this.sweetness = sweetness; }

    public String getTemperature() { return temperature; }
    public void setTemperature(String temperature) { this.temperature = temperature; }

    public Integer getCategoryId() { return categoryId; }
    public void setCategoryId(Integer categoryId) { this.categoryId = categoryId; }

    public String getCategoryName() { return categoryName; }
    public void setCategoryName(String categoryName) { this.categoryName = categoryName; }
}
