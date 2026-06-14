<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.*, com.bookstore.entity.Book, com.bookstore.dao.BookDAO, com.bookstore.dao.CartDAO" %>
<%
    com.bookstore.entity.User user = (com.bookstore.entity.User) session.getAttribute("user");
    if (user == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    // Read cart from database
    CartDAO cartDAO = new CartDAO();
    Map<Integer, Integer> cart = cartDAO.getCartItems(user.getId());
    if (cart.isEmpty()) {
        response.sendRedirect(request.getContextPath() + "/cart.jsp");
        return;
    }

    // Get book details
    BookDAO bookDAO = new BookDAO();
    List<Book> cartBooks = new ArrayList<>();
    for(Map.Entry<Integer, Integer> entry : cart.entrySet()) {
        Book book = bookDAO.findById(entry.getKey());
        if(book != null) {
            cartBooks.add(book);
        }
    }

    // Calculate total
    double subtotal = 0;
    for(Book b : cartBooks) {
        subtotal += b.getPrice() * cart.get(b.getId());
    }
    double freight = subtotal > 99 ? 0 : 10;
    double total = subtotal + freight;

    String error = (String) request.getAttribute("error");
    if(error == null) error = "";
    
    // Generate CSRF Token
    if (session.getAttribute("csrf_token") == null) {
        session.setAttribute("csrf_token", java.util.UUID.randomUUID().toString().replace("-", ""));
    }
    String csrfToken = (String) session.getAttribute("csrf_token");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Checkout - Bookstore</title>
    <style>
        * { box-sizing: border-box; margin: 0; padding: 0; }
        body { font-family: Arial, sans-serif; background: #f5f5f5; padding: 20px; }
        .container { max-width: 900px; margin: 0 auto; }
        
        .header { background: #4CAF50; color: white; padding: 20px; border-radius: 8px 8px 0 0; }
        .header h2 { display: flex; align-items: center; gap: 10px; }
        
        .error-msg { background: #ffebee; color: #c62828; padding: 12px 20px; border-radius: 5px; margin-bottom: 15px; }
        
        .content { display: flex; gap: 20px; margin-top: 20px; }
        @media (max-width: 768px) { .content { flex-direction: column; } }
        
        .goods-section { flex: 2; background: white; border-radius: 8px; padding: 20px; }
        .goods-section h3 { border-bottom: 2px solid #4CAF50; padding-bottom: 10px; margin-bottom: 15px; color: #333; }
        
        .goods-item { display: flex; align-items: center; padding: 15px 0; border-bottom: 1px solid #eee; }
        .goods-item:last-child { border-bottom: none; }
        .goods-img { width: 60px; height: 80px; background: linear-gradient(135deg, #e8f5e9, #c8e6c9); border-radius: 5px; display: flex; align-items: center; justify-content: center; font-size: 24px; margin-right: 15px; flex-shrink: 0; }
        .goods-info { flex: 1; }
        .goods-title { font-size: 16px; font-weight: bold; color: #333; margin-bottom: 5px; }
        .goods-author { font-size: 13px; color: #666; margin-bottom: 3px; }
        .goods-category { display: inline-block; background: #e0e0e0; padding: 2px 8px; border-radius: 10px; font-size: 11px; }
        .goods-price { color: #f44336; font-size: 18px; font-weight: bold; margin-left: 15px; }
        .goods-qty { color: #666; font-size: 14px; margin-left: 10px; }
        
        .order-section { flex: 1; background: white; border-radius: 8px; padding: 20px; height: fit-content; }
        .order-section h3 { border-bottom: 2px solid #4CAF50; padding-bottom: 10px; margin-bottom: 15px; color: #333; }
        
        .info-row { display: flex; justify-content: space-between; padding: 10px 0; border-bottom: 1px solid #eee; }
        .info-row:last-of-type { border-bottom: none; }
        .info-label { color: #666; }
        .info-value { color: #333; font-weight: 500; }
        
        .price-row { display: flex; justify-content: space-between; padding: 12px 0; font-size: 15px; }
        .price-label { color: #666; }
        .price-value { color: #333; }
        .freight-free { color: #4CAF50; font-size: 12px; }
        
        .total-row { display: flex; justify-content: space-between; padding: 15px 0; border-top: 2px solid #4CAF50; margin-top: 10px; font-size: 20px; font-weight: bold; }
        .total-label { color: #333; }
        .total-price { color: #f44336; }
        
        .address-section { margin-top: 20px; }
        .address-section h3 { background: white; padding: 15px 20px; border-radius: 8px; margin-bottom: 2px; color: #333; }
        .form-group { background: white; padding: 15px 20px; border-radius: 0 0 8px 8px; }
        .form-group label { display: block; margin-bottom: 5px; color: #666; font-size: 14px; }
        .form-group input { width: 100%; padding: 10px; border: 1px solid #ddd; border-radius: 5px; font-size: 14px; }
        .form-group input:focus { outline: none; border-color: #4CAF50; }
        .form-row { display: flex; gap: 15px; }
        .form-row .form-group { flex: 1; }
        
        .btn-group { display: flex; gap: 15px; margin-top: 20px; }
        .btn { padding: 12px 25px; border-radius: 8px; text-decoration: none; text-align: center; font-size: 16px; font-weight: bold; cursor: pointer; border: none; }
        .btn-back { background: #e0e0e0; color: #333; }
        .btn-back:hover { background: #bdbdbd; }
        .btn-pay { background: #4CAF50; color: white; flex: 1; }
        .btn-pay:hover { background: #388e3c; }
        .btn-pay:disabled { background: #a5d6a7; cursor: not-allowed; }
        
        .security-tip { text-align: center; margin-top: 20px; color: #999; font-size: 12px; }
        .security-tip span { margin: 0 10px; }
    </style>
</head>
<body>
<div class="container">
    <div class="header">
        <h2>📋 Checkout</h2>
    </div>
    
    <% if(error != null && !error.isEmpty()) { %>
    <div class="error-msg">
        <strong>Note:</strong> <%= error %>
    </div>
    <% } %>
    
    <div class="content">
        <div class="goods-section">
            <h3>📚 Items</h3>
            <% for(Book b : cartBooks) { 
                int qty = cart.get(b.getId());
                double sub = b.getPrice() * qty;
            %>
            <div class="goods-item">
                <div class="goods-img">📖</div>
                <div class="goods-info">
                    <div class="goods-title"><%= b.getTitle() != null ? b.getTitle() : "Untitled" %></div>
                    <div class="goods-author">By: <%= b.getAuthor() != null ? b.getAuthor() : "Unknown" %></div>
                    <span class="goods-category"><%= b.getCategory() != null ? b.getCategory() : "Uncategorized" %></span>
                </div>
                <div class="goods-price">¥<%= String.format("%.2f", b.getPrice()) %></div>
                <div class="goods-qty">x<%= qty %></div>
            </div>
            <% } %>
        </div>
        
        <div class="order-section">
            <h3>💰 Order Info</h3>
            
            <div class="price-row">
                <span class="price-label">Subtotal</span>
                <span class="price-value">¥<%= String.format("%.2f", subtotal) %></span>
            </div>
            <div class="price-row">
                <span class="price-label">Shipping</span>
                <span class="price-value">
                    <% if(freight == 0) { %>
                        <span class="freight-free">Free over ¥99</span>
                    <% } else { %>
                        ¥<%= String.format("%.2f", freight) %>
                    <% } %>
                </span>
            </div>
            
            <div class="total-row">
                <span class="total-label">Total</span>
                <span class="total-price">¥<%= String.format("%.2f", total) %></span>
            </div>
            
            <div class="btn-group">
                <a href="${pageContext.request.contextPath}/cart.jsp" class="btn btn-back">Back to Cart</a>
            </div>
        </div>
    </div>

    <div class="address-section">
        <h3>📍 Shipping Info</h3>
        <form class="form-group" action="${pageContext.request.contextPath}/checkout" method="post">
            <input type="hidden" name="csrf_token" value="<%= csrfToken %>" />
            <div class="form-row">
                <div class="form-group">
                    <label for="name">Recipient Name</label>
                    <input type="text" id="name" name="name" placeholder="Enter recipient name" required>
                </div>
                <div class="form-group">
                    <label for="phone">Phone</label>
                    <input type="tel" id="phone" name="phone" placeholder="Enter phone number" required pattern="[0-9]{11}">
                </div>
            </div>
            <div class="form-group" style="margin-top: 15px;">
                <label for="address">Shipping Address</label>
                <input type="text" id="address" name="address" placeholder="Enter your full address" required>
            </div>
            
            <div class="btn-group">
                <a href="${pageContext.request.contextPath}/cart.jsp" class="btn btn-back">Back to Cart</a>
                <button type="submit" class="btn btn-pay" onclick="return confirm('Submit this order?')">Pay ¥<%= String.format("%.2f", total) %></button>
            </div>
        </form>
    </div>
    
    <div class="security-tip">
        <span>🔒 Secure Info</span>
        <span>|</span>
        <span>🚚 Fast Delivery</span>
        <span>|</span>
        <span>💳 Secure Payment</span>
    </div>
</div>
</body>
</html>
