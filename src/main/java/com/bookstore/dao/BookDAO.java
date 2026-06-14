package com.bookstore.dao;

import com.bookstore.entity.Book;
import com.bookstore.util.DBUtil;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;

public class BookDAO {
    private static final Logger LOGGER = Logger.getLogger(BookDAO.class.getName());
    
    public List<Book> findAll() {
        List<Book> list = new ArrayList<>();
        String sql = "SELECT * FROM books ORDER BY id";
        try (Connection conn = DBUtil.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            while (rs.next()) list.add(mapRow(rs));
            LOGGER.info("[BookDAO.findAll] Found " + list.size() + " book records");
        } catch (SQLException e) { 
            LOGGER.log(Level.SEVERE, "Query all books failed", e);
        }
        return list;
    }
    
    public Book findById(int id) {
        String sql = "SELECT * FROM books WHERE id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return mapRow(rs);
        } catch (SQLException e) { 
            LOGGER.log(Level.SEVERE, "Query book by ID failed: id=" + id, e);
            e.printStackTrace(); 
        }
        return null;
    }
    
    public boolean add(Book book) {
        String sql = "INSERT INTO books (title, author, price, category, description) VALUES (?,?,?,?,?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, book.getTitle());
            ps.setString(2, book.getAuthor());
            ps.setDouble(3, book.getPrice());
            ps.setString(4, book.getCategory());
            ps.setString(5, book.getDescription());
            boolean result = ps.executeUpdate() > 0;
            if (result) {
                LOGGER.info("[BookDAO.add] Book added: " + book.getTitle());
            }
            return result;
        } catch (SQLException e) { 
            LOGGER.log(Level.SEVERE, "Add book failed: " + book.getTitle(), e);
            return false; 
        }
    }
    
    public boolean update(Book book) {
        String sql = "UPDATE books SET title=?, author=?, price=?, category=?, description=? WHERE id=?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, book.getTitle());
            ps.setString(2, book.getAuthor());
            ps.setDouble(3, book.getPrice());
            ps.setString(4, book.getCategory());
            ps.setString(5, book.getDescription());
            ps.setInt(6, book.getId());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) { 
            LOGGER.log(Level.SEVERE, "Update book failed: id=" + book.getId(), e);
            return false; 
        }
    }
    
    public boolean delete(int id) {
        String sql = "DELETE FROM books WHERE id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) { 
            LOGGER.log(Level.SEVERE, "Delete book failed: id=" + id, e);
            return false; 
        }
    }
    
    public int getTotalCount() {
        String sql = "SELECT COUNT(*) FROM books";
        try (Connection conn = DBUtil.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            if (rs.next()) {
            int count = rs.getInt(1);
            LOGGER.info("[BookDAO.getTotalCount] Total books: " + count);
            return count;
            }
        } catch (SQLException e) { 
            LOGGER.log(Level.SEVERE, "Get total book count failed", e);
        }
        return 0;
    }
    
    public int getTotalCountByCategory(String category) {
        String sql = "SELECT COUNT(*) FROM books WHERE category = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, category);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
            int count = rs.getInt(1);
            LOGGER.info("[BookDAO.getTotalCountByCategory] Category[" + category + "] book count: " + count);
            return count;
            }
        } catch (SQLException e) { 
            LOGGER.log(Level.SEVERE, "Get category book count failed: category=" + category, e);
        }
        return 0;
    }
    
    public List<Book> findWithPage(int page, int pageSize) {
        List<Book> list = new ArrayList<>();
        int offset = (page - 1) * pageSize;
        LOGGER.info("[BookDAO.findWithPage] page=" + page + ", pageSize=" + pageSize + ", offset=" + offset);
        
        // Using PreparedStatement to prevent SQL injection
        String sql = "SELECT * FROM books ORDER BY id LIMIT ? OFFSET ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, pageSize);
            ps.setInt(2, offset);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
            LOGGER.info("[BookDAO.findWithPage] Found " + list.size() + " books");
        } catch (SQLException e) { 
            LOGGER.log(Level.SEVERE, "Paged book query failed: page=" + page + ", pageSize=" + pageSize, e);
        }
        return list;
    }
    
    public List<Book> findWithPageByCategory(String category, int page, int pageSize) {
        List<Book> list = new ArrayList<>();
        int offset = (page - 1) * pageSize;
        LOGGER.info("[BookDAO.findWithPageByCategory] category=" + category + ", page=" + page + ", pageSize=" + pageSize);
        
        // Using PreparedStatement to prevent SQL injection
        String sql = "SELECT * FROM books WHERE category = ? ORDER BY id LIMIT ? OFFSET ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, category);
            ps.setInt(2, pageSize);
            ps.setInt(3, offset);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
            LOGGER.info("[BookDAO.findWithPageByCategory] Found " + list.size() + " books");
        } catch (SQLException e) { 
            LOGGER.log(Level.SEVERE, "Category paged query failed: category=" + category, e);
        }
        return list;
    }
    
    public List<String> findAllCategories() {
        List<String> list = new ArrayList<>();
        String sql = "SELECT name FROM category ORDER BY sort_order";
        try (Connection conn = DBUtil.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            while (rs.next()) list.add(rs.getString("name"));
            LOGGER.info("[BookDAO.findAllCategories] Found " + list.size() + " categories");
        } catch (SQLException e) { 
            LOGGER.log(Level.SEVERE, "Query all categories failed", e);
        }
        return list;
    }
    
    public int getBookCount() { 
        return getTotalCount(); 
    }
    
    /**
     * Advanced search: multi-condition query
     * @param title (optional, fuzzy match)
     * @param author (optional, fuzzy match)
     * @param description (optional, fuzzy match)
     * @param category (optional, exact match)
     * @return matched book list
     */
    public List<Book> advancedSearch(String title, String author, String description, String category) {
        List<Book> list = new ArrayList<>();
        LOGGER.info("[BookDAO.advancedSearch] title=" + title + ", author=" + author + 
                   ", description=" + description + ", category=" + category);
        
        // Build dynamic SQL
        StringBuilder sqlBuilder = new StringBuilder("SELECT * FROM books WHERE 1=1");
        List<String> params = new ArrayList<>();
        
        if (title != null && !title.trim().isEmpty()) {
            sqlBuilder.append(" AND title LIKE ?");
            params.add("%" + title.trim() + "%");
        }
        if (author != null && !author.trim().isEmpty()) {
            sqlBuilder.append(" AND author LIKE ?");
            params.add("%" + author.trim() + "%");
        }
        if (description != null && !description.trim().isEmpty()) {
            sqlBuilder.append(" AND description LIKE ?");
            params.add("%" + description.trim() + "%");
        }
        if (category != null && !category.trim().isEmpty() && !"全部".equals(category)) {
            sqlBuilder.append(" AND category = ?");
            params.add(category.trim());
        }
        
        sqlBuilder.append(" ORDER BY id");
        
        String sql = sqlBuilder.toString();
        LOGGER.info("[BookDAO.advancedSearch] SQL: " + sql + ", params: " + params);
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            for (int i = 0; i < params.size(); i++) {
                ps.setString(i + 1, params.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
            LOGGER.info("[BookDAO.advancedSearch] Found " + list.size() + " records");
        } catch (SQLException e) { 
            LOGGER.log(Level.SEVERE, "Advanced search failed", e);
        }
        return list;
    }
    
    private Book mapRow(ResultSet rs) throws SQLException {
        Book b = new Book();
        b.setId(rs.getInt("id"));
        b.setTitle(rs.getString("title"));
        b.setAuthor(rs.getString("author"));
        b.setPrice(rs.getDouble("price"));
        b.setCategory(rs.getString("category"));
        b.setDescription(rs.getString("description"));
        return b;
    }
}