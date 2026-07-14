package com.bubbletea.controller;

import com.bubbletea.entity.Brand;
import com.bubbletea.entity.Category;
import com.bubbletea.entity.Drink;
import com.bubbletea.entity.Promotion;
import com.bubbletea.entity.User;
import com.bubbletea.entity.UserPreference;
import com.bubbletea.service.BrandService;
import com.bubbletea.service.CategoryService;
import com.bubbletea.service.CouponService;
import com.bubbletea.service.DrinkService;
import com.bubbletea.service.PreferenceService;
import com.bubbletea.service.PromotionService;
import com.bubbletea.service.impl.BrandServiceImpl;
import com.bubbletea.service.impl.CategoryServiceImpl;
import com.bubbletea.service.impl.CouponServiceImpl;
import com.bubbletea.service.impl.DrinkServiceImpl;
import com.bubbletea.service.impl.PreferenceServiceImpl;
import com.bubbletea.service.impl.PromotionServiceImpl;

import java.util.*;
import java.util.stream.Collectors;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

/**
 * 首页控制器：展示品牌和分类，引导浏览茶饮
 */
@WebServlet("/home")
public class HomeServlet extends HttpServlet {

    private final BrandService       brandService       = new BrandServiceImpl();
    private final CategoryService    categoryService    = new CategoryServiceImpl();
    private final DrinkService       drinkService       = new DrinkServiceImpl();
    private final PreferenceService  prefService        = new PreferenceServiceImpl();
    private final PromotionService   promotionService   = new PromotionServiceImpl();
    private final CouponService      couponService      = new CouponServiceImpl();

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

        // 促销活动
        List<Promotion> activePromotions = promotionService.getActivePromotions();
        req.setAttribute("activePromotions", activePromotions);

        // 热销 TOP 5
        List<Drink> topSales = allDrinks.stream()
                .sorted((a,b) -> Integer.compare(b.getSales(), a.getSales()))
                .limit(5).collect(Collectors.toList());
        req.setAttribute("topSales", topSales);

        // 时段推荐
        int hour = Calendar.getInstance().get(Calendar.HOUR_OF_DAY);
        String timeHint;
        if (hour >= 6 && hour < 10) timeHint = "☀️ 早安能量站";
        else if (hour >= 10 && hour < 14) timeHint = "🌤️ 清爽午前时光";
        else if (hour >= 14 && hour < 17) timeHint = "☕ 午后小确幸";
        else timeHint = "🌙 晚间轻松饮";
        req.setAttribute("timeHint", timeHint);

        // 检查用户偏好 → 生成推荐
        HttpSession session = req.getSession(false);
        if (session != null && session.getAttribute("user") != null) {
            User user = (User) session.getAttribute("user");

            // 优惠券数量
            int couponCount = couponService.getUnusedCoupons(user.getId()).size();
            req.setAttribute("couponCount", couponCount);

            List<UserPreference> prefs = prefService.getPreferences(user.getId());
            req.setAttribute("hasPreference", !prefs.isEmpty());
            if (!prefs.isEmpty()) {
                List<Map<String, Object>> homeRec = prefService.recommendWithScore(user.getId(), 4);
                req.setAttribute("homeRecommend", homeRec);
            } else {
                // 无偏好时尝试自动学习
                PreferenceServiceImpl impl = (PreferenceServiceImpl) prefService;
                impl.learnFromHistory(user.getId());
                List<UserPreference> newPrefs = prefService.getPreferences(user.getId());
                req.setAttribute("hasPreference", !newPrefs.isEmpty());
                if (!newPrefs.isEmpty()) {
                    req.setAttribute("homeRecommend", prefService.recommendWithScore(user.getId(), 4));
                }
            }

            // 协同过滤推荐（基于最近订单中最常买的饮品）
            List<Drink> cfDrinks = getCollaborativeForUser(user.getId());
            req.setAttribute("cfDrinks", cfDrinks);
        }

        req.getRequestDispatcher("/WEB-INF/jsp/home.jsp").forward(req, resp);
    }

    /** 基于用户最近订单的协同过滤推荐 */
    private List<Drink> getCollaborativeForUser(int userId) {
        PreferenceServiceImpl impl = (PreferenceServiceImpl) prefService;
        // 找到用户最近订单中最常购买的饮品
        String sql = "SELECT oi.drink_id, COUNT(*) as cnt FROM tb_order_item oi " +
                     "JOIN tb_order o ON oi.order_id = o.id " +
                     "WHERE o.user_id = ? AND o.status != '已取消' " +
                     "GROUP BY oi.drink_id ORDER BY cnt DESC LIMIT 1";
        try {
            java.sql.Connection conn = com.bubbletea.util.DBUtil.getConnection();
            java.sql.PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, userId);
            java.sql.ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                int topDrinkId = rs.getInt("drink_id");
                com.bubbletea.util.DBUtil.close(conn, ps, rs);
                return impl.getAlsoBought(topDrinkId, 4);
            }
            com.bubbletea.util.DBUtil.close(conn, ps, rs);
        } catch (Exception e) { e.printStackTrace(); }
        return new ArrayList<>();
    }
}
