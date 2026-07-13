package com.bubbletea.service;

import com.bubbletea.entity.Favorite;
import java.util.List;

public interface FavoriteService {

    /** 切换收藏状态（收藏→取消，未收藏→收藏），返回当前状态 */
    boolean toggleFavorite(int userId, int drinkId);

    /** 获取用户收藏列表 */
    List<Favorite> getFavorites(int userId);

    /** 检查是否已收藏 */
    boolean isFavorited(int userId, int drinkId);
}
