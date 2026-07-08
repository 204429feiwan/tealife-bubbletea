package com.bubbletea.controller;

import com.bubbletea.entity.Drink;
import com.bubbletea.entity.User;
import com.bubbletea.service.DrinkService;
import com.bubbletea.service.PreferenceService;
import com.bubbletea.service.impl.DrinkServiceImpl;
import com.bubbletea.service.impl.PreferenceServiceImpl;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;
import java.util.Map;

@WebServlet("/recommend")
public class RecommendServlet extends HttpServlet {

    private final PreferenceService prefService = new PreferenceServiceImpl();
    private final DrinkService      drinkService = new DrinkServiceImpl();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");
        if (user == null) {
            resp.sendRedirect(req.getContextPath() + "/user/login");
            return;
        }

        // 使用带评分的推荐
        List<Map<String, Object>> scoredList = prefService.recommendWithScore(user.getId(), 5);
        req.setAttribute("scoredList", scoredList);

        // 同时传递热销排行供侧边参考
        List<Drink> hotSales = drinkService.findAll().subList(0, Math.min(5, drinkService.findAll().size()));
        req.setAttribute("hotSales", hotSales);

        req.getRequestDispatcher("/WEB-INF/jsp/recommend.jsp").forward(req, resp);
    }
}
