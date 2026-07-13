package com.bubbletea.controller;

import com.bubbletea.entity.User;
import com.bubbletea.service.ReviewService;
import com.bubbletea.service.impl.ReviewServiceImpl;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

/**
 * 评分评论控制器
 *
 * POST /review/submit          → 提交评论
 * GET  /review/list?drinkId=X  → 饮品评论列表（JSON）
 * GET  /review/check?orderId=X → 检查是否已评论（JSON）
 */
@WebServlet("/review/*")
public class ReviewServlet extends HttpServlet {

    private final ReviewService reviewService = new ReviewServiceImpl();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String path = req.getPathInfo();
        if ("/check".equals(path)) {
            checkReviewed(req, resp);
        } else {
            resp.sendRedirect(req.getContextPath() + "/home");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String path = req.getPathInfo();
        if ("/submit".equals(path)) {
            submit(req, resp);
        } else {
            resp.sendRedirect(req.getContextPath() + "/home");
        }
    }

    /** 提交评论 */
    private void submit(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        User user = getUser(req);
        if (user == null) {
            resp.sendRedirect(req.getContextPath() + "/user/login");
            return;
        }
        int drinkId = Integer.parseInt(req.getParameter("drinkId"));
        int orderId = Integer.parseInt(req.getParameter("orderId"));
        int rating  = Integer.parseInt(req.getParameter("rating"));
        String content = req.getParameter("content");

        if (reviewService.hasReviewed(orderId)) {
            req.getSession().setAttribute("toast", "该订单已评价过啦~");
        } else {
            int id = reviewService.submitReview(user.getId(), drinkId, orderId, rating, content);
            req.getSession().setAttribute("toast", id > 0 ? "评价成功，感谢你的反馈！⭐" : "评价失败，请重试");
        }
        resp.sendRedirect(req.getContextPath() + "/order/detail?orderId=" + orderId);
    }

    /** 检查是否已评论（JSON） */
    private void checkReviewed(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        resp.setContentType("application/json;charset=UTF-8");
        int orderId = Integer.parseInt(req.getParameter("orderId"));
        boolean reviewed = reviewService.hasReviewed(orderId);
        resp.getWriter().write("{\"reviewed\":" + reviewed + "}");
    }

    private User getUser(HttpServletRequest req) {
        HttpSession session = req.getSession(false);
        return session != null ? (User) session.getAttribute("user") : null;
    }
}
