package com.bubbletea.dao;

import com.bubbletea.entity.Brand;
import java.util.List;

public interface BrandDao {
    List<Brand> findAll();
    Brand findById(int id);
    int insert(Brand brand);
    int update(Brand brand);
    int delete(int id);
}
