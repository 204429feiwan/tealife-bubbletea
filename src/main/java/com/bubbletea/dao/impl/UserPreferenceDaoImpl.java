package com.bubbletea.dao.impl;

import com.bubbletea.dao.UserPreferenceDao;
import com.bubbletea.entity.UserPreference;
import com.bubbletea.util.DBUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class UserPreferenceDaoImpl implements UserPreferenceDao {

    @Override
    public List<UserPreference> findByUserId(int userId) {
        List<UserPreference> list = new ArrayList<>();
        String sql = "SELECT p.id, p.user_id, p.taste, p.sweetness, p.temperature, p.category_id, " +
                     "c.name AS category_name " +
                     "FROM tb_user_preference p " +
                     "LEFT JOIN tb_category c ON p.category_id = c.id " +
                     "WHERE p.user_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    UserPreference up = new UserPreference();
                    up.setId(rs.getInt("id"));
                    up.setUserId(rs.getInt("user_id"));
                    up.setTaste(rs.getString("taste"));
                    up.setSweetness(rs.getString("sweetness"));
                    up.setTemperature(rs.getString("temperature"));
                    up.setCategoryId(rs.getInt("category_id"));
                    up.setCategoryName(rs.getString("category_name"));
                    list.add(up);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    @Override
    public int save(UserPreference p) {
        String sql = "INSERT INTO tb_user_preference (user_id, taste, sweetness, temperature, category_id) " +
                     "VALUES (?, ?, ?, ?, ?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, p.getUserId());
            ps.setString(2, p.getTaste());
            ps.setString(3, p.getSweetness());
            ps.setString(4, p.getTemperature());
            if (p.getCategoryId() != null) {
                ps.setInt(5, p.getCategoryId());
            } else {
                ps.setNull(5, Types.INTEGER);
            }
            int rows = ps.executeUpdate();
            if (rows > 0) {
                try (ResultSet rs = ps.getGeneratedKeys()) {
                    if (rs.next()) return rs.getInt(1);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return -1;
    }

    @Override
    public int deleteByUserId(int userId) {
        String sql = "DELETE FROM tb_user_preference WHERE user_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            return ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }
}
