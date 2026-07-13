package com.bubbletea.entity;

import java.io.Serializable;
import java.util.Date;

/**
 * 评分评论实体（对应 tb_review 表）
 */
public class Review implements Serializable {

    private Integer id;
    private Integer userId;
    private Integer drinkId;
    private Integer orderId;
    private Integer rating;
    private String  content;
    private Date    createTime;

    /* 关联字段 */
    private String username;
    private String drinkName;

    public Review() {}

    public Integer getId() { return id; }
    public void setId(Integer id) { this.id = id; }

    public Integer getUserId() { return userId; }
    public void setUserId(Integer userId) { this.userId = userId; }

    public Integer getDrinkId() { return drinkId; }
    public void setDrinkId(Integer drinkId) { this.drinkId = drinkId; }

    public Integer getOrderId() { return orderId; }
    public void setOrderId(Integer orderId) { this.orderId = orderId; }

    public Integer getRating() { return rating; }
    public void setRating(Integer rating) { this.rating = rating; }

    public String getContent() { return content; }
    public void setContent(String content) { this.content = content; }

    public Date getCreateTime() { return createTime; }
    public void setCreateTime(Date createTime) { this.createTime = createTime; }

    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }

    public String getDrinkName() { return drinkName; }
    public void setDrinkName(String drinkName) { this.drinkName = drinkName; }
}
