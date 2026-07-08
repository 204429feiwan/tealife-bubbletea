package com.bubbletea.entity;

import java.io.Serializable;

/**
 * 分类实体（对应 tb_category 表）
 */
public class Category implements Serializable {

    private Integer id;
    private String name;

    public Category() {}

    public Integer getId() { return id; }
    public void setId(Integer id) { this.id = id; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
}
