package com.bubbletea.service.impl;

import com.bubbletea.dao.ReviewDao;
import com.bubbletea.dao.impl.ReviewDaoImpl;
import com.bubbletea.entity.Review;
import com.bubbletea.service.ReviewService;

import java.util.List;
import java.util.Map;

public class ReviewServiceImpl implements ReviewService {

    private final ReviewDao reviewDao = new ReviewDaoImpl();

    @Override
    public int submitReview(int userId, int drinkId, int orderId, int rating, String content) {
        Review review = new Review();
        review.setUserId(userId);
        review.setDrinkId(drinkId);
        review.setOrderId(orderId);
        review.setRating(rating);
        review.setContent(content);
        return reviewDao.insert(review);
    }

    @Override
    public List<Review> getDrinkReviews(int drinkId) {
        return reviewDao.findByDrinkId(drinkId);
    }

    @Override
    public Map<String, Object> getDrinkRating(int drinkId) {
        return reviewDao.getAvgRating(drinkId);
    }

    @Override
    public boolean hasReviewed(int orderId) {
        return reviewDao.existsByOrderId(orderId);
    }
}
