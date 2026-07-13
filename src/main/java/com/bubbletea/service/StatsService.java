package com.bubbletea.service;

import java.util.List;
import java.util.Map;

public interface StatsService {

    /** 销售概览：今日销售额、本周销售额、总订单数、总用户数 */
    Map<String, Object> getOverview();

    /** 近N天销售趋势 [{"date":"2026-07-10","total":1234.5}, ...] */
    List<Map<String, Object>> getSalesTrend(int days);

    /** 品类销售占比 [{"name":"果茶","value":35}, ...] */
    List<Map<String, Object>> getCategoryPie();

    /** 品牌销售对比 [{"name":"喜茶","value":12000}, ...] */
    List<Map<String, Object>> getBrandBar();

    /** 热销TOP10 [{"name":"声声乌龙","value":256}, ...] */
    List<Map<String, Object>> getTop10();

    /** 用户偏好分布 [{"name":"果香","value":45}, ...] */
    List<Map<String, Object>> getTasteDist();

    /** 时段销售 [{"hour":9,"day":1,"value":23}, ...] */
    List<Map<String, Object>> getHourHeatmap();

    /** 用户口味雷达图数据 */
    Map<String, Object> getUserTasteRadar(int userId);
}
