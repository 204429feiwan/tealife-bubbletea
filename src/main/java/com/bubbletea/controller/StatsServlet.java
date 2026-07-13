package com.bubbletea.controller;

import com.bubbletea.entity.User;
import com.bubbletea.service.StatsService;
import com.bubbletea.service.impl.StatsServiceImpl;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.*;

/**
 * 数据统计API（返回JSON给前端ECharts消费）
 *
 * GET /admin/stats/overview       → 概览数据
 * GET /admin/stats/salesTrend     → 近7天销售趋势
 * GET /admin/stats/category       → 品类分布
 * GET /admin/stats/brand          → 品牌对比
 * GET /admin/stats/top10          → 热销TOP10
 * GET /admin/stats/tasteDist      → 口味分布
 * GET /admin/stats/hourHeatmap    → 时段热力
 * GET /admin/stats/userTaste      → 用户口味雷达
 */
@WebServlet("/admin/stats/*")
public class StatsServlet extends HttpServlet {

    private final StatsService statsService = new StatsServiceImpl();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        if (!checkAdmin(req, resp)) return;

        resp.setContentType("application/json;charset=UTF-8");
        String path = req.getPathInfo();
        Object data = null;

        if ("/overview".equals(path)) {
            data = statsService.getOverview();
        } else if ("/salesTrend".equals(path)) {
            data = statsService.getSalesTrend(7);
        } else if ("/category".equals(path)) {
            data = statsService.getCategoryPie();
        } else if ("/brand".equals(path)) {
            data = statsService.getBrandBar();
        } else if ("/top10".equals(path)) {
            data = statsService.getTop10();
        } else if ("/tasteDist".equals(path)) {
            data = statsService.getTasteDist();
        } else if ("/hourHeatmap".equals(path)) {
            data = statsService.getHourHeatmap();
        } else if ("/userTaste".equals(path)) {
            User user = (User) req.getSession().getAttribute("user");
            data = statsService.getUserTasteRadar(user.getId());
        } else {
            Map<String, Object> all = new LinkedHashMap<>();
            all.put("overview", statsService.getOverview());
            all.put("salesTrend", statsService.getSalesTrend(7));
            all.put("category", statsService.getCategoryPie());
            all.put("brand", statsService.getBrandBar());
            all.put("top10", statsService.getTop10());
            data = all;
        }

        // 手动构造JSON（避免依赖Gson，保持简洁）
        resp.getWriter().write(toJson(data));
    }

    private boolean checkAdmin(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            resp.sendError(403); return false;
        }
        User user = (User) session.getAttribute("user");
        if (!user.isAdmin()) {
            resp.sendError(403); return false;
        }
        return true;
    }

    /** 简易JSON序列化（支持Map、List、Number、String） */
    @SuppressWarnings("unchecked")
    private String toJson(Object obj) {
        if (obj == null) return "null";
        if (obj instanceof String) return "\"" + escape((String) obj) + "\"";
        if (obj instanceof Number || obj instanceof Boolean) return obj.toString();
        if (obj instanceof Map) {
            Map<String, Object> map = (Map<String, Object>) obj;
            StringBuilder sb = new StringBuilder("{");
            boolean first = true;
            for (Map.Entry<String, Object> e : map.entrySet()) {
                if (!first) sb.append(",");
                sb.append("\"").append(escape(e.getKey())).append("\":").append(toJson(e.getValue()));
                first = false;
            }
            return sb.append("}").toString();
        }
        if (obj instanceof List) {
            List<Object> list = (List<Object>) obj;
            StringBuilder sb = new StringBuilder("[");
            for (int i = 0; i < list.size(); i++) {
                if (i > 0) sb.append(",");
                sb.append(toJson(list.get(i)));
            }
            return sb.append("]").toString();
        }
        return "\"" + escape(obj.toString()) + "\"";
    }

    private String escape(String s) {
        return s.replace("\\", "\\\\").replace("\"", "\\\"");
    }
}
