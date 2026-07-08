package com.bubbletea.service.impl;

import com.bubbletea.dao.CategoryDao;
import com.bubbletea.dao.impl.CategoryDaoImpl;
import com.bubbletea.entity.Category;
import com.bubbletea.service.CategoryService;

import java.util.List;

public class CategoryServiceImpl implements CategoryService {

    private final CategoryDao categoryDao = new CategoryDaoImpl();

    @Override
    public List<Category> findAll() {
        return categoryDao.findAll();
    }

    @Override
    public Category findById(int id) {
        return categoryDao.findById(id);
    }
}
