package com.bubbletea.service.impl;

import com.bubbletea.dao.UserDao;
import com.bubbletea.dao.impl.UserDaoImpl;
import com.bubbletea.entity.User;
import com.bubbletea.service.UserService;

import java.security.MessageDigest;

/**
 * 用户业务逻辑层实现
 */
public class UserServiceImpl implements UserService {

    private final UserDao userDao = new UserDaoImpl();

    @Override
    public int register(User user) {
        // 检查用户名是否已存在
        User exist = userDao.findByUsername(user.getUsername());
        if (exist != null) {
            return -2;  // 用户名已存在
        }
        // 密码 MD5 加密
        user.setPassword(md5(user.getPassword()));
        return userDao.add(user);
    }

    @Override
    public User login(String username, String password) {
        User user = userDao.findByUsername(username);
        if (user == null) {
            return null;  // 用户不存在
        }
        // 校验密码（MD5 比对）
        if (md5(password).equals(user.getPassword())) {
            return user;
        }
        return null;  // 密码错误
    }

    @Override
    public User findById(int id) {
        return userDao.findById(id);
    }

    /** MD5 加密 */
    private String md5(String input) {
        try {
            MessageDigest md = MessageDigest.getInstance("MD5");
            byte[] bytes = md.digest(input.getBytes("UTF-8"));
            StringBuilder sb = new StringBuilder();
            for (byte b : bytes) {
                sb.append(String.format("%02x", b));
            }
            return sb.toString();
        } catch (Exception e) {
            throw new RuntimeException("MD5 encryption error", e);
        }
    }
}
