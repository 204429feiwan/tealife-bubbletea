package com.bubbletea.entity;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

/**
 * 订单实体（对应 tb_order 表）
 */
public class Orders implements Serializable {

    private Integer id;
    private Integer userId;
    private BigDecimal totalPrice;
    private String  status;
    private Date    createTime;

    /* 订单明细 */
    private List<OrderItem> items = new ArrayList<>();

    public Orders() {}

    public Integer getId() { return id; }
    public void setId(Integer id) { this.id = id; }

    public Integer getUserId() { return userId; }
    public void setUserId(Integer userId) { this.userId = userId; }

    public BigDecimal getTotalPrice() { return totalPrice; }
    public void setTotalPrice(BigDecimal totalPrice) { this.totalPrice = totalPrice; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public Date getCreateTime() { return createTime; }
    public void setCreateTime(Date createTime) { this.createTime = createTime; }

    public List<OrderItem> getItems() { return items; }
    public void setItems(List<OrderItem> items) { this.items = items; }

    /** 状态码映射 */
    public int getStatusCode() {
        if ("制作中".equals(status)) return 1;
        if ("已完成".equals(status)) return 2;
        return 0; // 待制作
    }

    public static String statusName(int code) {
        switch (code) {
            case 1: return "制作中";
            case 2: return "已完成";
            default: return "待制作";
        }
    }
}
