package com.bubbletea.service;

import com.bubbletea.entity.Drink;
import java.util.List;

public interface DrinkService {
    List<Drink> findAll();
    List<Drink> findByBrand(int brandId);
    List<Drink> findByCategory(int categoryId);
    Drink findById(int id);
    List<Drink> searchByName(String keyword);
}
