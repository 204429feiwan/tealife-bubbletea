package com.bubbletea.service;

import com.bubbletea.entity.User;

/**
 * 用户业务逻辑接口
 */
public interface UserService {

    /**
     * 注册用户
     * @return 成功返回用户ID，失败返回 -1（用户名已存在返回 -2）
     */
    int register(User user);

    /**
     * 登录验证
     * @return 成功返回 User 对象，失败返回 null
     */
    User login(String username, String password);

    /**
     * 根据ID查询用户（用于刷新session）
     */
    User findById(int id);
}
