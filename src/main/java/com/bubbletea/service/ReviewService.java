package com.bubbletea.service;

import com.bubbletea.entity.Review;
import java.util.List;
import java.util.Map;

public interface ReviewService {

    /** 提交评论 */
    int submitReview(int userId, int drinkId, int orderId, int rating, String content);

    /** 获取饮品的评论列表 */
    List<Review> getDrinkReviews(int drinkId);

    /** 获取饮品的平均评分 */
    Map<String, Object> getDrinkRating(int drinkId);

    /** 检查订单是否已评论 */
    boolean hasReviewed(int orderId);
}
