package com.bookstore.dao;

import com.bookstore.entity.Order;
import com.bookstore.entity.OrderDetail;
import com.bookstore.entity.OrderDetail.OrderItemVO;
import com.bookstore.entity.OrderItem;
import com.bookstore.util.DBUtil;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;

public class OrderDAO {
    private static final Logger LOGGER = Logger.getLogger(OrderDAO.class.getName());
    
    public int saveOrder(Order order) {
        String sql = "INSERT INTO orders (order_no, user_id, total_amount, status, address, phone) VALUES (?,?,?,?,?,?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, order.getOrderNo());
            ps.setInt(2, order.getUserId());
            ps.setDouble(3, order.getTotalAmount());
            ps.setInt(4, order.getStatus());
            ps.setString(5, order.getAddress());
            ps.setString(6, order.getPhone());
            ps.executeUpdate();
            try (ResultSet rs = ps.getGeneratedKeys()) {
                if (rs.next()) {
                    int orderId = rs.getInt(1);
                    LOGGER.info("[OrderDAO.saveOrder] Order saved: orderId=" + orderId + ", orderNo=" + order.getOrderNo());
                    return orderId;
                }
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Save order failed: " + order.getOrderNo(), e);
        }
        return -1;
    }

    /**
     * Save order and all its items in a SINGLE database transaction.
     * If any step fails, everything is rolled back — no orphan orders.
     */
    public int saveOrderWithItems(Order order, List<OrderItem> items) {
        Connection conn = null;
        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);

            // 1. Insert the order
            String orderSql = "INSERT INTO orders (order_no, user_id, total_amount, status, address, phone) VALUES (?,?,?,?,?,?)";
            int orderId;
            try (PreparedStatement ps = conn.prepareStatement(orderSql, Statement.RETURN_GENERATED_KEYS)) {
                ps.setString(1, order.getOrderNo());
                ps.setInt(2, order.getUserId());
                ps.setDouble(3, order.getTotalAmount());
                ps.setInt(4, order.getStatus());
                ps.setString(5, order.getAddress());
                ps.setString(6, order.getPhone());
                ps.executeUpdate();
                try (ResultSet rs = ps.getGeneratedKeys()) {
                    if (!rs.next()) {
                        conn.rollback();
                        LOGGER.severe("[OrderDAO.saveOrderWithItems] Failed to get generated order ID, rolled back");
                        return -1;
                    }
                    orderId = rs.getInt(1);
                }
            }

            // 2. Insert all order items
            String itemSql = "INSERT INTO order_items (order_id, book_id, quantity, price) VALUES (?,?,?,?)";
            try (PreparedStatement ps = conn.prepareStatement(itemSql)) {
                for (OrderItem item : items) {
                    ps.setInt(1, orderId);
                    ps.setInt(2, item.getBookId());
                    ps.setInt(3, item.getQuantity());
                    ps.setDouble(4, item.getPrice());
                    ps.executeUpdate();
                }
            }

