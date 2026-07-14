package com.bubbletea.dao;

import com.bubbletea.entity.Promotion;
import java.util.List;

public interface PromotionDao {
    List<Promotion> findActive();
    Promotion findById(int id);
}
