package com.bubbletea.controller;

import com.bubbletea.entity.*;
import com.bubbletea.service.*;
import com.bubbletea.service.impl.*;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.*;

/**
 * 茶饮控制器：列表 / 详情 / 搜索建议
 *
 * /drink/list?brand_id=X      → 按品牌筛选
 * /drink/list?category_id=X  → 按分类筛选
 * /drink/list                 → 全部饮品
 * /drink/detail?id=X         → 饮品详情
 * /drink/suggest?q=X         → 搜索自动补全（JSON）
 */
@WebServlet("/drink/*")
public class DrinkServlet extends HttpServlet {

    private final DrinkService       drinkService       = new DrinkServiceImpl();
    private final BrandService       brandService       = new BrandServiceImpl();
    private final CategoryService    categoryService    = new CategoryServiceImpl();
    private final ReviewService      reviewService      = new ReviewServiceImpl();
    private final FavoriteService    favoriteService    = new FavoriteServiceImpl();
    private final PreferenceService  prefService        = new PreferenceServiceImpl();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String path = req.getPathInfo();

        if ("/detail".equals(path)) {
            detail(req, resp);
        } else if ("/suggest".equals(path)) {
            suggest(req, resp);
        } else if ("/compare".equals(path)) {
            compare(req, resp);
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

        req.setAttribute("brands",    brandService.findAll());
        req.setAttribute("categories", categoryService.findAll());

        if (brandIdStr != null && !brandIdStr.isEmpty()) {
            Integer brandId = parsePositiveId(brandIdStr, resp);
            if (brandId == null) return;
            drinks = drinkService.findByBrand(brandId);
            Brand brand = brandService.findById(brandId);
            req.setAttribute("title",     brand != null ? brand.getName() : "品牌");
            req.setAttribute("filterType", "brand");
            req.setAttribute("filterId",   brandId);
        } else if (categoryIdStr != null && !categoryIdStr.isEmpty()) {
            Integer categoryId = parsePositiveId(categoryIdStr, resp);
            if (categoryId == null) return;
            drinks = drinkService.findByCategory(categoryId);
            Category cat = categoryService.findById(categoryId);
            req.setAttribute("title",     cat != null ? cat.getName() : "分类");
            req.setAttribute("filterType", "category");
            req.setAttribute("filterId",   categoryId);
        } else {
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
        Integer drinkId = parsePositiveId(idStr, resp);
        if (drinkId == null) return;
        Drink drink = drinkService.findById(drinkId);
        if (drink == null) {
            resp.sendRedirect(req.getContextPath() + "/drink/list");
            return;
        }
        req.setAttribute("drink", drink);

        // 评论列表 + 评分
        List<Review> reviews = reviewService.getDrinkReviews(drinkId);
        req.setAttribute("reviews", reviews);
        req.setAttribute("rating", reviewService.getDrinkRating(drinkId));

        // 协同过滤：购买此饮品的用户也买了...
        PreferenceServiceImpl prefImpl = (PreferenceServiceImpl) prefService;
        List<Drink> alsoBought = prefImpl.getAlsoBought(drinkId, 4);
        req.setAttribute("alsoBought", alsoBought);

        // 收藏状态
        HttpSession session = req.getSession(false);
        if (session != null && session.getAttribute("user") != null) {
            User user = (User) session.getAttribute("user");
            req.setAttribute("isFavorited", favoriteService.isFavorited(user.getId(), drinkId));
        }

        req.getRequestDispatcher("/WEB-INF/jsp/drink-detail.jsp").forward(req, resp);
    }

    /** 搜索自动补全（JSON） */
    private void suggest(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        resp.setContentType("application/json;charset=UTF-8");
        String q = req.getParameter("q");
        if (q == null || q.trim().isEmpty()) {
            resp.getWriter().write("[]");
            return;
        }
        List<Drink> results = drinkService.searchByName(q.trim());
        StringBuilder json = new StringBuilder("[");
        for (int i = 0; i < results.size(); i++) {
            if (i > 0) json.append(",");
            Drink d = results.get(i);
            json.append("{\"id\":").append(d.getId())
                .append(",\"name\":\"").append(escapeJson(d.getName())).append("\"")
                .append(",\"brand\":\"").append(escapeJson(d.getBrandName())).append("\"")
                .append(",\"price\":").append(d.getPrice())
                .append(",\"image\":\"").append(escapeJson(d.getImage() != null ? d.getImage() : "default/drink.svg")).append("\"")
                .append("}");
        }
        json.append("]");
        resp.getWriter().write(json.toString());
    }

    /** 饮品对比 */
    private void compare(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String idsStr = req.getParameter("ids");
        if (idsStr == null || idsStr.isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/drink/list");
            return;
        }
        String[] parts = idsStr.split(",");
        List<Drink> compareList = new ArrayList<>();
        for (String p : parts) {
            try {
                Drink d = drinkService.findById(Integer.parseInt(p.trim()));
                if (d != null) compareList.add(d);
            } catch (NumberFormatException ignored) {}
        }
        req.setAttribute("compareList", compareList);
        req.getRequestDispatcher("/WEB-INF/jsp/compare.jsp").forward(req, resp);
    }

    private Integer parsePositiveId(String value, HttpServletResponse resp) throws IOException {
        try {
            int id = Integer.parseInt(value);
            if (id > 0) return id;
        } catch (NumberFormatException ignored) {
            // Respond below with a controlled client error.
        }
        resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "参数 id 必须为正整数");
        return null;
    }

    private String escapeJson(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\").replace("\"", "\\\"");
    }
}
