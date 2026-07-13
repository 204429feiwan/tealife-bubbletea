package com.bubbletea.dao;

import com.bubbletea.entity.Review;
import java.util.List;
import java.util.Map;

/**
 * 评分评论 DAO
 */
public interface ReviewDao {

    /** 新增评论 */
    int insert(Review review);

    /** 按饮品ID查询评论（按时间倒序） */
    List<Review> findByDrinkId(int drinkId);

    /** 按用户ID查询评论 */
    List<Review> findByUserId(int userId);

    /** 查询饮品平均评分 */
    Map<String, Object> getAvgRating(int drinkId);

    /** 检查订单是否已评价 */
    boolean existsByOrderId(int orderId);

    /** 按订单ID查询评论 */
    Review findByOrderId(int orderId);
}
