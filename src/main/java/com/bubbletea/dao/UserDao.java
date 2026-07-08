package com.bubbletea.dao;

import com.bubbletea.entity.User;

/**
 * 用户数据访问接口
 */
public interface UserDao {

    /**
     * 根据用户名查询用户
     */
    User findByUsername(String username);

    /**
     * 新增用户
     */
    int add(User user);
}
