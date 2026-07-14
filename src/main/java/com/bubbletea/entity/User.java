package com.bubbletea.entity;

import java.io.Serializable;
import java.util.Date;

/**
 * 用户实体类（对应 tb_user 表）
 */
public class User implements Serializable {

    private Integer id;
    private String username;
    private String password;
    private String phone;
    private String avatar;
    private Date createTime;
    private Integer role;
    private Integer points;
    private String  membership;

    public User() {}

    public User(String username, String password) {
        this.username = username;
        this.password = password;
    }

    public Integer getId() { return id; }
    public void setId(Integer id) { this.id = id; }

    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }

    public String getPassword() { return password; }
    public void setPassword(String password) { this.password = password; }

    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone; }

    public String getAvatar() { return avatar; }
    public void setAvatar(String avatar) { this.avatar = avatar; }

    public Date getCreateTime() { return createTime; }
    public void setCreateTime(Date createTime) { this.createTime = createTime; }

    public Integer getRole() { return role; }
    public void setRole(Integer role) { this.role = role; }

    public Integer getPoints() { return points; }
    public void setPoints(Integer points) { this.points = points; }

    public String getMembership() { return membership; }
    public void setMembership(String membership) { this.membership = membership; }

    public boolean isAdmin() { return role != null && role == 1; }

    /** 获取会员折扣率（银95折/金9折/钻85折/普通无折扣） */
    public java.math.BigDecimal getMemberDiscountRate() {
        if (membership == null) return java.math.BigDecimal.ONE;
        switch (membership) {
            case "钻石会员": return new java.math.BigDecimal("0.85");
            case "金卡会员": return new java.math.BigDecimal("0.90");
            case "银卡会员": return new java.math.BigDecimal("0.95");
            default: return java.math.BigDecimal.ONE;
        }
    }

    @Override
    public String toString() {
        return "User{id=" + id + ", username='" + username + "'}";
    }
}
