package com.bubbletea.controller;

import com.bubbletea.entity.*;
import com.bubbletea.service.CartService;
import com.bubbletea.service.OrderService;
import com.bubbletea.service.UserService;
import com.bubbletea.service.impl.CartServiceImpl;
import com.bubbletea.service.impl.OrderServiceImpl;
import com.bubbletea.service.impl.UserServiceImpl;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.math.BigDecimal;
import java.util.List;
import java.util.Map;

/**
 * 订单控制器
 *
 * /order/confirm → 确认订单
 * /order/create  → 提交订单
 * /order/list    → 我的订单
 * /order/detail  → 订单详情
 */
@WebServlet("/order/*")
public class OrderServlet extends HttpServlet {

    private final CartService  cartService  = new CartServiceImpl();
    private final OrderService orderService = new OrderServiceImpl();
    private final UserService  userService  = new UserServiceImpl();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String path = req.getPathInfo();
        if ("/confirm".equals(path)) {
            confirm(req, resp);
        } else if ("/list".equals(path)) {
            list(req, resp);
        } else if ("/detail".equals(path)) {
            detail(req, resp);
        } else {
            resp.sendRedirect(req.getContextPath() + "/home");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {
        String path = req.getPathInfo();
        if ("/create".equals(path)) {
            create(req, resp);
        } else {
            resp.sendRedirect(req.getContextPath() + "/home");
        }
    }

    /** 确认订单页面 */
    private void confirm(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        User user = getUser(req);
        if (user == null) { resp.sendRedirect(req.getContextPath() + "/user/login"); return; }

        List<Cart> items = cartService.getCartItems(user.getId());
        if (items.isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/cart/list");
            return;
        }
        BigDecimal total = cartService.getTotal(user.getId());
        req.setAttribute("cartItems", items);
        req.setAttribute("total", total);

        // 加载折扣信息
        Map<String, Object> discount = orderService.calculateDiscount(user.getId());
        req.setAttribute("discountInfo", discount);

        req.getRequestDispatcher("/WEB-INF/jsp/order-confirm.jsp").forward(req, resp);
    }

    /** 提交订单 */
    private void create(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        User user = getUser(req);
        if (user == null) { resp.sendRedirect(req.getContextPath() + "/user/login"); return; }

        int couponId = 0;
        int usePoints = 0;
        try {
            String cid = req.getParameter("couponId");
            if (cid != null && !cid.isEmpty()) couponId = Integer.parseInt(cid);
            String pts = req.getParameter("usePoints");
            if (pts != null && !pts.isEmpty()) usePoints = Integer.parseInt(pts);
        } catch (NumberFormatException ignored) {}

        int orderId = orderService.checkout(user.getId(), couponId, usePoints);
        if (orderId > 0) {
            // 刷新 session 中的用户信息（积分变化）
            User refreshed = userService.findById(user.getId());
            if (refreshed != null) {
                req.getSession().setAttribute("user", refreshed);
            }
            resp.sendRedirect(req.getContextPath() + "/order/detail?orderId=" + orderId);
        } else {
            resp.sendRedirect(req.getContextPath() + "/cart/list");
        }
    }

    /** 我的订单 */
    private void list(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        User user = getUser(req);
        if (user == null) { resp.sendRedirect(req.getContextPath() + "/user/login"); return; }

        List<Orders> orders = orderService.getOrders(user.getId());
        req.setAttribute("orders", orders);
        req.getRequestDispatcher("/WEB-INF/jsp/order-list.jsp").forward(req, resp);
    }

    /** 订单详情 */
    private void detail(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        User user = getUser(req);
        if (user == null) { resp.sendRedirect(req.getContextPath() + "/user/login"); return; }
        Integer orderId = positiveId(req.getParameter("orderId"));
        if (orderId == null) { resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "订单参数无效"); return; }
        Orders order = orderService.getOrderDetail(orderId);
        if (order == null || order.getUserId() != user.getId()) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND, "订单不存在");
            return;
        }
        req.setAttribute("order", order);
        req.getRequestDispatcher("/WEB-INF/jsp/order-detail.jsp").forward(req, resp);
    }

    private User getUser(HttpServletRequest req) {
        HttpSession session = req.getSession(false);
        return session != null ? (User) session.getAttribute("user") : null;
    }

    private Integer positiveId(String value) {
        try {
            int parsed = Integer.parseInt(value);
            return parsed > 0 ? parsed : null;
        } catch (NumberFormatException | NullPointerException ignored) {
            return null;
        }
    }
}
