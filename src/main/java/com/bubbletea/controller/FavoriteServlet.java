package com.bubbletea.controller;

import com.bubbletea.entity.Favorite;
import com.bubbletea.entity.User;
import com.bubbletea.service.FavoriteService;
import com.bubbletea.service.impl.FavoriteServiceImpl;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

/**
 * 收藏控制器
 *
 * POST /favorite/toggle?drinkId=X  → 切换收藏状态（返回JSON）
 * GET  /favorite/list              → 收藏列表
 */
@WebServlet("/favorite/*")
public class FavoriteServlet extends HttpServlet {

    private final FavoriteService favoriteService = new FavoriteServiceImpl();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String path = req.getPathInfo();
        if ("/list".equals(path)) {
            list(req, resp);
        } else {
            resp.sendRedirect(req.getContextPath() + "/home");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String path = req.getPathInfo();
        if ("/toggle".equals(path)) {
            toggle(req, resp);
        } else {
            resp.sendRedirect(req.getContextPath() + "/home");
        }
    }

    /** 切换收藏状态 */
    private void toggle(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        User user = getUser(req);
        resp.setContentType("application/json;charset=UTF-8");
        if (user == null) {
            resp.getWriter().write("{\"ok\":false,\"msg\":\"请先登录\"}");
            return;
        }
        int drinkId = Integer.parseInt(req.getParameter("drinkId"));
        boolean favorited = favoriteService.toggleFavorite(user.getId(), drinkId);
        resp.getWriter().write("{\"ok\":true,\"favorited\":" + favorited +
                ",\"msg\":\"" + (favorited ? "已收藏 ❤️" : "已取消收藏") + "\"}");
    }

    /** 收藏列表 */
    private void list(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        User user = getUser(req);
        if (user == null) {
            resp.sendRedirect(req.getContextPath() + "/user/login");
            return;
        }
        List<Favorite> favorites = favoriteService.getFavorites(user.getId());
        req.setAttribute("favorites", favorites);
        req.getRequestDispatcher("/WEB-INF/jsp/favorite.jsp").forward(req, resp);
    }

    private User getUser(HttpServletRequest req) {
        HttpSession session = req.getSession(false);
        return session != null ? (User) session.getAttribute("user") : null;
    }
}
