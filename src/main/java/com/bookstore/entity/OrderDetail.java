package com.bookstore.entity;

import java.sql.Timestamp;
import java.util.List;

/**
 * Order detail value object containing order info and item list
 */
public class OrderDetail {
    private Order order;
    private List<OrderItemVO> items;
    
    public OrderDetail() {}
    
    public OrderDetail(Order order, List<OrderItemVO> items) {
        this.order = order;
        this.items = items;
    }
    
    public Order getOrder() { return order; }
    public void setOrder(Order order) { this.order = order; }
    public List<OrderItemVO> getItems() { return items; }
    public void setItems(List<OrderItemVO> items) { this.items = items; }
    
    public static class OrderItemVO {
        private int bookId;
        private String bookTitle;
        private String bookAuthor;
        private int quantity;
        private double price;
        private double subtotal;
        
        public OrderItemVO() {}
        
        public OrderItemVO(int bookId, String bookTitle, String bookAuthor, int quantity, double price) {
            this.bookId = bookId;
            this.bookTitle = bookTitle;
            this.bookAuthor = bookAuthor;
            this.quantity = quantity;
            this.price = price;
            this.subtotal = price * quantity;
        }
        
        public int getBookId() { return bookId; }
        public void setBookId(int bookId) { this.bookId = bookId; }
        public String getBookTitle() { return bookTitle; }
        public void setBookTitle(String bookTitle) { this.bookTitle = bookTitle; }
        public String getBookAuthor() { return bookAuthor; }
        public void setBookAuthor(String bookAuthor) { this.bookAuthor = bookAuthor; }
        public int getQuantity() { return quantity; }
        public void setQuantity(int quantity) { this.quantity = quantity; }
        public double getPrice() { return price; }
        public void setPrice(double price) { this.price = price; }
        public double getSubtotal() { return subtotal; }
        public void setSubtotal(double subtotal) { this.subtotal = subtotal; }
    }
}
