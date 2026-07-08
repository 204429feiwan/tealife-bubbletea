package com.bubbletea.controller;

import com.bubbletea.entity.User;
import com.bubbletea.service.UserService;
import com.bubbletea.service.impl.UserServiceImpl;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

/**
 * 用户控制器（注册 / 登录 / 退出）
 *
 * URL 映射：
 *   GET  /user/register  → 注册页面
 *   POST /user/register  → 处理注册
 *   GET  /user/login     → 登录页面
 *   POST /user/login     → 处理登录
 *   GET  /user/logout    → 退出登录
 */
@WebServlet("/user/*")
public class UserServlet extends HttpServlet {

    private final UserService userService = new UserServiceImpl();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String path = req.getPathInfo();
        if ("/register".equals(path)) {
            req.getRequestDispatcher("/WEB-INF/jsp/register.jsp").forward(req, resp);
        } else if ("/login".equals(path)) {
            req.getRequestDispatcher("/WEB-INF/jsp/login.jsp").forward(req, resp);
        } else if ("/logout".equals(path)) {
            logout(req, resp);
        } else {
            resp.sendRedirect(req.getContextPath() + "/");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String path = req.getPathInfo();
        if ("/register".equals(path)) {
            register(req, resp);
        } else if ("/login".equals(path)) {
            login(req, resp);
        } else {
            resp.sendRedirect(req.getContextPath() + "/");
        }
    }

    /** 注册处理 */
    private void register(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String username = req.getParameter("username");
        String password = req.getParameter("password");
        String phone    = req.getParameter("phone");

        // 参数校验
        if (isEmpty(username) || isEmpty(password)) {
            req.setAttribute("error", "用户名和密码不能为空");
            req.getRequestDispatcher("/WEB-INF/jsp/register.jsp").forward(req, resp);
            return;
        }

        User user = new User();
        user.setUsername(username);
        user.setPassword(password);
        user.setPhone(phone);

        int result = userService.register(user);
        if (result > 0) {
            // 注册成功，跳转登录页
            req.setAttribute("msg", "注册成功，请登录");
            req.getRequestDispatcher("/WEB-INF/jsp/login.jsp").forward(req, resp);
        } else if (result == -2) {
            req.setAttribute("error", "用户名已存在");
            req.getRequestDispatcher("/WEB-INF/jsp/register.jsp").forward(req, resp);
        } else {
            req.setAttribute("error", "注册失败，请重试");
            req.getRequestDispatcher("/WEB-INF/jsp/register.jsp").forward(req, resp);
        }
    }

    /** 登录处理 */
    private void login(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String username = req.getParameter("username");
        String password = req.getParameter("password");

        if (isEmpty(username) || isEmpty(password)) {
            req.setAttribute("error", "用户名和密码不能为空");
            req.getRequestDispatcher("/WEB-INF/jsp/login.jsp").forward(req, resp);
            return;
        }

        User user = userService.login(username, password);
        if (user != null) {
            HttpSession session = req.getSession();
            session.setAttribute("user", user);
            // 管理员登录跳转后台
            String redirect = req.getParameter("redirect");
            if ("admin".equals(redirect) && user.isAdmin()) {
                resp.sendRedirect(req.getContextPath() + "/admin/home");
            } else {
                resp.sendRedirect(req.getContextPath() + "/home");
            }
        } else {
            req.setAttribute("error", "用户名或密码错误");
            req.getRequestDispatcher("/WEB-INF/jsp/login.jsp").forward(req, resp);
        }
    }

    /** 退出登录 */
    private void logout(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {
        HttpSession session = req.getSession(false);
        if (session != null) {
            session.invalidate();
        }
        resp.sendRedirect(req.getContextPath() + "/home");
    }

    private boolean isEmpty(String s) {
        return s == null || s.trim().isEmpty();
    }
}
