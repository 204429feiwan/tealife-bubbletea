package com.bubbletea.dao;

import com.bubbletea.entity.Favorite;
import java.util.List;

/**
 * 收藏 DAO
 */
public interface FavoriteDao {

    /** 新增收藏 */
    int insert(Favorite fav);

    /** 取消收藏 */
    int delete(int userId, int drinkId);

    /** 查询用户收藏列表 */
    List<Favorite> findByUserId(int userId);

    /** 检查是否已收藏 */
    boolean isFavorited(int userId, int drinkId);

    /** 获取收藏数 */
    int countByDrinkId(int drinkId);
}
