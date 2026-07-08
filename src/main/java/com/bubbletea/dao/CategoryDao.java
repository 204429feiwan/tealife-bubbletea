package com.bubbletea.dao;

import com.bubbletea.entity.Category;
import java.util.List;

public interface CategoryDao {
    List<Category> findAll();
    Category findById(int id);
}
