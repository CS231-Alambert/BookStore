package com.bookstore.dao;

import com.bookstore.entity.Category;
import com.bookstore.util.DBUtil;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;

public class CategoryDAO {
    private static final Logger LOGGER = Logger.getLogger(CategoryDAO.class.getName());
    
    public List<Category> findAll() {
        List<Category> list = new ArrayList<>();
        String sql = "SELECT * FROM category ORDER BY sort_order, id";
        try (Connection conn = DBUtil.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            while (rs.next()) list.add(mapRow(rs));
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Query all categories failed", e);
        }
        return list;
    }
    
    public List<Category> findWithPage(int page, int pageSize) {
        List<Category> list = new ArrayList<>();
        int offset = (page - 1) * pageSize;
        String sql = "SELECT * FROM category ORDER BY sort_order, id LIMIT ? OFFSET ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, pageSize);
            ps.setInt(2, offset);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Paged category query failed", e);
        }
        return list;
    }
    
    public int getTotalCount() {
        String sql = "SELECT COUNT(*) FROM category";
        try (Connection conn = DBUtil.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            if (rs.next()) return rs.getInt(1);
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Get category count failed", e);
        }
        return 0;
    }
    
    public Category findById(int id) {
        String sql = "SELECT * FROM category WHERE id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Query category by ID failed: id=" + id, e);
        }
        return null;
    }
    
    public boolean add(Category c) {
        String sql = "INSERT INTO category (name, sort_order) VALUES (?, ?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, c.getName());
            ps.setInt(2, c.getSortOrder());
            boolean result = ps.executeUpdate() > 0;
            if (result) {
                LOGGER.info("[CategoryDAO.add] Category added: " + c.getName());
            }
            return result;
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Add category failed: " + c.getName(), e);
            return false;
        }
    }
    
    public boolean update(Category c) {
        String sql = "UPDATE category SET name = ?, sort_order = ? WHERE id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, c.getName());
            ps.setInt(2, c.getSortOrder());
            ps.setInt(3, c.getId());
            boolean result = ps.executeUpdate() > 0;
            if (result) {
                LOGGER.info("[CategoryDAO.update] Category updated: id=" + c.getId());
            }
            return result;
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Update category failed: id=" + c.getId(), e);
            return false;
        }
    }
    
    public boolean delete(int id) {
        String sql = "DELETE FROM category WHERE id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            boolean result = ps.executeUpdate() > 0;
            if (result) {
                LOGGER.info("[CategoryDAO.delete] Category deleted: id=" + id);
            }
            return result;
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Delete category failed: id=" + id, e);
            return false;
        }
    }
    
    private Category mapRow(ResultSet rs) throws SQLException {
        Category c = new Category();
        c.setId(rs.getInt("id"));
        c.setName(rs.getString("name"));
        c.setSortOrder(rs.getInt("sort_order"));
        return c;
    }
}
