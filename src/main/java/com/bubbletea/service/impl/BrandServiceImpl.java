package com.bubbletea.service.impl;

import com.bubbletea.dao.BrandDao;
import com.bubbletea.dao.impl.BrandDaoImpl;
import com.bubbletea.entity.Brand;
import com.bubbletea.service.BrandService;

import java.util.List;

public class BrandServiceImpl implements BrandService {

    private final BrandDao brandDao = new BrandDaoImpl();

    @Override
    public List<Brand> findAll() {
        return brandDao.findAll();
    }

    @Override
    public Brand findById(int id) {
        return brandDao.findById(id);
    }
}
