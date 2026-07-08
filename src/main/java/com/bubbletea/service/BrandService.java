package com.bubbletea.service;

import com.bubbletea.entity.Brand;
import java.util.List;

public interface BrandService {
    List<Brand> findAll();
    Brand findById(int id);
}
