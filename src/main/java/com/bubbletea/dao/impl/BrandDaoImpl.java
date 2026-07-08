package com.bubbletea.dao.impl;

import com.bubbletea.dao.BrandDao;
import com.bubbletea.entity.Brand;
import com.bubbletea.util.DBUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class BrandDaoImpl implements BrandDao {

    @Override
    public List<Brand> findAll() {
        List<Brand> list = new ArrayList<>();
        String sql = "SELECT id, name, logo, description FROM tb_brand ORDER BY id";
        try (Connection conn = DBUtil.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            while (rs.next()) {
                Brand b = new Brand();
                b.setId(rs.getInt("id"));
                b.setName(rs.getString("name"));
                b.setLogo(rs.getString("logo"));
                b.setDescription(rs.getString("description"));
                list.add(b);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    @Override
    public Brand findById(int id) {
        String sql = "SELECT id, name, logo, description FROM tb_brand WHERE id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Brand b = new Brand();
                    b.setId(rs.getInt("id"));
                    b.setName(rs.getString("name"));
                    b.setLogo(rs.getString("logo"));
                    b.setDescription(rs.getString("description"));
                    return b;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    @Override
    public int insert(Brand b) {
        String sql = "INSERT INTO tb_brand (name, logo, description) VALUES (?, ?, ?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, b.getName());
            ps.setString(2, b.getLogo());
            ps.setString(3, b.getDescription());
            ps.executeUpdate();
            try (ResultSet rs = ps.getGeneratedKeys()) { if (rs.next()) return rs.getInt(1); }
        } catch (SQLException e) { e.printStackTrace(); }
        return -1;
    }

    @Override
    public int update(Brand b) {
        String sql = "UPDATE tb_brand SET name=?, logo=?, description=? WHERE id=?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, b.getName());
            ps.setString(2, b.getLogo());
            ps.setString(3, b.getDescription());
            ps.setInt(4, b.getId());
            return ps.executeUpdate();
        } catch (SQLException e) { e.printStackTrace(); }
        return 0;
    }

    @Override
    public int delete(int id) {
        String sql = "DELETE FROM tb_brand WHERE id=?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate();
        } catch (SQLException e) { e.printStackTrace(); }
        return 0;
    }
}