            // 3. Commit — all or nothing
            conn.commit();
            LOGGER.info("[OrderDAO.saveOrderWithItems] Order saved with " + items.size()
                        + " items: orderId=" + orderId + ", orderNo=" + order.getOrderNo());
            return orderId;

        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Save order with items failed, rolling back: " + order.getOrderNo(), e);
            if (conn != null) {
                try { conn.rollback(); } catch (SQLException ex) {
                    LOGGER.log(Level.SEVERE, "Rollback failed", ex);
                }
            }
            return -1;
        } finally {
            if (conn != null) {
                try {
                    conn.setAutoCommit(true);
                    conn.close();
                } catch (SQLException e) {
                    LOGGER.log(Level.SEVERE, "Error closing connection after saveOrderWithItems", e);
                }
            }
        }
    }
    
    public boolean saveOrderItem(OrderItem item) {
        String sql = "INSERT INTO order_items (order_id, book_id, quantity, price) VALUES (?,?,?,?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, item.getOrderId());
            ps.setInt(2, item.getBookId());
            ps.setInt(3, item.getQuantity());
            ps.setDouble(4, item.getPrice());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Save order item failed: orderId=" + item.getOrderId() + ", bookId=" + item.getBookId(), e);
            return false;
        }
    }
    
    public boolean saveOrderItems(List<OrderItem> items) {
        for (OrderItem item : items) {
            if (!saveOrderItem(item)) return false;
        }
        return true;
    }
    
    public List<Order> findAllWithPage(int page, int pageSize) {
        List<Order> list = new ArrayList<>();
        int offset = (page - 1) * pageSize;
        String sql = "SELECT * FROM orders ORDER BY create_time DESC LIMIT ? OFFSET ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, pageSize);
            ps.setInt(2, offset);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Paged order query failed", e);
        }
        return list;
    }
    
    public List<Order> findByStatusWithPage(int status, int page, int pageSize) {
        List<Order> list = new ArrayList<>();
        int offset = (page - 1) * pageSize;
        String sql = "SELECT * FROM orders WHERE status = ? ORDER BY create_time DESC LIMIT ? OFFSET ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, status);
            ps.setInt(2, pageSize);
            ps.setInt(3, offset);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Query orders by status failed: status=" + status, e);
        }
        return list;
    }
    
    public List<Order> findByOrderNoWithPage(String orderNo, int page, int pageSize) {
        List<Order> list = new ArrayList<>();
        int offset = (page - 1) * pageSize;
        String sql = "SELECT * FROM orders WHERE order_no LIKE ? ORDER BY create_time DESC LIMIT ? OFFSET ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, "%" + orderNo + "%");
            ps.setInt(2, pageSize);
            ps.setInt(3, offset);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Query orders by orderNo failed: orderNo=" + orderNo, e);
        }
        return list;
    }
    
    public int getTotalCount() {
        String sql = "SELECT COUNT(*) FROM orders";
        try (Connection conn = DBUtil.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            if (rs.next()) return rs.getInt(1);
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Get order count failed", e);
        }
        return 0;
    }
    
    public int getTotalCountByStatus(int status) {
        String sql = "SELECT COUNT(*) FROM orders WHERE status = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, status);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt(1);
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Get order count by status failed: status=" + status, e);
        }
        return 0;
    }
    
    public int getTotalCountByOrderNo(String orderNo) {
        String sql = "SELECT COUNT(*) FROM orders WHERE order_no LIKE ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, "%" + orderNo + "%");
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt(1);
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Get order count by orderNo failed: orderNo=" + orderNo, e);
        }
        return 0;
    }
    
    public boolean updateStatus(int orderId, int status) {
        String sql = "UPDATE orders SET status = ? WHERE id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, status);
            ps.setInt(2, orderId);
            boolean result = ps.executeUpdate() > 0;
            if (result) {
                LOGGER.info("[OrderDAO.updateStatus] Order status updated: orderId=" + orderId + ", status=" + status);
            }
            return result;
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Update order status failed: orderId=" + orderId, e);
            return false;
        }
    }
    
    public boolean deleteOrder(int orderId) {
        Connection conn = null;
        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);

            // 1. Delete order items first
            String delItems = "DELETE FROM order_items WHERE order_id = ?";
            try (PreparedStatement psItems = conn.prepareStatement(delItems)) {
                psItems.setInt(1, orderId);
                psItems.executeUpdate();
            }

            // 2. Delete the order
            String delOrder = "DELETE FROM orders WHERE id = ?";
            try (PreparedStatement psOrder = conn.prepareStatement(delOrder)) {
                psOrder.setInt(1, orderId);
                int affected = psOrder.executeUpdate();
                if (affected == 0) {
                    conn.rollback();
                    LOGGER.warning("[OrderDAO.deleteOrder] Order not found for deletion: orderId=" + orderId);
                    return false;
                }
            }

            conn.commit();
            LOGGER.info("[OrderDAO.deleteOrder] Order deleted: orderId=" + orderId);
            return true;

        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Delete order failed: orderId=" + orderId, e);
            if (conn != null) {
                try { conn.rollback(); } catch (SQLException ex) {
                    LOGGER.log(Level.SEVERE, "Rollback failed during delete", ex);
                }
            }
            return false;
        } finally {
            if (conn != null) {
                try {
                    conn.setAutoCommit(true);
                    conn.close();
                } catch (SQLException e) {
                    LOGGER.log(Level.SEVERE, "Error closing connection after deleteOrder", e);
                }
            }
        }
    }
    
    public Order findById(int id) {
        String sql = "SELECT * FROM orders WHERE id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Query order by ID failed: id=" + id, e);
        }
        return null;
    }
    
    public List<OrderItem> findOrderItemsByOrderId(int orderId) {
        List<OrderItem> list = new ArrayList<>();
        String sql = "SELECT * FROM order_items WHERE order_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, orderId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    OrderItem item = new OrderItem();
                    item.setId(rs.getInt("id"));
                    item.setOrderId(rs.getInt("order_id"));
                    item.setBookId(rs.getInt("book_id"));
                    item.setQuantity(rs.getInt("quantity"));
                    item.setPrice(rs.getDouble("price"));
                    list.add(item);
                }
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Query order items failed: orderId=" + orderId, e);
        }
        return list;
    }
    
    public List<Order> findByUserId(int userId) {
        List<Order> list = new ArrayList<>();
        String sql = "SELECT * FROM orders WHERE user_id = ? ORDER BY create_time DESC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Query user orders failed: userId=" + userId, e);
        }
        return list;
    }
    
    public List<OrderDetail> findOrderDetailsByUserId(int userId) {
        List<OrderDetail> details = new ArrayList<>();
        List<Order> orders = findByUserId(userId);
        for (Order order : orders) {
            List<OrderItemVO> items = findOrderItemsVO(order.getId());
            details.add(new OrderDetail(order, items));
        }
        return details;
    }
    
    public OrderDetail findOrderDetailById(int orderId) {
        Order order = findById(orderId);
        if (order == null) return null;
        List<OrderItemVO> items = findOrderItemsVO(orderId);
        return new OrderDetail(order, items);
    }
    
    private List<OrderItemVO> findOrderItemsVO(int orderId) {
        List<OrderItemVO> items = new ArrayList<>();
        String sql = "SELECT oi.*, b.title, b.author FROM order_items oi " +
                     "LEFT JOIN books b ON oi.book_id = b.id WHERE oi.order_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, orderId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    OrderItemVO item = new OrderItemVO(
                        rs.getInt("book_id"),
                        rs.getString("title") != null ? rs.getString("title") : "Deleted Book",
                        rs.getString("author") != null ? rs.getString("author") : "Unknown Author",
                        rs.getInt("quantity"),
                        rs.getDouble("price")
                    );
                    items.add(item);
                }
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Query order item details failed: orderId=" + orderId, e);
        }
        return items;
    }
    
    public double getTotalSales() {
        String sql = "SELECT SUM(total_amount) FROM orders WHERE status >= 1";
        try (Connection conn = DBUtil.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            if (rs.next()) return rs.getDouble(1);
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Get total sales failed", e);
        }
        return 0;
    }
    
    public int getPaidOrderCount() {
        String sql = "SELECT COUNT(*) FROM orders WHERE status >= 1";
        try (Connection conn = DBUtil.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            if (rs.next()) return rs.getInt(1);
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Get paid order count failed", e);
        }
        return 0;
    }
    
    public int getOrderCount() {
        return getTotalCount();
    }
    
    private Order mapRow(ResultSet rs) throws SQLException {
        Order o = new Order();
        o.setId(rs.getInt("id"));
        o.setOrderNo(rs.getString("order_no"));
        o.setUserId(rs.getInt("user_id"));
        o.setTotalAmount(rs.getDouble("total_amount"));
        o.setStatus(rs.getInt("status"));
        o.setCreateTime(rs.getTimestamp("create_time"));
        o.setAddress(rs.getString("address"));
        o.setPhone(rs.getString("phone"));
        return o;
    }
}
