package com.bookstore.dao;

import com.bookstore.util.DBUtil;
import java.sql.*;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.logging.Level;
import java.util.logging.Logger;

/**
 * Data access object for cart_items table.
 * Replaces the Session-based cart with database-persisted storage.
 * Uses H2 MySQL compatibility mode (supports ON DUPLICATE KEY UPDATE).
 */
public class CartDAO {
    private static final Logger LOGGER = Logger.getLogger(CartDAO.class.getName());

    /**
     * Add item to cart. If (user_id, book_id) already exists, increment quantity.
     */
    public boolean addItem(int userId, int bookId, int quantity) {
        String sql = "INSERT INTO cart_items (user_id, book_id, quantity) VALUES (?, ?, ?) " +
                     "ON DUPLICATE KEY UPDATE quantity = quantity + ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setInt(2, bookId);
            ps.setInt(3, quantity);
            ps.setInt(4, quantity);
            boolean result = ps.executeUpdate() > 0;
            if (result) {
                LOGGER.info("[CartDAO.addItem] userId=" + userId + ", bookId=" + bookId + ", qty=" + quantity);
            }
            return result;
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Add cart item failed: userId=" + userId + ", bookId=" + bookId, e);
            return false;
        }
    }

    /**
     * Remove a single item from cart.
     */
    public boolean removeItem(int userId, int bookId) {
        String sql = "DELETE FROM cart_items WHERE user_id = ? AND book_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setInt(2, bookId);
            ps.executeUpdate();
            LOGGER.info("[CartDAO.removeItem] userId=" + userId + ", bookId=" + bookId);
            return true;
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Remove cart item failed: userId=" + userId + ", bookId=" + bookId, e);
            return false;
        }
    }

    /**
     * Update quantity for an existing cart item.
     */
    public boolean updateQuantity(int userId, int bookId, int quantity) {
        String sql = "UPDATE cart_items SET quantity = ? WHERE user_id = ? AND book_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, quantity);
            ps.setInt(2, userId);
            ps.setInt(3, bookId);
            ps.executeUpdate();
            LOGGER.info("[CartDAO.updateQuantity] userId=" + userId + ", bookId=" + bookId + ", qty=" + quantity);
            return true;
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Update cart quantity failed: userId=" + userId, e);
            return false;
        }
    }

    /**
     * Clear all items from user's cart.
     */
    public boolean clearCart(int userId) {
        String sql = "DELETE FROM cart_items WHERE user_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            int deleted = ps.executeUpdate();
            LOGGER.info("[CartDAO.clearCart] userId=" + userId + ", deleted=" + deleted + " items");
            return true;
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Clear cart failed: userId=" + userId, e);
            return false;
        }
    }

    /**
     * Get cart contents for a user.
     * Returns Map<bookId, quantity> for backward compatibility with existing code.
     */
    public Map<Integer, Integer> getCartItems(int userId) {
        Map<Integer, Integer> cart = new LinkedHashMap<>();
        String sql = "SELECT book_id, quantity FROM cart_items WHERE user_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    cart.put(rs.getInt("book_id"), rs.getInt("quantity"));
                }
            }
            LOGGER.info("[CartDAO.getCartItems] userId=" + userId + ", items=" + cart.size());
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Get cart items failed: userId=" + userId, e);
        }
        return cart;
    }

    /**
     * Get the number of distinct items in user's cart.
     */
    public int getItemCount(int userId) {
        String sql = "SELECT COUNT(*) FROM cart_items WHERE user_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt(1);
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Get cart item count failed: userId=" + userId, e);
        }
        return 0;
    }

    /**
     * Merge an anonymous session-based cart into the database cart.
     * Called when a user logs in after adding items to the session cart.
     */
    public void mergeAnonymousCart(int userId, Map<Integer, Integer> anonymousCart) {
        if (anonymousCart == null || anonymousCart.isEmpty()) return;
        LOGGER.info("[CartDAO.mergeAnonymousCart] Merging " + anonymousCart.size()
                    + " anonymous items for userId=" + userId);
        for (Map.Entry<Integer, Integer> entry : anonymousCart.entrySet()) {
            addItem(userId, entry.getKey(), entry.getValue());
        }
    }
}
