package com.bubbletea.entity;

import java.io.Serializable;

/**
 * 品牌实体（对应 tb_brand 表）
 */
public class Brand implements Serializable {

    private Integer id;
    private String name;
    private String logo;
    private String description;

    public Brand() {}

    public Integer getId() { return id; }
    public void setId(Integer id) { this.id = id; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public String getLogo() { return logo; }
    public void setLogo(String logo) { this.logo = logo; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }
}
