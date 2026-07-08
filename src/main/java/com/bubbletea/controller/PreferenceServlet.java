package com.bubbletea.controller;

import com.bubbletea.entity.*;
import com.bubbletea.service.CategoryService;
import com.bubbletea.service.PreferenceService;
import com.bubbletea.service.impl.CategoryServiceImpl;
import com.bubbletea.service.impl.PreferenceServiceImpl;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

/**
 * 用户偏好与推荐控制器
 *
 * /preference/page  → 偏好填写页
 * /preference/save  → 保存偏好
 * /recommend        → 推荐结果页
 */
@WebServlet("/preference/*")
public class PreferenceServlet extends HttpServlet {

    private final PreferenceService prefService    = new PreferenceServiceImpl();
    private final CategoryService   categoryService = new CategoryServiceImpl();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String path = req.getPathInfo();
        if ("/page".equals(path)) {
            showPreferencePage(req, resp);
        } else if ("/save".equals(path)) {
            resp.sendRedirect(req.getContextPath() + "/preference/page");
        } else {
            resp.sendRedirect(req.getContextPath() + "/home");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String path = req.getPathInfo();
        if ("/save".equals(path)) {
            savePreference(req, resp);
        } else {
            resp.sendRedirect(req.getContextPath() + "/home");
        }
    }

    /** 显示偏好填写页面 */
    private void showPreferencePage(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        List<Category> categories = categoryService.findAll();
        req.setAttribute("categories", categories);
        req.getRequestDispatcher("/WEB-INF/jsp/preference.jsp").forward(req, resp);
    }

    /** 保存偏好 */
    private void savePreference(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");
        if (user == null) {
            resp.sendRedirect(req.getContextPath() + "/user/login");
            return;
        }

        List<UserPreference> prefs = new ArrayList<>();

        // 支持多条偏好录入（以逗号分隔的索引）
        String[] tastes      = req.getParameterValues("taste");
        String[] sweetnesses = req.getParameterValues("sweetness");
        String[] temps       = req.getParameterValues("temperature");
        String[] categoryIds = req.getParameterValues("categoryId");

        if (tastes != null) {
            for (int i = 0; i < tastes.length; i++) {
                UserPreference up = new UserPreference();
                up.setTaste(tastes[i]);
                if (sweetnesses != null && i < sweetnesses.length) up.setSweetness(sweetnesses[i]);
                if (temps != null && i < temps.length) up.setTemperature(temps[i]);
                if (categoryIds != null && i < categoryIds.length && !categoryIds[i].isEmpty())
                    up.setCategoryId(Integer.parseInt(categoryIds[i]));
                prefs.add(up);
            }
        }

        prefService.savePreferences(user.getId(), prefs);
        resp.sendRedirect(req.getContextPath() + "/recommend");
    }
}
