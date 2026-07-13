package com.bubbletea.dao.impl;

import com.bubbletea.dao.FavoriteDao;
import com.bubbletea.entity.Favorite;
import com.bubbletea.util.DBUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class FavoriteDaoImpl implements FavoriteDao {

    @Override
    public int insert(Favorite fav) {
        String sql = "INSERT INTO tb_favorite (user_id, drink_id) VALUES (?,?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, fav.getUserId());
            ps.setInt(2, fav.getDrinkId());
            ps.executeUpdate();
            try (ResultSet rs = ps.getGeneratedKeys()) {
                if (rs.next()) return rs.getInt(1);
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return -1;
    }

    @Override
    public int delete(int userId, int drinkId) {
        String sql = "DELETE FROM tb_favorite WHERE user_id = ? AND drink_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setInt(2, drinkId);
            return ps.executeUpdate();
        } catch (SQLException e) { e.printStackTrace(); }
        return 0;
    }

    @Override
    public List<Favorite> findByUserId(int userId) {
        String sql = "SELECT f.*, d.name AS drink_name, d.image AS drink_image, d.price AS drink_price, " +
                     "d.sales, b.name AS brand_name " +
                     "FROM tb_favorite f " +
                     "JOIN tb_drink d ON f.drink_id = d.id " +
                     "JOIN tb_brand b ON d.brand_id = b.id " +
                     "WHERE f.user_id = ? ORDER BY f.create_time DESC";
        List<Favorite> list = new ArrayList<>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Favorite f = new Favorite();
                    f.setId(rs.getInt("id"));
                    f.setUserId(rs.getInt("user_id"));
                    f.setDrinkId(rs.getInt("drink_id"));
                    f.setCreateTime(rs.getTimestamp("create_time"));
                    f.setDrinkName(rs.getString("drink_name"));
                    f.setDrinkImage(rs.getString("drink_image"));
                    f.setDrinkPrice(rs.getBigDecimal("drink_price"));
                    f.setBrandName(rs.getString("brand_name"));
                    f.setSales(rs.getInt("sales"));
                    list.add(f);
                }
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return list;
    }

    @Override
    public boolean isFavorited(int userId, int drinkId) {
        String sql = "SELECT COUNT(*) FROM tb_favorite WHERE user_id = ? AND drink_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setInt(2, drinkId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt(1) > 0;
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return false;
    }

    @Override
    public int countByDrinkId(int drinkId) {
        String sql = "SELECT COUNT(*) FROM tb_favorite WHERE drink_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, drinkId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt(1);
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return 0;
    }
}
