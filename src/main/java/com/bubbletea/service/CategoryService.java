package com.bubbletea.service;

import com.bubbletea.entity.Category;
import java.util.List;

public interface CategoryService {
    List<Category> findAll();
    Category findById(int id);
}
