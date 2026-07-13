package com.bubbletea.controller;

import com.bubbletea.entity.Drink;
import com.bubbletea.entity.User;
import com.bubbletea.service.DrinkService;
import com.bubbletea.service.PreferenceService;
import com.bubbletea.service.StatsService;
import com.bubbletea.service.impl.DrinkServiceImpl;
import com.bubbletea.service.impl.PreferenceServiceImpl;
import com.bubbletea.service.impl.StatsServiceImpl;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.*;

@WebServlet("/recommend/*")
public class RecommendServlet extends HttpServlet {

    private final PreferenceService prefService = new PreferenceServiceImpl();
    private final DrinkService      drinkService = new DrinkServiceImpl();
    private final StatsService      statsService = new StatsServiceImpl();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");
        if (user == null) {
            resp.sendRedirect(req.getContextPath() + "/user/login");
            return;
        }

        String path = req.getPathInfo();

        if ("/surprise".equals(path)) {
            surprise(req, resp);
        } else if ("/learn".equals(path)) {
            learn(req, resp);
        } else {
            normal(req, resp);
        }
    }

    /** 普通推荐页 */
    private void normal(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        User user = (User) req.getSession().getAttribute("user");

        // 带评分的个性化推荐
        List<Map<String, Object>> scoredList = prefService.recommendWithScore(user.getId(), 5);
        req.setAttribute("scoredList", scoredList);

        // 热销排行
        List<Drink> allDrinks = drinkService.findAll();
        List<Drink> hotSales = allDrinks.subList(0, Math.min(5, allDrinks.size()));
        req.setAttribute("hotSales", hotSales);

        // 时段推荐
        PreferenceServiceImpl impl = (PreferenceServiceImpl) prefService;
        List<Drink> timeRec = impl.recommendByTime(user.getId(), 4);
        req.setAttribute("timeRec", timeRec);
        // 时段推荐提示
        int hour = Calendar.getInstance().get(Calendar.HOUR_OF_DAY);
        String timeHint;
        if (hour >= 6 && hour < 10) timeHint = "☀️ 早安！来一杯提神醒脑的";
        else if (hour >= 10 && hour < 14) timeHint = "🌤️ 上午好！清爽果茶正当时";
        else if (hour >= 14 && hour < 17) timeHint = "☕ 午后时光，一杯好茶解解乏";
        else timeHint = "🌙 晚间好！暖暖一杯放松身心";
        req.setAttribute("timeHint", timeHint);

        // 用户口味雷达图数据
        Map<String, Object> tasteRadar = statsService.getUserTasteRadar(user.getId());
        req.setAttribute("tasteRadar", tasteRadar);

        req.getRequestDispatcher("/WEB-INF/jsp/recommend.jsp").forward(req, resp);
    }

    /** "随便喝啥" —— 智能随机推荐 */
    private void surprise(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        User user = (User) req.getSession().getAttribute("user");

        PreferenceServiceImpl impl = (PreferenceServiceImpl) prefService;
        List<Map<String, Object>> scored = impl.recommendWithScore(user.getId(), 10);

        // 从Top10中随机选一个
        Random rand = new Random();
        Map<String, Object> pick = scored.get(rand.nextInt(Math.min(scored.size(), 5)));

        req.setAttribute("surpriseDrink", pick.get("drink"));
        req.setAttribute("surpriseScore", pick.get("score"));
        req.setAttribute("surpriseReasons", pick.get("reasons"));
        req.setAttribute("surpriseRank", pick.get("rank"));

        // 时段提示
        int hour = Calendar.getInstance().get(Calendar.HOUR_OF_DAY);
        String timeHint = "";
        if (hour >= 6 && hour < 10) timeHint = "早安能量站！☀️";
        else if (hour >= 10 && hour < 14) timeHint = "上午提神时刻！🌤️";
        else if (hour >= 14 && hour < 17) timeHint = "午后小确幸！☕";
        else timeHint = "晚间轻松饮！🌙";
        req.setAttribute("timeHint", timeHint);

        req.getRequestDispatcher("/WEB-INF/jsp/recommend.jsp").forward(req, resp);
    }

    /** 从历史订单自动学习偏好 */
    private void learn(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {
        User user = (User) req.getSession().getAttribute("user");
        PreferenceServiceImpl impl = (PreferenceServiceImpl) prefService;
        List<String> learned = impl.learnFromHistory(user.getId());
        req.getSession().setAttribute("toast",
                learned.isEmpty() ? "暂无足够订单数据来分析你的口味，先逛逛吧~" : "已分析你的口味偏好：" + String.join("、", learned));
        resp.sendRedirect(req.getContextPath() + "/recommend");
    }
}
