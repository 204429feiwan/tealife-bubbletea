package com.bubbletea.service.impl;

import com.bubbletea.dao.DrinkDao;
import com.bubbletea.dao.UserPreferenceDao;
import com.bubbletea.dao.impl.DrinkDaoImpl;
import com.bubbletea.dao.impl.UserPreferenceDaoImpl;
import com.bubbletea.entity.Drink;
import com.bubbletea.entity.UserPreference;
import com.bubbletea.service.PreferenceService;

import java.util.*;
import java.util.stream.Collectors;

public class PreferenceServiceImpl implements PreferenceService {

    private final UserPreferenceDao prefDao  = new UserPreferenceDaoImpl();
    private final DrinkDao           drinkDao = new DrinkDaoImpl();

    @Override
    public List<UserPreference> getPreferences(int userId) {
        return prefDao.findByUserId(userId);
    }

    @Override
    public void savePreferences(int userId, List<UserPreference> preferences) {
        prefDao.deleteByUserId(userId);
        for (UserPreference p : preferences) {
            p.setUserId(userId);
            prefDao.save(p);
        }
    }

    /**
     * 多因素评分推荐算法（满分 100）：
     *
     *   总分 = 分类匹配(30) + 口味标签(25) + 甜度匹配(20) + 温度匹配(10) + 销量权重(15)
     */
    @Override
    public List<Drink> recommend(int userId, int topN) {
        List<UserPreference> prefs = prefDao.findByUserId(userId);
        if (prefs.isEmpty()) {
            return drinkDao.findAll().stream().limit(topN).collect(Collectors.toList());
        }

        // 汇总用户偏好
        Set<Integer> prefCategoryIds = new HashSet<>();
        Set<String>  prefTastes      = new HashSet<>();
        Set<String>  prefSweetness   = new HashSet<>();
        Set<String>  prefTemp        = new HashSet<>();
        for (UserPreference p : prefs) {
            if (p.getCategoryId() != null) prefCategoryIds.add(p.getCategoryId());
            if (p.getTaste() != null)      prefTastes.add(p.getTaste());
            if (p.getSweetness() != null)  prefSweetness.add(p.getSweetness());
            if (p.getTemperature() != null) prefTemp.add(p.getTemperature());
        }

        List<Drink> allDrinks = drinkDao.findAll();

        // 销量归一化基准
        int maxSales = allDrinks.stream().mapToInt(Drink::getSales).max().orElse(1);

        // 为每个饮品打分
        List<ScoredDrink> scored = new ArrayList<>();
        for (Drink d : allDrinks) {
            int categoryScore  = 0;
            int tasteScore     = 0;
            int sweetnessScore = 0;
            int tempScore      = 0;
            List<String> reasons = new ArrayList<>();

            // 1. 分类匹配（30 分）
            if (prefCategoryIds.contains(d.getCategoryId())) {
                categoryScore = 30;
                reasons.add("符合你的" + d.getCategoryName() + "偏好");
            }

            // 2. 口味标签匹配（25 分）
            String desc = d.getDescription() != null ? d.getDescription() : "";
            String name = d.getName();
            for (String kw : prefTastes) {
                if (desc.contains(kw) || name.contains(kw)) {
                    tasteScore = 25;
                    reasons.add("匹配你的「" + kw + "」口味");
                    break;
                }
            }
            // 无精确口味匹配时用模糊匹配
            if (tasteScore == 0) {
                for (String kw : prefTastes) {
                    if (kw.contains("果") && (name.contains("果") || name.contains("莓") || name.contains("桃") || name.contains("橙") || name.contains("柚") || name.contains("葡") || name.contains("芒") || name.contains("柠"))) {
                        tasteScore = 15;
                        reasons.add("果香类饮品");
                        break;
                    }
                    if (kw.contains("花") && (name.contains("花") || name.contains("桂") || name.contains("茉") || name.contains("玫"))) {
                        tasteScore = 15;
                        reasons.add("花香类饮品");
                        break;
                    }
                    if (kw.contains("清爽") && (name.contains("柠") || name.contains("柚") || name.contains("橙") || name.contains("茶"))) {
                        tasteScore = 15;
                        reasons.add("清爽类饮品");
                        break;
                    }
                    if (kw.contains("醇厚") && (name.contains("奶") || name.contains("酪") || name.contains("抹"))) {
                        tasteScore = 15;
                        reasons.add("醇厚类饮品");
                        break;
                    }
                }
            }

            // 3. 甜度匹配（20 分）— 基于描述和名称推断
            for (String sw : prefSweetness) {
                if (sw.contains("少") || sw.contains("微") || sw.contains("无") || sw.contains("半")) {
                    // 偏好低糖 → 果茶、纯茶更合适
                    if (d.getCategoryId() != null && (d.getCategoryId() == 1 || d.getCategoryId() == 3)) {
                        sweetnessScore = 20;
                        reasons.add("适合" + sw + "选择");
                        break;
                    }
                } else {
                    // 偏好全糖 → 奶茶更合适
                    if (d.getCategoryId() != null && d.getCategoryId() == 2) {
                        sweetnessScore = 20;
                        reasons.add("醇厚奶香之选");
                        break;
                    }
                }
            }
            if (sweetnessScore == 0) sweetnessScore = 10; // 默认中档

            // 4. 温度匹配（10 分）
            for (String tp : prefTemp) {
                if (tp.contains("热") || tp.contains("温")) {
                    if (d.getCategoryId() != null && (d.getCategoryId() == 2 || d.getCategoryId() == 3 || d.getCategoryId() == 4)) {
                        tempScore = 10;
                        break;
                    }
                } else {
                    if (d.getCategoryId() != null && (d.getCategoryId() == 1 || d.getCategoryId() == 5)) {
                        tempScore = 10;
                        break;
                    }
                }
            }
            if (tempScore == 0) tempScore = 5;

            // 5. 销量权重（15 分）
            int salesScore = (int) Math.round(15.0 * d.getSales() / Math.max(maxSales, 1));

            int total = categoryScore + tasteScore + sweetnessScore + tempScore + salesScore;

            // 无偏好匹配时确保有兜底理由
            if (reasons.isEmpty()) {
                reasons.add("当前热销饮品");
            }
            reasons.add("销量热门");

            scored.add(new ScoredDrink(d, total, reasons));
        }

        // 按总分降序排列，取 TOP N
        return scored.stream()
                .sorted(Comparator.comparingInt(ScoredDrink::getScore).reversed()
                        .thenComparingInt(s -> s.getDrink().getSales()))
                .limit(topN)
                .map(ScoredDrink::getDrink)
                .collect(Collectors.toList());
    }

