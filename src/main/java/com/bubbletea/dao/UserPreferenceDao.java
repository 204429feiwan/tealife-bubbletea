package com.bubbletea.dao;

import com.bubbletea.entity.UserPreference;
import java.util.List;

public interface UserPreferenceDao {
    List<UserPreference> findByUserId(int userId);
    int save(UserPreference preference);
    int deleteByUserId(int userId);
}
