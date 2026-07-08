package com.bubbletea.service;

import com.bubbletea.entity.Drink;
import com.bubbletea.entity.UserPreference;

import java.util.List;
import java.util.Map;

public interface PreferenceService {

    /** 查询用户所有偏好 */
    List<UserPreference> getPreferences(int userId);

    /** 保存用户偏好（先删旧偏好，再存新偏好） */
    void savePreferences(int userId, List<UserPreference> preferences);

    /** 根据用户偏好推荐饮品 TOP N */
    List<Drink> recommend(int userId, int topN);

    /** 获取带评分和理由的推荐结果 */
    List<Map<String, Object>> recommendWithScore(int userId, int topN);
}
