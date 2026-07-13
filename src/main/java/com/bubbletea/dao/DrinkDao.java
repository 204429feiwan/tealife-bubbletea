package com.bubbletea.dao;

import com.bubbletea.entity.Drink;
import java.util.List;

public interface DrinkDao {
    List<Drink> findAll();
    List<Drink> findByBrand(int brandId);
    List<Drink> findByCategory(int categoryId);
    Drink findById(int id);
    List<Drink> findByIds(List<Integer> ids);
    List<Drink> searchByName(String keyword);
    int insert(Drink drink);
    int update(Drink drink);
    int delete(int id);
}
