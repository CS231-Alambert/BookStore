package com.bookstore.dao;

import com.bookstore.entity.User;
import com.bookstore.util.DBUtil;
import org.mindrot.jbcrypt.BCrypt;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;

public class UserDAO {
    private static final Logger LOGGER = Logger.getLogger(UserDAO.class.getName());
    
    /**
     * Register user (password stored with BCrypt hash)
     */
    public boolean register(User user) {
        String sql = "INSERT INTO users (username, password, role) VALUES (?, ?, 'user')";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, user.getUsername());
            // Hash password with BCrypt
            String hashedPassword = BCrypt.hashpw(user.getPassword(), BCrypt.gensalt());
            ps.setString(2, hashedPassword);
            boolean result = ps.executeUpdate() > 0;
            if (result) {
                LOGGER.info("[UserDAO.register] User registered: " + user.getUsername());
            }
            return result;
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "User registration failed: " + user.getUsername(), e);
            return false;
        }
    }
    
    /**
     * User login (verify BCrypt hash)
     */
    public User login(String username, String password) {
        String sql = "SELECT * FROM users WHERE username = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, username);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    String storedPassword = rs.getString("password");
                    // Verify password (supports legacy format)
                    if (isPasswordValid(password, storedPassword)) {
                        LOGGER.info("[UserDAO.login] User login OK: " + username);
                        return mapRow(rs);
                    } else {
                        LOGGER.warning("[UserDAO.login] Login failed (bad password): " + username);
                    }
                }
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Login exception: " + username, e);
        }
        return null;
    }
    
    /**
     * Verify password (BCrypt + legacy format)
     */
    private boolean isPasswordValid(String inputPassword, String storedPassword) {
        if (storedPassword == null || storedPassword.isEmpty()) {
            return false;
        }
        // Check if BCrypt format (starts with $2)
        if (storedPassword.startsWith("$2")) {
            return BCrypt.checkpw(inputPassword, storedPassword);
        }
        // Legacy plaintext support (migration only)
        return inputPassword.equals(storedPassword);
    }
    
    /**
     * Update user password
     */
    public boolean updatePassword(int userId, String newPassword) {
        String sql = "UPDATE users SET password = ? WHERE id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            String hashedPassword = BCrypt.hashpw(newPassword, BCrypt.gensalt());
            ps.setString(1, hashedPassword);
            ps.setInt(2, userId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Update password failed: userId=" + userId, e);
            return false;
        }
    }
    
    /**
     * Query all users with pagination
     */
    public List<User> findAllWithPage(int page, int pageSize) {
        List<User> list = new ArrayList<>();
        int offset = (page - 1) * pageSize;
        String sql = "SELECT * FROM users ORDER BY id LIMIT ? OFFSET ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, pageSize);
            ps.setInt(2, offset);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Paged user query failed", e);
        }
        return list;
    }
    
    /**
     * Get total user count
     */
    public int getUserCount() {
        String sql = "SELECT COUNT(*) FROM users";
        try (Connection conn = DBUtil.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            if (rs.next()) return rs.getInt(1);
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Get user count failed", e);
        }
        return 0;
    }
    
    /**
     * Reset user password (hashed default)
     */
    public boolean resetPassword(int userId) {
        String defaultPassword = "123456";
        String hashedPassword = BCrypt.hashpw(defaultPassword, BCrypt.gensalt());
        String sql = "UPDATE users SET password = ? WHERE id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, hashedPassword);
            ps.setInt(2, userId);
            boolean result = ps.executeUpdate() > 0;
            if (result) {
                LOGGER.info("[UserDAO.resetPassword] Password reset: userId=" + userId);
            }
            return result;
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Reset password failed: userId=" + userId, e);
            return false;
        }
    }
    
    /**
     * Delete user by ID
     */
    public boolean deleteById(int userId) {
        String sql = "DELETE FROM users WHERE id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Delete user failed: userId=" + userId, e);
            return false;
        }
    }
    
    /**
     * Admin add user (with role)
     */
    public boolean adminAddUser(User user) {
        String sql = "INSERT INTO users (username, password, role) VALUES (?, ?, ?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, user.getUsername());
            String hashedPassword = BCrypt.hashpw(user.getPassword(), BCrypt.gensalt());
            ps.setString(2, hashedPassword);
            ps.setString(3, user.getRole() != null ? user.getRole() : "user");
            boolean result = ps.executeUpdate() > 0;
            if (result) {
                LOGGER.info("[UserDAO.adminAddUser] Admin added user: " + user.getUsername());
            }
            return result;
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Admin add user failed: " + user.getUsername(), e);
            return false;
        }
    }

    /**
     * Check if username exists
     */
    public boolean existsByUsername(String username) {
        String sql = "SELECT COUNT(*) FROM users WHERE username = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, username);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt(1) > 0;
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Check username failed: " + username, e);
        }
        return false;
    }
    
    /**
     * Map ResultSet to User object
     */
    private User mapRow(ResultSet rs) throws SQLException {
        User u = new User();
        u.setId(rs.getInt("id"));
        u.setUsername(rs.getString("username"));
        u.setPassword(rs.getString("password"));
        u.setRole(rs.getString("role"));
        return u;
    }
    
    /**
     * Get default admin password hash (for init)
     */
    public static String getDefaultAdminPasswordHash() {
        return BCrypt.hashpw("admin123", BCrypt.gensalt());
    }
}
