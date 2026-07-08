package com.bubbletea.controller;

import com.bubbletea.entity.Brand;
import com.bubbletea.entity.Category;
import com.bubbletea.entity.Drink;
import com.bubbletea.service.BrandService;
import com.bubbletea.service.CategoryService;
import com.bubbletea.service.DrinkService;
import com.bubbletea.service.impl.BrandServiceImpl;
import com.bubbletea.service.impl.CategoryServiceImpl;
import com.bubbletea.service.impl.DrinkServiceImpl;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;

/**
 * 茶饮控制器：列表 / 详情
 *
 * /drink/list?brand_id=X      → 按品牌筛选
 * /drink/list?category_id=X  → 按分类筛选
 * /drink/list                 → 全部饮品
 * /drink/detail?id=X         → 饮品详情
 */
@WebServlet("/drink/*")
public class DrinkServlet extends HttpServlet {

    private final DrinkService    drinkService    = new DrinkServiceImpl();
    private final BrandService    brandService    = new BrandServiceImpl();
    private final CategoryService categoryService = new CategoryServiceImpl();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String path = req.getPathInfo();

        if ("/detail".equals(path)) {
            detail(req, resp);
        } else {
            list(req, resp);
        }
    }

    /** 饮品列表（支持按品牌/分类筛选） */
    private void list(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String brandIdStr    = req.getParameter("brand_id");
        String categoryIdStr = req.getParameter("category_id");
        List<Drink> drinks;

        // 同时传递全部品牌和分类给 JSP（用于导航）
        req.setAttribute("brands",    brandService.findAll());
        req.setAttribute("categories", categoryService.findAll());

        if (brandIdStr != null && !brandIdStr.isEmpty()) {
            // --- 按品牌筛选 ---
            int brandId = Integer.parseInt(brandIdStr);
            drinks = drinkService.findByBrand(brandId);
            Brand brand = brandService.findById(brandId);
            req.setAttribute("title",     brand != null ? brand.getName() : "品牌");
            req.setAttribute("filterType", "brand");
            req.setAttribute("filterId",   brandId);
        } else if (categoryIdStr != null && !categoryIdStr.isEmpty()) {
            // --- 按分类筛选 ---
            int categoryId = Integer.parseInt(categoryIdStr);
            drinks = drinkService.findByCategory(categoryId);
            Category cat = categoryService.findById(categoryId);
            req.setAttribute("title",     cat != null ? cat.getName() : "分类");
            req.setAttribute("filterType", "category");
            req.setAttribute("filterId",   categoryId);
        } else {
            // --- 全部饮品 ---
            drinks = drinkService.findAll();
            req.setAttribute("title",      "全部饮品");
            req.setAttribute("filterType", "all");
        }

        req.setAttribute("drinks", drinks);
        req.getRequestDispatcher("/WEB-INF/jsp/drink-list.jsp").forward(req, resp);
    }

    /** 饮品详情 */
    private void detail(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String idStr = req.getParameter("id");
        if (idStr == null || idStr.isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/drink/list");
            return;
        }
        Drink drink = drinkService.findById(Integer.parseInt(idStr));
        if (drink == null) {
            resp.sendRedirect(req.getContextPath() + "/drink/list");
            return;
        }
        req.setAttribute("drink", drink);
        req.getRequestDispatcher("/WEB-INF/jsp/drink-detail.jsp").forward(req, resp);
    }
}
