package com.bubbletea.controller;

import com.bubbletea.entity.Brand;
import com.bubbletea.entity.Category;
import com.bubbletea.entity.Drink;
import com.bubbletea.entity.User;
import com.bubbletea.entity.UserPreference;
import com.bubbletea.service.BrandService;
import com.bubbletea.service.CategoryService;
import com.bubbletea.service.DrinkService;
import com.bubbletea.service.PreferenceService;
import com.bubbletea.service.impl.BrandServiceImpl;
import com.bubbletea.service.impl.CategoryServiceImpl;
import com.bubbletea.service.impl.DrinkServiceImpl;
import com.bubbletea.service.impl.PreferenceServiceImpl;

import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

/**
 * 首页控制器：展示品牌和分类，引导浏览茶饮
 */
@WebServlet("/home")
public class HomeServlet extends HttpServlet {

    private final BrandService       brandService    = new BrandServiceImpl();
    private final CategoryService    categoryService = new CategoryServiceImpl();
    private final DrinkService       drinkService    = new DrinkServiceImpl();
    private final PreferenceService  prefService     = new PreferenceServiceImpl();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        List<Brand>    brands    = brandService.findAll();
        List<Category> categories = categoryService.findAll();
        List<Drink>    allDrinks  = drinkService.findAll();
        List<Drink>    hotDrinks  = allDrinks.subList(0, Math.min(8, allDrinks.size()));

        req.setAttribute("brands",     brands);
        req.setAttribute("categories", categories);
        req.setAttribute("hotDrinks",  hotDrinks);

        // 热销 TOP 5
        List<Drink> topSales = allDrinks.stream()
                .sorted((a,b) -> Integer.compare(b.getSales(), a.getSales()))
                .limit(5).collect(Collectors.toList());
        req.setAttribute("topSales", topSales);

        // 检查用户偏好 → 生成推荐
        HttpSession session = req.getSession(false);
        if (session != null && session.getAttribute("user") != null) {
            User user = (User) session.getAttribute("user");
            List<UserPreference> prefs = prefService.getPreferences(user.getId());
            req.setAttribute("hasPreference", !prefs.isEmpty());
            if (!prefs.isEmpty()) {
                List<Map<String, Object>> homeRec = prefService.recommendWithScore(user.getId(), 4);
                req.setAttribute("homeRecommend", homeRec);
            }
        }

        req.getRequestDispatcher("/WEB-INF/jsp/home.jsp").forward(req, resp);
    }
}
