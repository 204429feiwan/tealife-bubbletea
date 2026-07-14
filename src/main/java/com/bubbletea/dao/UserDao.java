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

    /**
     * 根据ID查询用户
     */
    User findById(int id);

    /**
     * 查询所有用户
     */
    java.util.List<User> findAll();

    /**
     * 更新用户（角色、会员等级、积分）
     */
    int update(User user);
}
