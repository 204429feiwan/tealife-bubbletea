package com.bubbletea.controller;

import com.bubbletea.entity.*;
import com.bubbletea.service.*;
import com.bubbletea.service.impl.*;
import com.bubbletea.dao.*;
import com.bubbletea.dao.impl.*;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.math.BigDecimal;
import java.util.List;

@WebServlet("/admin/*")
public class AdminServlet extends HttpServlet {

    private final AdminService adminService = new AdminService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (!checkAdmin(req, resp)) return;
        String path = req.getPathInfo();
        if (path == null) path = "/home";

        switch (path) {
            case "/home":   home(req, resp);   break;
            case "/dashboard": dashboard(req, resp); break;
            case "/drink":  drinkList(req, resp); break;
            case "/drinkEdit": drinkEdit(req, resp); break;
            case "/brand":  brandList(req, resp); break;
            case "/brandEdit": brandEdit(req, resp); break;
            case "/order":  orderList(req, resp); break;
            case "/orderDetail": orderDetail(req, resp); break;
            case "/user":   userList(req, resp); break;
            case "/userEdit": userEdit(req, resp); break;
            default: resp.sendRedirect(req.getContextPath() + "/admin/home");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (!checkAdmin(req, resp)) return;
        req.setCharacterEncoding("UTF-8");
        String path = req.getPathInfo();

        switch (path) {
            case "/drinkSave":  drinkSave(req, resp);  break;
            case "/drinkDelete": drinkDelete(req, resp); break;
            case "/brandSave":  brandSave(req, resp);  break;
            case "/brandDelete": brandDelete(req, resp); break;
            case "/orderStatus": orderStatus(req, resp); break;
            case "/userSave":   userSave(req, resp);   break;
            default: resp.sendRedirect(req.getContextPath() + "/admin/home");
        }
    }

    /* ===== 权限检查 ===== */
    private boolean checkAdmin(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            resp.sendRedirect(req.getContextPath() + "/admin/login.jsp");
            return false;
        }
        User user = (User) session.getAttribute("user");
        if (!user.isAdmin()) {
            resp.sendRedirect(req.getContextPath() + "/admin/login.jsp");
            return false;
        }
        return true;
    }

    /* ===== 首页 ===== */
    private void home(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        int[] stats = adminService.getDashboardStats();
        req.setAttribute("userCount",  stats[0]);
        req.setAttribute("drinkCount", stats[1]);
        req.setAttribute("orderCount", stats[2]);
        req.getRequestDispatcher("/WEB-INF/jsp/admin-home.jsp").forward(req, resp);
    }

    /* ===== 数据大屏 ===== */
    private void dashboard(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.getRequestDispatcher("/WEB-INF/jsp/admin-dashboard.jsp").forward(req, resp);
    }

    /* ===== 饮品管理 ===== */
    private void drinkList(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        List<Drink> drinks = adminService.getAllDrinks();
        req.setAttribute("drinks", drinks);
        req.getRequestDispatcher("/WEB-INF/jsp/admin-drink.jsp").forward(req, resp);
    }
    private void drinkEdit(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String idStr = req.getParameter("id");
        if (idStr != null && !idStr.isEmpty()) req.setAttribute("drink", adminService.getDrink(Integer.parseInt(idStr)));
        req.setAttribute("brands", new BrandDaoImpl().findAll());
        req.setAttribute("categories", new CategoryDaoImpl().findAll());
        req.getRequestDispatcher("/WEB-INF/jsp/admin-drink.jsp").forward(req, resp);
    }
    private void drinkSave(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        Drink d = new Drink();
        String idStr = req.getParameter("id");
        if (idStr != null && !idStr.isEmpty()) d.setId(Integer.parseInt(idStr));
        d.setBrandId(Integer.parseInt(req.getParameter("brand_id")));
        d.setCategoryId(Integer.parseInt(req.getParameter("category_id")));
        d.setName(req.getParameter("name"));
        d.setPrice(new BigDecimal(req.getParameter("price")));
        d.setImage(req.getParameter("image"));
        d.setDescription(req.getParameter("description"));
        d.setSales(Integer.parseInt(req.getParameter("sales")));
        d.setStatus(Integer.parseInt(req.getParameter("status")));
        adminService.saveDrink(d);
        resp.sendRedirect(req.getContextPath() + "/admin/drink");
    }
    private void drinkDelete(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        adminService.deleteDrink(Integer.parseInt(req.getParameter("id")));
        resp.sendRedirect(req.getContextPath() + "/admin/drink");
    }

    /* ===== 品牌管理 ===== */
    private void brandList(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setAttribute("brands", adminService.getAllBrands());
        req.getRequestDispatcher("/WEB-INF/jsp/admin-brand.jsp").forward(req, resp);
    }
    private void brandEdit(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String idStr = req.getParameter("id");
        if (idStr != null && !idStr.isEmpty()) req.setAttribute("brand", adminService.getBrand(Integer.parseInt(idStr)));
        req.setAttribute("brands", adminService.getAllBrands());
        req.getRequestDispatcher("/WEB-INF/jsp/admin-brand.jsp").forward(req, resp);
    }
    private void brandSave(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        Brand b = new Brand();
        String idStr = req.getParameter("id");
        if (idStr != null && !idStr.isEmpty()) b.setId(Integer.parseInt(idStr));
        b.setName(req.getParameter("name"));
        b.setLogo(req.getParameter("logo"));
        b.setDescription(req.getParameter("description"));
        adminService.saveBrand(b);
        resp.sendRedirect(req.getContextPath() + "/admin/brand");
    }
    private void brandDelete(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        adminService.deleteBrand(Integer.parseInt(req.getParameter("id")));
        resp.sendRedirect(req.getContextPath() + "/admin/brand");
    }

    /* ===== 订单管理 ===== */
    private void orderList(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setAttribute("orders", adminService.getAllOrders());
        req.getRequestDispatcher("/WEB-INF/jsp/admin-order.jsp").forward(req, resp);
    }
    private void orderDetail(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        int id = Integer.parseInt(req.getParameter("id"));
        req.setAttribute("order", adminService.getOrderDetail(id));
        req.getRequestDispatcher("/WEB-INF/jsp/admin-order.jsp").forward(req, resp);
    }
    private void orderStatus(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        int id = Integer.parseInt(req.getParameter("id"));
        String status = req.getParameter("status");
        adminService.updateOrderStatus(id, status);
        resp.sendRedirect(req.getContextPath() + "/admin/order");
    }

    /* ===== 用户管理 ===== */
    private void userList(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setAttribute("users", adminService.getAllUsers());
        req.getRequestDispatcher("/WEB-INF/jsp/admin-user.jsp").forward(req, resp);
    }
    private void userEdit(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String idStr = req.getParameter("id");
        if (idStr != null && !idStr.isEmpty()) {
            req.setAttribute("editUser", adminService.getUser(Integer.parseInt(idStr)));
        }
        req.setAttribute("users", adminService.getAllUsers());
        req.getRequestDispatcher("/WEB-INF/jsp/admin-user.jsp").forward(req, resp);
    }
    private void userSave(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        User u = new User();
        u.setId(Integer.parseInt(req.getParameter("id")));
        u.setRole(Integer.parseInt(req.getParameter("role")));
        u.setMembership(req.getParameter("membership"));
        u.setPoints(Integer.parseInt(req.getParameter("points")));
        adminService.updateUser(u);
        resp.sendRedirect(req.getContextPath() + "/admin/user");
    }
}
