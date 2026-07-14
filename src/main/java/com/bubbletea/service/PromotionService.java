package com.bubbletea.service;

import com.bubbletea.entity.Promotion;
import java.math.BigDecimal;
import java.util.List;

public interface PromotionService {
    List<Promotion> getActivePromotions();
    Promotion getBestPromotion(BigDecimal orderAmount);
}
