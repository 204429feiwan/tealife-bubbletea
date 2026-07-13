package com.bubbletea.service.impl;

import com.bubbletea.dao.DrinkDao;
import com.bubbletea.dao.UserPreferenceDao;
import com.bubbletea.dao.impl.DrinkDaoImpl;
import com.bubbletea.dao.impl.UserPreferenceDaoImpl;
import com.bubbletea.entity.Drink;
import com.bubbletea.entity.UserPreference;
import com.bubbletea.service.PreferenceService;
import com.bubbletea.util.DBUtil;

import java.sql.*;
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

    // ==================== 协同过滤 ====================

    /**
     * 基于订单共现的协同过滤：购买此饮品的用户也买了...
     * Item-based CF：构建共现矩阵，返回最相关的N款饮品
     */
    public List<Drink> getAlsoBought(int drinkId, int limit) {
        String sql = "SELECT oi2.drink_id, COUNT(*) as cnt FROM tb_order_item oi1 " +
                     "JOIN tb_order_item oi2 ON oi1.order_id = oi2.order_id " +
                     "WHERE oi1.drink_id = ? AND oi2.drink_id != ? " +
                     "GROUP BY oi2.drink_id ORDER BY cnt DESC LIMIT ?";
        List<Integer> ids = new ArrayList<>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, drinkId);
            ps.setInt(2, drinkId);
            ps.setInt(3, limit);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) ids.add(rs.getInt("drink_id"));
            }
        } catch (SQLException e) { e.printStackTrace(); }

        if (ids.isEmpty()) {
            // 冷启动：返回同品牌热销
            Drink self = drinkDao.findById(drinkId);
            if (self != null) {
                List<Drink> sameBrand = drinkDao.findByBrand(self.getBrandId());
                return sameBrand.stream()
                        .filter(d -> d.getId() != drinkId)
                        .limit(limit).collect(Collectors.toList());
            }
            return drinkDao.findAll().stream().limit(limit).collect(Collectors.toList());
        }
        return drinkDao.findByIds(ids);
    }

    // ==================== 时间感知推荐 ====================

    /**
     * 根据当前时段调整推荐权重，返回最适合当下享用的茶饮
     *
     * 时段映射：
     *   6-10 早间 → 咖啡(4) > 纯茶(3) > 奶茶(2)
     *   10-14 午前 → 果茶(1) > 奶茶(2) > 果汁(5)
     *   14-17 午后 → 果茶(1) > 纯茶(3) > 奶茶(2)
     *   17-22 晚间 → 奶茶(2) > 果茶(1) > 纯茶(3)
     */
    public List<Drink> recommendByTime(int userId, int topN) {
        int hour = Calendar.getInstance().get(Calendar.HOUR_OF_DAY);
        final List<Integer> priorityCategoryIds;

        if (hour >= 6 && hour < 10) {
            priorityCategoryIds = Arrays.asList(4, 3, 2);
        } else if (hour >= 10 && hour < 14) {
            priorityCategoryIds = Arrays.asList(1, 2, 5);
        } else if (hour >= 14 && hour < 17) {
            priorityCategoryIds = Arrays.asList(1, 3, 2);
        } else {
            priorityCategoryIds = Arrays.asList(2, 1, 3);
        }

        List<Drink> allDrinks = drinkDao.findAll();
        List<Drink> scored = new ArrayList<>(allDrinks);

        // 按时段优先级排序
        scored.sort((a, b) -> {
            int idxA = priorityCategoryIds.indexOf(a.getCategoryId());
            int idxB = priorityCategoryIds.indexOf(b.getCategoryId());
            if (idxA == -1) idxA = 99;
            if (idxB == -1) idxB = 99;
            return Integer.compare(idxA, idxB);
        });

        return scored.stream().limit(topN).collect(Collectors.toList());
    }

    // ==================== 历史订单自动学习 ====================

    /**
     * 分析用户历史订单 → 自动生成偏好画像
     * 返回生成的偏好标签列表
     */
    public List<String> learnFromHistory(int userId) {
        List<String> learned = new ArrayList<>();
        String sql = "SELECT d.name, d.description, c.name AS cat_name, d.price, COUNT(*) AS cnt " +
                     "FROM tb_order_item oi " +
                     "JOIN tb_order o ON oi.order_id = o.id " +
                     "JOIN tb_drink d ON oi.drink_id = d.id " +
                     "JOIN tb_category c ON d.category_id = c.id " +
                     "WHERE o.user_id = ? AND o.status != '已取消' " +
                     "GROUP BY d.id ORDER BY cnt DESC";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                int totalOrders = 0;
                Map<Integer, Integer> catCount = new HashMap<>();
                Set<String> flavors = new LinkedHashSet<>();

                while (rs.next()) {
                    String name = rs.getString("name");
                    String desc = rs.getString("description");
                    String catName = rs.getString("cat_name");
                    int cnt = rs.getInt("cnt");
                    totalOrders += cnt;

                    int catId = rs.getMetaData().getColumnCount() >= 5 ? 0 : 0;
                    catCount.merge(getCatIdByName(catName), cnt, Integer::sum);

                    // 口味分析
                    String combined = (name + desc).toLowerCase();
                    if (combined.contains("果") || combined.contains("莓") || combined.contains("葡")
                            || combined.contains("橙") || combined.contains("芒") || combined.contains("柠")
                            || combined.contains("柚") || combined.contains("桃")) {
                        flavors.add("果香");
                    }
                    if (combined.contains("奶") || combined.contains("酪") || combined.contains("醇")
                            || combined.contains("芋") || combined.contains("波")) {
                        flavors.add("醇厚");
                    }
                    if (combined.contains("花") || combined.contains("桂") || combined.contains("茉")
                            || combined.contains("玫")) {
                        flavors.add("花香");
                    }
                    if (combined.contains("茶") || combined.contains("柠") || combined.contains("柚")
                            || combined.contains("清爽")) {
                        flavors.add("清爽");
                    }
                }

                if (totalOrders > 0) {
                    // 找出最喜欢的分类
                    int topCat = catCount.entrySet().stream()
                            .max(Map.Entry.comparingByValue()).map(Map.Entry::getKey).orElse(0);

                    // 保存为偏好
                    prefDao.deleteByUserId(userId);
                    for (String taste : flavors) {
                        UserPreference p = new UserPreference();
                        p.setUserId(userId);
                        p.setTaste(taste);
                        if (topCat > 0) p.setCategoryId(topCat);
                        p.setSweetness("半糖");
                        p.setTemperature("常温");
                        prefDao.save(p);
                        learned.add(taste);
                    }
                    // 没有口味时给默认值
                    if (flavors.isEmpty()) {
                        UserPreference p = new UserPreference();
                        p.setUserId(userId);
                        p.setTaste("清爽");
                        if (topCat > 0) p.setCategoryId(topCat);
                        p.setSweetness("半糖");
                        p.setTemperature("常温");
                        prefDao.save(p);
                        learned.add("清爽");
                    }
                }
            }
        } catch (SQLException e) { e.printStackTrace(); }

        return learned;
    }

    private int getCatIdByName(String name) {
        if (name == null) return 0;
        switch (name) {
            case "果茶": return 1;
            case "奶茶": return 2;
            case "纯茶": return 3;
            case "咖啡": return 4;
            case "鲜榨果汁": return 5;
            default: return 0;
        }
    }

    // ==================== 原有推荐算法（增强版 + 评分权重） ====================

    /**
     * 多因素评分推荐算法（满分 100 → 115）
     *
     *   总分 = 分类匹配(30) + 口味标签(25) + 甜度匹配(20) + 温度匹配(10) + 销量权重(15) + 评分权重(15)
     */
    @Override
    public List<Drink> recommend(int userId, int topN) {
        List<UserPreference> prefs = prefDao.findByUserId(userId);
        if (prefs.isEmpty()) {
            // 无偏好时尝试学习
            List<String> learned = learnFromHistory(userId);
            if (learned.isEmpty()) {
                return drinkDao.findAll().stream().limit(topN).collect(Collectors.toList());
            }
            prefs = prefDao.findByUserId(userId);
        }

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

        // 预加载所有饮品的平均评分
        Map<Integer, Double> ratingMap = new HashMap<>();
        for (Drink d : allDrinks) {
            ratingMap.put(d.getId(), getAvgRatingForDrink(d.getId()));
        }
        double maxRating = ratingMap.values().stream().mapToDouble(Double::doubleValue).max().orElse(5.0);

        List<ScoredDrink> scored = new ArrayList<>();
        for (Drink d : allDrinks) {
            int categoryScore = 0, tasteScore = 0, sweetnessScore = 0, tempScore = 0;
            List<String> reasons = new ArrayList<>();

            // 1. 分类匹配（30 分）
            if (prefCategoryIds.contains(d.getCategoryId())) {
                categoryScore = 30;
                reasons.add("符合你的" + d.getCategoryName() + "偏好");
            }

            // 2. 口味标签匹配（25 分）
            String desc = (d.getDescription() != null ? d.getDescription() : "");
            String name = d.getName();
            for (String kw : prefTastes) {
                if (desc.contains(kw) || name.contains(kw)) {
                    tasteScore = 25; reasons.add("匹配你的「" + kw + "」口味"); break;
                }
            }
            if (tasteScore == 0) {
                for (String kw : prefTastes) {
                    if (kw.contains("果") && name.matches(".*[果莓桃橙柚葡芒柠].*"))
                    { tasteScore = 15; reasons.add("果香类饮品"); break; }
                    if (kw.contains("花") && name.matches(".*[花桂茉玫].*"))
                    { tasteScore = 15; reasons.add("花香类饮品"); break; }
                    if (kw.contains("清爽") && name.matches(".*[柠柚橙茶].*"))
                    { tasteScore = 15; reasons.add("清爽类饮品"); break; }
                    if (kw.contains("醇厚") && name.matches(".*[奶酪抹].*"))
                    { tasteScore = 15; reasons.add("醇厚类饮品"); break; }
                }
            }

            // 3. 甜度匹配（20 分）
            for (String sw : prefSweetness) {
                if (sw.contains("少") || sw.contains("微") || sw.contains("无") || sw.contains("半")) {
                    if (d.getCategoryId() != null && (d.getCategoryId() == 1 || d.getCategoryId() == 3))
                    { sweetnessScore = 20; reasons.add("适合" + sw + "选择"); break; }
                } else {
                    if (d.getCategoryId() != null && d.getCategoryId() == 2)
                    { sweetnessScore = 20; reasons.add("醇厚奶香之选"); break; }
                }
            }
            if (sweetnessScore == 0) sweetnessScore = 10;

            // 4. 温度匹配（10 分）
            for (String tp : prefTemp) {
                if (tp.contains("热") || tp.contains("温")) {
                    if (d.getCategoryId() != null && (d.getCategoryId() == 2 || d.getCategoryId() == 3 || d.getCategoryId() == 4))
                    { tempScore = 10; break; }
                } else {
                    if (d.getCategoryId() != null && (d.getCategoryId() == 1 || d.getCategoryId() == 5))
                    { tempScore = 10; break; }
                }
            }
            if (tempScore == 0) tempScore = 5;

            // 5. 销量权重（15 分）
            int salesScore = (int) Math.round(15.0 * d.getSales() / Math.max(maxSales, 1));

            // 6. 评分权重（15 分）—— 新增
            double drinkRating = ratingMap.getOrDefault(d.getId(), 0.0);
            int ratingScore = (maxRating > 0) ? (int) Math.round(15.0 * drinkRating / maxRating) : 8;

            int total = categoryScore + tasteScore + sweetnessScore + tempScore + salesScore + ratingScore;

            if (reasons.isEmpty()) reasons.add("当前热销饮品");
            scored.add(new ScoredDrink(d, total, reasons));
        }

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
            // 尝试自动学习
            learnFromHistory(userId);
            prefs = prefDao.findByUserId(userId);
        }
        if (prefs.isEmpty()) {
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
        Map<Integer, Double> ratingMap = new HashMap<>();
        for (Drink d : allDrinks) ratingMap.put(d.getId(), getAvgRatingForDrink(d.getId()));
        double maxRating = ratingMap.values().stream().mapToDouble(Double::doubleValue).max().orElse(5.0);

        List<ScoredDrink> scored = new ArrayList<>();
        for (Drink d : allDrinks) {
            int categoryScore = 0, tasteScore = 0, sweetnessScore = 0, tempScore = 0;
            List<String> reasons = new ArrayList<>();

            if (prefCategoryIds.contains(d.getCategoryId())) {
                categoryScore = 30;
                reasons.add("符合你的" + d.getCategoryName() + "偏好");
            }
            String desc = (d.getDescription() != null ? d.getDescription() : "");
            String name = d.getName();
            for (String kw : prefTastes) {
                if (desc.contains(kw) || name.contains(kw)) {
                    tasteScore = 25; reasons.add("匹配你的「" + kw + "」口味"); break;
                }
            }
            if (tasteScore == 0) {
                for (String kw : prefTastes) {
                    if (kw.contains("果") && name.matches(".*[果莓桃橙柚葡芒柠].*"))
                    { tasteScore = 15; reasons.add("果香类饮品"); break; }
                    if (kw.contains("花") && name.matches(".*[花桂茉玫].*"))
                    { tasteScore = 15; reasons.add("花香类饮品"); break; }
                    if (kw.contains("清爽") && name.matches(".*[柠柚橙茶].*"))
                    { tasteScore = 15; reasons.add("清爽类饮品"); break; }
                    if (kw.contains("醇厚") && name.matches(".*[奶酪抹].*"))
                    { tasteScore = 15; reasons.add("醇厚类饮品"); break; }
                }
            }
            for (String sw : prefSweetness) {
                if (sw.contains("少") || sw.contains("微") || sw.contains("无") || sw.contains("半")) {
                    if (d.getCategoryId() != null && (d.getCategoryId() == 1 || d.getCategoryId() == 3))
                    { sweetnessScore = 20; reasons.add("适合" + sw + "选择"); break; }
                } else {
                    if (d.getCategoryId() != null && d.getCategoryId() == 2)
                    { sweetnessScore = 20; reasons.add("醇厚奶香之选"); break; }
                }
            }
            if (sweetnessScore == 0) sweetnessScore = 10;
            for (String tp : prefTemp) {
                if (tp.contains("热") || tp.contains("温")) {
                    if (d.getCategoryId() != null && (d.getCategoryId() == 2 || d.getCategoryId() == 3 || d.getCategoryId() == 4))
                    { tempScore = 10; break; }
                } else {
                    if (d.getCategoryId() != null && (d.getCategoryId() == 1 || d.getCategoryId() == 5))
                    { tempScore = 10; break; }
                }
            }
            if (tempScore == 0) tempScore = 5;
            int salesScore = (int) Math.round(15.0 * d.getSales() / Math.max(maxSales, 1));
            double drinkRating = ratingMap.getOrDefault(d.getId(), 0.0);
            int ratingScore = (maxRating > 0) ? (int) Math.round(15.0 * drinkRating / maxRating) : 8;
            int total = categoryScore + tasteScore + sweetnessScore + tempScore + salesScore + ratingScore;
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

    /** 从 tb_review 获取饮品平均评分 */
    private double getAvgRatingForDrink(int drinkId) {
        String sql = "SELECT COALESCE(AVG(rating),0) FROM tb_review WHERE drink_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, drinkId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getDouble(1);
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return 0;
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
