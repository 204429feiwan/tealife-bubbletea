package com.bubbletea.service.impl;

import com.bubbletea.dao.PromotionDao;
import com.bubbletea.dao.impl.PromotionDaoImpl;
import com.bubbletea.entity.Promotion;
import com.bubbletea.service.PromotionService;

import java.math.BigDecimal;
import java.util.List;

public class PromotionServiceImpl implements PromotionService {

    private final PromotionDao promotionDao = new PromotionDaoImpl();

    @Override
    public List<Promotion> getActivePromotions() {
        return promotionDao.findActive();
    }

    @Override
    public Promotion getBestPromotion(BigDecimal orderAmount) {
        List<Promotion> promotions = promotionDao.findActive();
        Promotion best = null;
        BigDecimal bestDiscount = BigDecimal.ZERO;

        for (Promotion p : promotions) {
            BigDecimal discount = p.calculateDiscount(orderAmount);
            if (discount.compareTo(bestDiscount) > 0) {
                bestDiscount = discount;
                best = p;
            }
        }
        return best;
    }
}
