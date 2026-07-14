package com.bubbletea.controller;

import com.bubbletea.entity.Coupon;
import com.bubbletea.entity.User;
import com.bubbletea.entity.UserCoupon;
import com.bubbletea.service.CouponService;
import com.bubbletea.service.impl.CouponServiceImpl;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

/**
 * 优惠券控制器
 *
 * GET  /coupon/list   → 优惠券中心（可领取 + 我的优惠券）
 * POST /coupon/claim  → 领取优惠券
 */
@WebServlet("/coupon/*")
public class CouponServlet extends HttpServlet {

    private final CouponService couponService = new CouponServiceImpl();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            resp.sendRedirect(req.getContextPath() + "/user/login");
            return;
        }

        String path = req.getPathInfo();
        if ("/list".equals(path) || path == null) {
            list(req, resp);
        } else {
            resp.sendRedirect(req.getContextPath() + "/coupon/list");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            resp.sendRedirect(req.getContextPath() + "/user/login");
            return;
        }

        String path = req.getPathInfo();
        if ("/claim".equals(path)) {
            claim(req, resp);
        } else {
            resp.sendRedirect(req.getContextPath() + "/coupon/list");
        }
    }

    /** 优惠券中心：可领取列表 + 我的优惠券 */
    private void list(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        User user = (User) req.getSession().getAttribute("user");

        List<Coupon> available = couponService.getAvailableCoupons();
        List<UserCoupon> myCoupons = couponService.getUserCoupons(user.getId());

        req.setAttribute("availableCoupons", available);
        req.setAttribute("myCoupons", myCoupons);

        String toast = (String) req.getSession().getAttribute("toast");
        if (toast != null) {
            req.setAttribute("toast", toast);
            req.getSession().removeAttribute("toast");
        }

        req.getRequestDispatcher("/WEB-INF/jsp/coupon-list.jsp").forward(req, resp);
    }

    /** 领取优惠券 */
    private void claim(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {
        User user = (User) req.getSession().getAttribute("user");
        int couponId = Integer.parseInt(req.getParameter("couponId"));

        String error = couponService.claimCoupon(user.getId(), couponId);
        if (error != null) {
            req.getSession().setAttribute("toast", error);
        } else {
            req.getSession().setAttribute("toast", "领取成功！快去下单使用吧~ 🎉");
        }
        resp.sendRedirect(req.getContextPath() + "/coupon/list");
    }
}
