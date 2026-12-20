package com.bubbletea.controller;

import com.bubbletea.entity.Cart;
import com.bubbletea.entity.User;
import com.bubbletea.service.CartService;
import com.bubbletea.service.DrinkService;
import com.bubbletea.service.impl.CartServiceImpl;
import com.bubbletea.service.impl.DrinkServiceImpl;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

/**
 * 购物车控制器
 *
 * /cart/add    → 加入购物车
 * /cart/list   → 购物车列表
 * /cart/update → 更新数量
 * /cart/delete → 删除单品
 */
@WebServlet("/cart/*")
public class CartServlet extends HttpServlet {

    private final CartService cartService = new CartServiceImpl();
    private final DrinkService drinkService = new DrinkServiceImpl();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String path = req.getPathInfo();
        if ("/list".equals(path)) {
            list(req, resp);
        } else if ("/delete".equals(path)) {
            delete(req, resp);
        } else {
            resp.sendRedirect(req.getContextPath() + "/cart/list");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String path = req.getPathInfo();
        if ("/add".equals(path)) {
            add(req, resp);
        } else if ("/update".equals(path)) {
            update(req, resp);
        } else {
            resp.sendRedirect(req.getContextPath() + "/cart/list");
        }
    }

    /** 购物车列表 */
    private void list(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        User user = getUser(req);
        if (user == null) {
            resp.sendRedirect(req.getContextPath() + "/user/login");
            return;
        }
        List<Cart> items = cartService.getCartItems(user.getId());
        req.setAttribute("cartItems", items);
        req.setAttribute("total", cartService.getTotal(user.getId()));
        req.getRequestDispatcher("/WEB-INF/jsp/cart.jsp").forward(req, resp);
    }

    /** 加入购物车 */
    private void add(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {
        User user = getUser(req);
        if (user == null) {
            resp.sendRedirect(req.getContextPath() + "/user/login");
            return;
        }
        Integer drinkId = positiveId(req.getParameter("drinkId"));
        Integer number = positiveId(req.getParameter("number"));
        if (drinkId == null || number == null || number > 99 || drinkService.findById(drinkId) == null) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "饮品或数量参数无效");
            return;
        }
        String sweetness   = req.getParameter("sweetness");
        String temperature = req.getParameter("temperature");
        String remark      = req.getParameter("remark");

        Cart cart = new Cart();
        cart.setUserId(user.getId());
        cart.setDrinkId(drinkId);
        cart.setNumber(number);
        cart.setSweetness(sweetness);
        cart.setTemperature(temperature);
        cart.setRemark(remark);

        cartService.addToCart(cart);
        resp.sendRedirect(req.getContextPath() + "/cart/list");
    }

    /** 更新数量 */
    private void update(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {
        User user = getUser(req);
        Integer cartId = positiveId(req.getParameter("cartId"));
        Integer number = positiveId(req.getParameter("number"));
        if (user == null) { resp.sendRedirect(req.getContextPath() + "/user/login"); return; }
        if (cartId == null || number == null || number > 99 || !ownsCartItem(user.getId(), cartId)) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "购物车参数无效");
            return;
        }
        cartService.updateNumber(cartId, number);
        resp.sendRedirect(req.getContextPath() + "/cart/list");
    }

    /** 删除单品 */
    private void delete(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {
        User user = getUser(req);
        Integer cartId = positiveId(req.getParameter("cartId"));
        if (user == null) { resp.sendRedirect(req.getContextPath() + "/user/login"); return; }
        if (cartId == null || !ownsCartItem(user.getId(), cartId)) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "购物车参数无效");
            return;
        }
        cartService.deleteItem(cartId);
        resp.sendRedirect(req.getContextPath() + "/cart/list");
    }

    private User getUser(HttpServletRequest req) {
        HttpSession session = req.getSession(false);
        if (session != null) {
            return (User) session.getAttribute("user");
        }
        return null;
    }

    private Integer positiveId(String value) {
        try {
            int parsed = Integer.parseInt(value);
            return parsed > 0 ? parsed : null;
        } catch (NumberFormatException | NullPointerException ignored) {
            return null;
        }
    }

    private boolean ownsCartItem(int userId, int cartId) {
        return cartService.getCartItems(userId).stream().anyMatch(item -> item.getId() == cartId);
    }
}
