package com.bubbletea.dao.impl;

import com.bubbletea.dao.CartDao;
import com.bubbletea.entity.Cart;
import com.bubbletea.util.DBUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class CartDaoImpl implements CartDao {

    @Override
    public List<Cart> findByUserId(int userId) {
        List<Cart> list = new ArrayList<>();
        String sql = "SELECT c.id, c.user_id, c.drink_id, c.number, c.sweetness, c.temperature, c.remark, " +
                     "d.name AS drink_name, d.price AS drink_price, d.image AS drink_image " +
                     "FROM tb_cart c JOIN tb_drink d ON c.drink_id = d.id " +
                     "WHERE c.user_id = ? ORDER BY c.id DESC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    @Override
    public int add(Cart cart) {
        String sql = "INSERT INTO tb_cart (user_id, drink_id, number, sweetness, temperature, remark) " +
                     "VALUES (?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, cart.getUserId());
            ps.setInt(2, cart.getDrinkId());
            ps.setInt(3, cart.getNumber() != null ? cart.getNumber() : 1);
            ps.setString(4, cart.getSweetness());
            ps.setString(5, cart.getTemperature());
            ps.setString(6, cart.getRemark());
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
    public int updateNumber(int cartId, int number) {
        String sql = "UPDATE tb_cart SET number = ? WHERE id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, number);
            ps.setInt(2, cartId);
            return ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    @Override
    public int delete(int cartId) {
        String sql = "DELETE FROM tb_cart WHERE id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, cartId);
            return ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    @Override
    public int clear(int userId) {
        String sql = "DELETE FROM tb_cart WHERE user_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            return ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    private Cart mapRow(ResultSet rs) throws SQLException {
        Cart c = new Cart();
        c.setId(rs.getInt("id"));
        c.setUserId(rs.getInt("user_id"));
        c.setDrinkId(rs.getInt("drink_id"));
        c.setNumber(rs.getInt("number"));
        c.setSweetness(rs.getString("sweetness"));
        c.setTemperature(rs.getString("temperature"));
        c.setRemark(rs.getString("remark"));
        c.setDrinkName(rs.getString("drink_name"));
        c.setDrinkPrice(rs.getBigDecimal("drink_price"));
        c.setDrinkImage(rs.getString("drink_image"));
        return c;
    }
}
