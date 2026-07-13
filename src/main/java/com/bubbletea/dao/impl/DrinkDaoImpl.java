package com.bubbletea.dao.impl;

import com.bubbletea.dao.DrinkDao;
import com.bubbletea.entity.Drink;
import com.bubbletea.util.DBUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class DrinkDaoImpl implements DrinkDao {

    /** 基础 SQL：联表查询品牌名和分类名 */
    private static final String BASE_SQL =
        "SELECT d.id, d.brand_id, d.category_id, d.name, d.price, d.image, d.description, d.sales, d.status, " +
        "b.name AS brand_name, c.name AS category_name " +
        "FROM tb_drink d " +
        "JOIN tb_brand b ON d.brand_id = b.id " +
        "JOIN tb_category c ON d.category_id = c.id ";

    @Override
    public List<Drink> findAll() {
        return queryList(BASE_SQL + "WHERE d.status = 1 ORDER BY d.sales DESC");
    }

    @Override
    public List<Drink> findByBrand(int brandId) {
        return queryList(BASE_SQL + "WHERE d.status = 1 AND d.brand_id = ? ORDER BY d.sales DESC", brandId);
    }

    @Override
    public List<Drink> findByCategory(int categoryId) {
        return queryList(BASE_SQL + "WHERE d.status = 1 AND d.category_id = ? ORDER BY d.sales DESC", categoryId);
    }

    @Override
    public Drink findById(int id) {
        return queryOne(BASE_SQL + "WHERE d.id = ?", id);
    }

    @Override
    public List<Drink> findByIds(List<Integer> ids) {
        if (ids == null || ids.isEmpty()) return new ArrayList<>();
        StringBuilder sb = new StringBuilder("(");
        for (int i = 0; i < ids.size(); i++) {
            if (i > 0) sb.append(",");
            sb.append("?");
        }
        sb.append(")");
        return queryList(BASE_SQL + "WHERE d.id IN " + sb.toString() + " ORDER BY d.sales DESC",
                ids.toArray());
    }

    @Override
    public List<Drink> searchByName(String keyword) {
        return queryList(BASE_SQL + "WHERE d.status = 1 AND d.name LIKE ? ORDER BY d.sales DESC LIMIT 8",
                "%" + keyword + "%");
    }

    @Override
    public int insert(Drink d) {
        String sql = "INSERT INTO tb_drink (brand_id,category_id,name,price,image,description,sales,status) VALUES (?,?,?,?,?,?,?,?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, d.getBrandId()); ps.setInt(2, d.getCategoryId());
            ps.setString(3, d.getName()); ps.setBigDecimal(4, d.getPrice());
            ps.setString(5, d.getImage()); ps.setString(6, d.getDescription());
            ps.setInt(7, d.getSales() != null ? d.getSales() : 0);
            ps.setInt(8, d.getStatus() != null ? d.getStatus() : 1);
            ps.executeUpdate();
            try (ResultSet rs = ps.getGeneratedKeys()) { if (rs.next()) return rs.getInt(1); }
        } catch (SQLException e) { e.printStackTrace(); }
        return -1;
    }

    @Override
    public int update(Drink d) {
        String sql = "UPDATE tb_drink SET brand_id=?,category_id=?,name=?,price=?,image=?,description=?,sales=?,status=? WHERE id=?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, d.getBrandId()); ps.setInt(2, d.getCategoryId());
            ps.setString(3, d.getName()); ps.setBigDecimal(4, d.getPrice());
            ps.setString(5, d.getImage()); ps.setString(6, d.getDescription());
            ps.setInt(7, d.getSales() != null ? d.getSales() : 0);
            ps.setInt(8, d.getStatus() != null ? d.getStatus() : 1);
            ps.setInt(9, d.getId());
            return ps.executeUpdate();
        } catch (SQLException e) { e.printStackTrace(); }
        return 0;
    }

    @Override
    public int delete(int id) {
        String sql = "DELETE FROM tb_drink WHERE id=?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) { ps.setInt(1, id); return ps.executeUpdate(); }
        catch (SQLException e) { e.printStackTrace(); }
        return 0;
    }

    /* ---------- 内部辅助方法 ---------- */

    private List<Drink> queryList(String sql, Object... params) {
        List<Drink> list = new ArrayList<>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            for (int i = 0; i < params.length; i++) {
                ps.setObject(i + 1, params[i]);
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    private Drink queryOne(String sql, Object... params) {
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            for (int i = 0; i < params.length; i++) {
                ps.setObject(i + 1, params[i]);
            }
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    private Drink mapRow(ResultSet rs) throws SQLException {
        Drink d = new Drink();
        d.setId(rs.getInt("id"));
        d.setBrandId(rs.getInt("brand_id"));
        d.setCategoryId(rs.getInt("category_id"));
        d.setName(rs.getString("name"));
        d.setPrice(rs.getBigDecimal("price"));
        d.setImage(rs.getString("image"));
        d.setDescription(rs.getString("description"));
        d.setSales(rs.getInt("sales"));
        d.setStatus(rs.getInt("status"));
        d.setBrandName(rs.getString("brand_name"));
        d.setCategoryName(rs.getString("category_name"));
        return d;
    }
}