    @Override
    public List<Map<String, Object>> recommendWithScore(int userId, int topN) {
        List<UserPreference> prefs = prefDao.findByUserId(userId);
        if (prefs.isEmpty()) {
            // 无偏好时返回热销 TOP N
            List<Map<String, Object>> result = new ArrayList<>();
            List<Drink> top = recommend(userId, topN);
            for (int i = 0; i < top.size(); i++) {
                Map<String, Object> m = new LinkedHashMap<>();
                m.put("drink", top.get(i));
                m.put("score", 80);
                m.put("reasons", Arrays.asList("热销人气之选", "销量领先"));
                m.put("rank", i + 1);
                result.add(m);
            }
            return result;
        }

        // 复用评分逻辑
        Set<Integer> prefCategoryIds = new HashSet<>();
        Set<String>  prefTastes      = new HashSet<>();
        Set<String>  prefSweetness   = new HashSet<>();
        Set<String>  prefTemp        = new HashSet<>();
        for (UserPreference p : prefs) {
            if (p.getCategoryId() != null) prefCategoryIds.add(p.getCategoryId());
            if (p.getTaste() != null)      prefTastes.add(p.getTaste());
            if (p.getSweetness() != null)  prefSweetness.add(p.getSweetness());
            if (p.getTemperature() != null) prefTemp.add(p.getTemperature());
        }

        List<Drink> allDrinks = drinkDao.findAll();
        int maxSales = allDrinks.stream().mapToInt(Drink::getSales).max().orElse(1);

        List<ScoredDrink> scored = new ArrayList<>();
        for (Drink d : allDrinks) {
            int categoryScore = 0, tasteScore = 0, sweetnessScore = 0, tempScore = 0;
            List<String> reasons = new ArrayList<>();

            if (prefCategoryIds.contains(d.getCategoryId())) {
                categoryScore = 30;
                reasons.add("符合你的" + d.getCategoryName() + "偏好");
            }
            String desc = d.getDescription() != null ? d.getDescription() : "";
            String name = d.getName();
            for (String kw : prefTastes) {
                if (desc.contains(kw) || name.contains(kw)) {
                    tasteScore = 25; reasons.add("匹配你的「" + kw + "」口味"); break;
                }
            }
            if (tasteScore == 0) {
                for (String kw : prefTastes) {
                    if (kw.contains("果") && name.matches(".*[果莓桃橙柚葡芒柠].*")) { tasteScore = 15; reasons.add("果香类饮品"); break; }
                    if (kw.contains("花") && name.matches(".*[花桂茉玫].*")) { tasteScore = 15; reasons.add("花香类饮品"); break; }
                    if (kw.contains("清爽") && name.matches(".*[柠柚橙茶].*")) { tasteScore = 15; reasons.add("清爽类饮品"); break; }
                    if (kw.contains("醇厚") && name.matches(".*[奶酪抹].*")) { tasteScore = 15; reasons.add("醇厚类饮品"); break; }
                }
            }
            for (String sw : prefSweetness) {
                if (sw.contains("少") || sw.contains("微") || sw.contains("无") || sw.contains("半")) {
                    if (d.getCategoryId() != null && (d.getCategoryId() == 1 || d.getCategoryId() == 3)) { sweetnessScore = 20; reasons.add("适合" + sw + "选择"); break; }
                } else {
                    if (d.getCategoryId() != null && d.getCategoryId() == 2) { sweetnessScore = 20; reasons.add("醇厚奶香之选"); break; }
                }
            }
            if (sweetnessScore == 0) sweetnessScore = 10;
            for (String tp : prefTemp) {
                if (tp.contains("热") || tp.contains("温")) {
                    if (d.getCategoryId() != null && (d.getCategoryId() == 2 || d.getCategoryId() == 3 || d.getCategoryId() == 4)) { tempScore = 10; break; }
                } else {
                    if (d.getCategoryId() != null && (d.getCategoryId() == 1 || d.getCategoryId() == 5)) { tempScore = 10; break; }
                }
            }
            if (tempScore == 0) tempScore = 5;
            int salesScore = (int) Math.round(15.0 * d.getSales() / Math.max(maxSales, 1));
            int total = categoryScore + tasteScore + sweetnessScore + tempScore + salesScore;
            if (reasons.isEmpty()) reasons.add("当前热销饮品");
            scored.add(new ScoredDrink(d, total, reasons));
        }

        List<Map<String, Object>> result = new ArrayList<>();
        scored.stream()
                .sorted(Comparator.comparingInt(ScoredDrink::getScore).reversed())
                .limit(topN)
                .forEach(s -> {
                    Map<String, Object> m = new LinkedHashMap<>();
                    m.put("drink", s.drink);
                    m.put("score", s.score);
                    m.put("reasons", s.reasons);
                    m.put("rank", result.size() + 1);
                    result.add(m);
                });
        return result;
    }

    /** 带评分和推荐理由的饮品包装 */
    public static class ScoredDrink {
        private final Drink drink;
        private final int score;
        private final List<String> reasons;

        public ScoredDrink(Drink drink, int score, List<String> reasons) {
            this.drink = drink; this.score = score; this.reasons = reasons;
        }
        public Drink getDrink() { return drink; }
        public int getScore() { return score; }
        public List<String> getReasons() { return reasons; }
    }
}
