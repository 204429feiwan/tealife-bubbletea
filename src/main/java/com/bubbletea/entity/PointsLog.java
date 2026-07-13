package com.bubbletea.entity;

import java.io.Serializable;
import java.util.Date;

/**
 * 积分记录实体（对应 tb_points_log 表）
 */
public class PointsLog implements Serializable {

    private Integer id;
    private Integer userId;
    private Integer points;
    private String  type;
    private String  description;
    private Date    createTime;

    public PointsLog() {}

    public Integer getId() { return id; }
    public void setId(Integer id) { this.id = id; }

    public Integer getUserId() { return userId; }
    public void setUserId(Integer userId) { this.userId = userId; }

    public Integer getPoints() { return points; }
    public void setPoints(Integer points) { this.points = points; }

    public String getType() { return type; }
    public void setType(String type) { this.type = type; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public Date getCreateTime() { return createTime; }
    public void setCreateTime(Date createTime) { this.createTime = createTime; }
}
