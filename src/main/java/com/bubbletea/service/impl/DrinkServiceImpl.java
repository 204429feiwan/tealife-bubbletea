package com.bubbletea.service.impl;

import com.bubbletea.dao.DrinkDao;
import com.bubbletea.dao.impl.DrinkDaoImpl;
import com.bubbletea.entity.Drink;
import com.bubbletea.service.DrinkService;

import java.util.List;

public class DrinkServiceImpl implements DrinkService {

    private final DrinkDao drinkDao = new DrinkDaoImpl();

    @Override
    public List<Drink> findAll() { return drinkDao.findAll(); }

    @Override
    public List<Drink> findByBrand(int brandId) { return drinkDao.findByBrand(brandId); }

    @Override
    public List<Drink> findByCategory(int categoryId) { return drinkDao.findByCategory(categoryId); }

    @Override
    public Drink findById(int id) { return drinkDao.findById(id); }

    @Override
    public List<Drink> searchByName(String keyword) { return drinkDao.searchByName(keyword); }
}
