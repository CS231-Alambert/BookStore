<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.*, com.bookstore.entity.Book, com.bookstore.dao.BookDAO, com.bookstore.dao.CartDAO" %>
<%
    // Require login for cart
    com.bookstore.entity.User user = (com.bookstore.entity.User) session.getAttribute("user");
    if (user == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp?redirect=cart");
        return;
    }

    // Read cart from database
    CartDAO cartDAO = new CartDAO();
    Map<Integer, Integer> cart = cartDAO.getCartItems(user.getId());

    // Get book details in cart
    BookDAO bookDAO = new BookDAO();
    List<Book> cartBooks = new ArrayList<>();
    for(Map.Entry<Integer, Integer> entry : cart.entrySet()) {
        Book book = bookDAO.findById(entry.getKey());
        if(book != null) {
            cartBooks.add(book);
        }
    }

    double total=0;
    for(Book b : cartBooks) {
        total += b.getPrice() * cart.get(b.getId());
    }

    // Generate CSRF Token
    if (session.getAttribute("csrf_token") == null) {
        session.setAttribute("csrf_token", java.util.UUID.randomUUID().toString().replace("-", ""));
    }
    String csrfToken = (String) session.getAttribute("csrf_token");
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Shopping Cart - Hanlin Bookstore</title>
    <link href="https://fonts.googleapis.com/css2?family=Noto+Serif+SC:wght@400;600;700&family=Noto+Sans+SC:wght@300;400;500;700&display=swap" rel="stylesheet">
    <style>
        * { box-sizing: border-box; margin: 0; padding: 0; }
        
        :root {
            --primary: #8B4513;
            --primary-light: #A0522D;
            --secondary: #D4A574;
            --accent: #C41E3A;
            --bg-cream: #FDF5E6;
            --bg-warm: #FAF0E6;
            --text-dark: #3E2723;
            --text-muted: #6D4C41;
            --gold: #DAA520;
            --success: #2E7D32;
            --shadow: 0 4px 20px rgba(139, 69, 19, 0.12);
            --shadow-hover: 0 12px 40px rgba(139, 69, 19, 0.2);
        }
        
        body {
            font-family: 'Noto Sans SC', sans-serif;
            background: linear-gradient(135deg, var(--bg-cream) 0%, var(--bg-warm) 100%);
            min-height: 100vh;
            color: var(--text-dark);
        }
        
        .navbar {
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-light) 100%);
            padding: 0 5%;
            position: sticky;
            top: 0;
            z-index: 1000;
            box-shadow: var(--shadow);
        }
        
        .nav-content {
            max-width: 1400px;
            margin: 0 auto;
            display: flex;
            align-items: center;
            justify-content: space-between;
            height: 70px;
        }
        
        .logo {
            display: flex;
            align-items: center;
            gap: 12px;
            text-decoration: none;
            color: white;
        }
        
        .logo-icon {
            width: 45px;
            height: 45px;
            background: rgba(255,255,255,0.2);
            border-radius: 10px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 24px;
        }
        
        .logo-text {
            font-family: 'Noto Serif SC', serif;
            font-size: 24px;
            font-weight: 700;
            letter-spacing: 2px;
        }
        
        .nav-links {
            display: flex;
            align-items: center;
            gap: 30px;
        }
        
        .nav-links a {
            color: rgba(255,255,255,0.9);
            text-decoration: none;
            font-size: 15px;
            transition: all 0.3s;
            padding: 8px 0;
            position: relative;
        }
        
        .nav-links a:hover { color: white; }
        
        .nav-links a::after {
            content: '';
            position: absolute;
            bottom: 0;
            left: 0;
            width: 0;
            height: 2px;
            background: var(--gold);
            transition: width 0.3s;
        }
        
        .nav-links a:hover::after { width: 100%; }
        
        .nav-actions {
            display: flex;
            align-items: center;
            gap: 15px;
        }
        
        .nav-btn {
            padding: 8px 20px;
            border-radius: 25px;
            text-decoration: none;
            font-size: 14px;
            transition: all 0.3s;
        }
        
        .nav-btn-outline {
            border: 2px solid rgba(255,255,255,0.5);
            color: white;
        }
        
        .nav-btn-outline:hover {
            background: white;
            color: var(--primary);
        }
        
        .user-greeting {
            color: rgba(255,255,255,0.9);
            font-size: 14px;
        }
        
        .page-header {
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-light) 100%);
            padding: 40px 5%;
            text-align: center;
            color: white;
        }
        
        .page-title {
            font-family: 'Noto Serif SC', serif;
            font-size: 36px;
            margin-bottom: 10px;
        }
        
        .page-subtitle {
            opacity: 0.9;
            font-size: 16px;
        }
        
        .main-container {
            max-width: 1200px;
            margin: 0 auto;
            padding: 40px 5%;
        }
        
        .cart-content {
            display: grid;
            grid-template-columns: 1fr 380px;
            gap: 30px;
        }
        
        .cart-list {
            background: white;
            border-radius: 20px;
            padding: 30px;
            box-shadow: var(--shadow);
        }
        
        .cart-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding-bottom: 20px;
            border-bottom: 2px solid var(--bg-cream);
            margin-bottom: 20px;
        }
        
        .cart-title {
            font-family: 'Noto Serif SC', serif;
            font-size: 22px;
            color: var(--text-dark);
            display: flex;
            align-items: center;
            gap: 10px;
        }
        
        .cart-count {
            background: var(--accent);
            color: white;
            padding: 3px 12px;
            border-radius: 12px;
            font-size: 13px;
        }
        
        .clear-cart-btn {
            background: transparent;
            border: none;
            color: var(--text-muted);
            font-size: 14px;
            cursor: pointer;
            display: flex;
            align-items: center;
            gap: 5px;
            transition: color 0.3s;
        }
        
        .clear-cart-btn:hover {
            color: var(--accent);
        }
        
        .cart-item {
            display: grid;
            grid-template-columns: 100px 1fr auto auto auto;
            gap: 20px;
            align-items: center;
            padding: 20px 0;
            border-bottom: 1px solid #eee;
            transition: all 0.3s;
        }
        
        .cart-item:last-child {
            border-bottom: none;
        }
        
        .cart-item:hover {
            background: var(--bg-cream);
            margin: 0 -20px;
            padding: 20px;
            border-radius: 12px;
        }
        
        .item-cover {
            width: 100px;
            height: 120px;
            background: linear-gradient(135deg, var(--bg-cream) 0%, var(--secondary) 100%);
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 50px;
        }
        
        .item-info {
            display: flex;
            flex-direction: column;
            gap: 5px;
        }
        
        .item-title {
            font-family: 'Noto Serif SC', serif;
            font-size: 16px;
            font-weight: 600;
            color: var(--text-dark);
            display: -webkit-box;
            -webkit-line-clamp: 2;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }
        
        .item-author {
            font-size: 13px;
            color: var(--text-muted);
        }
        
        .item-category {
            display: inline-block;
            background: var(--bg-cream);
            color: var(--primary);
            padding: 3px 10px;
            border-radius: 8px;
            font-size: 12px;
            width: fit-content;
        }
        
        .item-price {
            font-size: 20px;
            font-weight: 700;
            color: var(--accent);
            text-align: center;
            min-width: 80px;
        }
        
        .item-price span {
            font-size: 14px;
            font-weight: normal;
        }
        
        .quantity-selector {
            display: flex;
            align-items: center;
            background: var(--bg-cream);
            border-radius: 12px;
            padding: 5px;
            gap: 5px;
        }
        
        .qty-btn {
            width: 36px;
            height: 36px;
            border: none;
            border-radius: 10px;
            background: white;
            color: var(--text-dark);
            font-size: 18px;
            cursor: pointer;
            transition: all 0.3s;
            display: flex;
            align-items: center;
            justify-content: center;
            box-shadow: 0 2px 8px rgba(0,0,0,0.08);
        }
        
        .qty-btn:hover {
            background: var(--primary);
            color: white;
            transform: scale(1.05);
        }
        
        .qty-btn:active {
            transform: scale(0.95);
        }
        
        .qty-btn.minus:hover {
            background: var(--accent);
        }
        
        .qty-btn.plus:hover {
            background: var(--success);
        }
        
        .qty-input {
            width: 50px;
            height: 36px;
            border: none;
            background: white;
            border-radius: 8px;
            text-align: center;
            font-size: 16px;
            font-weight: 600;
            font-family: 'Noto Sans SC', sans-serif;
            color: var(--text-dark);
            box-shadow: inset 0 2px 4px rgba(0,0,0,0.05);
        }
        
        .qty-input:focus {
            outline: none;
            box-shadow: 0 0 0 2px var(--primary);
        }
        
        .item-subtotal {
            font-size: 20px;
            font-weight: 700;
            color: var(--text-dark);
            text-align: right;
            min-width: 100px;
        }
        
        .item-subtotal span {
            font-size: 14px;
            font-weight: normal;
            color: var(--text-muted);
        }
        
        .item-remove {
            width: 40px;
            height: 40px;
            border: none;
            background: transparent;
            color: var(--text-muted);
            font-size: 20px;
            cursor: pointer;
            border-radius: 10px;
            transition: all 0.3s;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        
        .item-remove:hover {
            background: #ffebee;
            color: var(--accent);
        }
        
        .cart-sidebar {
            position: sticky;
            top: 100px;
        }
        
        .cart-summary {
            background: white;
            border-radius: 20px;
            padding: 30px;
            box-shadow: var(--shadow);
            margin-bottom: 20px;
        }
        
        .summary-title {
            font-family: 'Noto Serif SC', serif;
            font-size: 20px;
            color: var(--text-dark);
            margin-bottom: 25px;
            padding-bottom: 15px;
            border-bottom: 2px solid var(--bg-cream);
        }
        
        .summary-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 12px 0;
            font-size: 15px;
        }
        
        .summary-label {
            color: var(--text-muted);
        }
        
        .summary-value {
            color: var(--text-dark);
            font-weight: 500;
        }
        
        .summary-divider {
            height: 1px;
            background: #eee;
            margin: 15px 0;
        }
        
        .summary-total {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 15px 0;
            font-size: 18px;
        }
        
        .total-label {
            font-weight: 600;
            color: var(--text-dark);
        }
        
        .total-price {
            font-size: 28px;
            font-weight: 700;
            color: var(--accent);
        }
        
        .total-price span {
            font-size: 16px;
            font-weight: normal;
        }
        
        .freight-tip {
            background: linear-gradient(135deg, rgba(46, 125, 50, 0.1) 0%, rgba(46, 125, 50, 0.05) 100%);
            color: var(--success);
            padding: 10px 15px;
            border-radius: 10px;
            font-size: 13px;
            margin-top: 15px;
            display: flex;
            align-items: center;
            gap: 8px;
        }
        
        .freight-tip.hidden {
            display: none;
        }
        
        .checkout-btn {
            width: 100%;
            padding: 16px;
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-light) 100%);
            color: white;
            border: none;
            border-radius: 12px;
            font-size: 16px;
            font-weight: 600;
            font-family: 'Noto Sans SC', sans-serif;
            cursor: pointer;
            transition: all 0.3s;
            margin-top: 20px;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
        }
        
        .checkout-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 25px rgba(139, 69, 19, 0.3);
        }
        
        .checkout-btn:disabled {
            opacity: 0.6;
            cursor: not-allowed;
            transform: none;
        }
        
        .continue-shopping {
            display: block;
            width: 100%;
            padding: 14px;
            background: var(--bg-cream);
            color: var(--text-dark);
            border: none;
            border-radius: 12px;
            font-size: 15px;
            font-family: 'Noto Sans SC', sans-serif;
            text-align: center;
            text-decoration: none;
            cursor: pointer;
            transition: all 0.3s;
            margin-top: 12px;
        }
        
        .continue-shopping:hover {
            background: var(--secondary);
            color: white;
        }
        
        .empty-cart {
            text-align: center;
            padding: 80px 20px;
            background: white;
            border-radius: 20px;
            box-shadow: var(--shadow);
        }
        
        .empty-icon {
            font-size: 100px;
            margin-bottom: 25px;
        }
        
        .empty-title {
            font-family: 'Noto Serif SC', serif;
            font-size: 26px;
            color: var(--text-dark);
            margin-bottom: 12px;
        }
        
        .empty-text {
            color: var(--text-muted);
            margin-bottom: 30px;
            font-size: 15px;
        }
        
        .empty-btn {
            display: inline-block;
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-light) 100%);
            color: white;
            padding: 14px 35px;
            border-radius: 25px;
            text-decoration: none;
            font-weight: 500;
            transition: all 0.3s;
        }
        
        .empty-btn:hover {
            transform: translateY(-3px);
            box-shadow: 0 10px 30px rgba(139, 69, 19, 0.3);
        }
        
        .toast {
            position: fixed;
            bottom: 30px;
            right: 30px;
            background: white;
            padding: 15px 25px;
            border-radius: 12px;
            box-shadow: 0 10px 40px rgba(0,0,0,0.2);
            display: flex;
            align-items: center;
            gap: 12px;
            z-index: 9999;
            transform: translateX(150%);
            transition: transform 0.4s cubic-bezier(0.175, 0.885, 0.32, 1.275);
        }
        
        .toast.show { transform: translateX(0); }
        .toast-icon { font-size: 24px; }
        .toast-text { font-size: 14px; color: var(--text-dark); }
        
        @media (max-width: 900px) {
            .cart-content {
                grid-template-columns: 1fr;
            }
            
            .cart-sidebar {
                position: static;
            }
        }
        
        @media (max-width: 768px) {
            .nav-links { display: none; }
            .page-title { font-size: 28px; }
            
            .cart-item {
                grid-template-columns: 80px 1fr;
                grid-template-rows: auto auto;
                gap: 12px;
            }
            
            .item-cover {
                width: 80px;
                height: 100px;
                font-size: 40px;
            }
            
            .item-price {
                display: none;
            }
            
            .quantity-selector {
                justify-self: start;
            }
            
            .item-subtotal {
                text-align: left;
                grid-column: 2;
            }
            
            .item-remove {
                position: absolute;
                right: 0;
                top: 20px;
            }
            
            .cart-item {
                position: relative;
            }
        }
    </style>
</head>
<body>
    <nav class="navbar">
        <div class="nav-content">
            <a href="${pageContext.request.contextPath}/" class="logo">
                <div class="logo-icon">📚</div>
                <span class="logo-text">Hanlin Bookstore</span>
            </a>
            
            <div class="nav-links">
                <a href="${pageContext.request.contextPath}/">Home</a>
                <a href="${pageContext.request.contextPath}/books">Bookstore</a>
                <a href="${pageContext.request.contextPath}/cart.jsp" class="active">Cart</a>
                <a href="${pageContext.request.contextPath}/myorders">My Orders</a>
            </div>
            
            <div class="nav-actions">
                <% if (session.getAttribute("user") != null) { %>
                    <span class="user-greeting">📖 <%= ((com.bookstore.entity.User)session.getAttribute("user")).getUsername() %></span>
                    <a href="${pageContext.request.contextPath}/logout" class="nav-btn nav-btn-outline">Logout</a>
                <% } else { %>
                    <a href="${pageContext.request.contextPath}/login.jsp" class="nav-btn nav-btn-outline">Login</a>
                <% } %>
            </div>
        </div>
    </nav>
    
    <div class="page-header">
        <h1 class="page-title">🛒 My Cart</h1>
        <p class="page-subtitle">Pick your favorites and start reading</p>
    </div>
    
    <div class="main-container">
        <% if(cart.isEmpty()) { %>
        <div class="empty-cart">
            <div class="empty-icon">🛒</div>
            <h2 class="empty-title">Your cart is empty</h2>
            <p class="empty-text">Browse our collection and find your next great read</p>
            <a href="${pageContext.request.contextPath}/books" class="empty-btn">Browse Bookstore</a>
        </div>
        <% } else { %>
        
        <div class="cart-content">
            <div class="cart-list">
                <div class="cart-header">
                    <h2 class="cart-title">
                        📚 Items
                        <span class="cart-count"><%= cart.size() %> item(s)</span>
                    </h2>
                    <button class="clear-cart-btn" onclick="clearCart()">
                        🗑️ Clear Cart
                    </button>
                </div>
                
                <% 
                int itemIndex = 0;
                for(Book b : cartBooks) { 
                    int qty = cart.get(b.getId());
                    double subtotal = b.getPrice() * qty;
                %>
                <div class="cart-item" id="cart-item-<%= b.getId() %>">
                    <div class="item-cover">📖</div>
                    
                    <div class="item-info">
                        <div class="item-title"><%= b.getTitle() != null ? b.getTitle() : "Untitled" %></div>
                        <div class="item-author">📝 <%= b.getAuthor() != null ? b.getAuthor() : "Unknown" %></div>
                        <span class="item-category"><%= b.getCategory() != null ? b.getCategory() : "Uncategorized" %></span>
                    </div>
                    
                    <div class="item-price">
                        <span>¥</span><%= String.format("%.2f", b.getPrice()) %>
                    </div>
                    
                    <div class="quantity-selector">
                        <button class="qty-btn minus" onclick="updateQuantity(<%= b.getId() %>, -1, <%= b.getPrice() %>)">−</button>
                        <input type="number" class="qty-input" id="qty-<%= b.getId() %>" value="<%= qty %>" min="1" max="99" 
                               onchange="onQuantityChange(<%= b.getId() %>, <%= b.getPrice() %>)">
                        <button class="qty-btn plus" onclick="updateQuantity(<%= b.getId() %>, 1, <%= b.getPrice() %>)">+</button>
                    </div>
                    
                    <div class="item-subtotal">
                        <span>Subtotal </span>
                        ¥<span id="subtotal-<%= b.getId() %>"><%= String.format("%.2f", subtotal) %></span>
                    </div>
                    
                    <button class="item-remove" onclick="removeItem(<%= b.getId() %>)" title="Remove item">
                        🗑️
                    </button>
                </div>
                <% itemIndex++; } %>
            </div>
            
            <div class="cart-sidebar">
                <div class="cart-summary">
                    <h3 class="summary-title">💰 Order Summary</h3>
                    
                    <div class="summary-row">
                        <span class="summary-label">Subtotal</span>
                        <span class="summary-value" id="summary-subtotal">¥<%= String.format("%.2f", total) %></span>
                    </div>
                    
                    <div class="summary-row">
                        <span class="summary-label">Shipping</span>
                        <span class="summary-value" id="summary-freight">
                            <% if(total >= 99) { %>
                                <span style="color: var(--success);">Free</span>
                            <% } else { %>
                                ¥10.00
                            <% } %>
                        </span>
                    </div>
                    
                    <div class="summary-divider"></div>
                    
                    <div class="summary-total">
                        <span class="total-label">Total</span>
                        <span class="total-price">
                            <span>¥</span>
                            <span id="summary-total"><%= String.format("%.2f", total >= 99 ? total : total + 10) %></span>
                        </span>
                    </div>
                    
                    <div class="freight-tip <%= total >= 99 ? "" : "hidden" %>" id="freight-tip">
                        🎉 Free shipping on orders over ¥99
                    </div>
                    
                    <button class="checkout-btn" onclick="goCheckout()">
                        🛍️ Checkout
                    </button>
                    
                    <a href="${pageContext.request.contextPath}/books" class="continue-shopping">
                        ← Continue Shopping
                    </a>
                </div>
            </div>
        </div>
        
        <% } %>
    </div>
    
    <div class="toast" id="toast">
        <span class="toast-icon">✓</span>
        <span class="toast-text" id="toastText">Success</span>
    </div>
    
    <script>
        var csrfToken = '<%= csrfToken %>';
        
        function updateQuantity(bookId, delta, price) {
            var input = document.getElementById('qty-' + bookId);
            var newQty = parseInt(input.value) + delta;
            
            if (newQty < 1) {
                if (confirm('Are you sure you want to remove this item?')) {
                    removeItem(bookId);
                    return;
                }
                newQty = 1;
            }
            if (newQty > 99) {
                showToast('Maximum quantity per item is 99');
                newQty = 99;
            }
            
            input.value = newQty;
            updateSubtotal(bookId, price);
            syncToServer(bookId, newQty);
        }
        
        function onQuantityChange(bookId, price) {
            var input = document.getElementById('qty-' + bookId);
            var qty = parseInt(input.value);
            
            if (isNaN(qty) || qty < 1) {
                if (confirm('Are you sure you want to remove this item?')) {
                    removeItem(bookId);
                    return;
                }
                qty = 1;
            }
            if (qty > 99) {
                showToast('Maximum quantity per item is 99');
                qty = 99;
            }
            
            input.value = qty;
            updateSubtotal(bookId, price);
            syncToServer(bookId, qty);
        }
        
        function updateSubtotal(bookId, price) {
            var input = document.getElementById('qty-' + bookId);
            var qty = parseInt(input.value) || 1;
            var subtotal = price * qty;
            
            document.getElementById('subtotal-' + bookId).textContent = subtotal.toFixed(2);
            updateTotal();
        }
        
        function updateTotal() {
            var total = 0;
            var items = document.querySelectorAll('.cart-item');
            
            items.forEach(function(item) {
                var input = item.querySelector('.qty-input');
                var subtotalSpan = item.querySelector('[id^="subtotal-"]');
                if (input && subtotalSpan) {
                    total += parseFloat(subtotalSpan.textContent);
                }
            });
            
            document.getElementById('summary-subtotal').textContent = '¥' + total.toFixed(2);
            
            var freight = total >= 99 ? 0 : 10;
            var freightEl = document.getElementById('summary-freight');
            if (freight === 0) {
                freightEl.innerHTML = '<span style="color: var(--success);">Free Shipping</span>';
            } else {
                freightEl.textContent = '¥' + freight.toFixed(2);
            }
            
            var grandTotal = total + freight;
            document.getElementById('summary-total').textContent = grandTotal.toFixed(2);
            
            var tip = document.getElementById('freight-tip');
            if (total >= 99) {
                tip.classList.remove('hidden');
            } else {
                tip.classList.add('hidden');
            }
        }
        
        function syncToServer(bookId, quantity) {
            window.location.href = '${pageContext.request.contextPath}/cart?action=update&id=' + bookId + '&quantity=' + quantity + '&csrf_token=' + csrfToken;
        }
        
        function removeItem(bookId) {
            if (confirm('Are you sure you want to remove this item?')) {
                window.location.href = '${pageContext.request.contextPath}/cart?action=remove&id=' + bookId + '&csrf_token=' + csrfToken;
            }
        }
        
        function clearCart() {
            if (confirm('Are you sure you want to clear your cart?')) {
                window.location.href = '${pageContext.request.contextPath}/cart?action=clear&csrf_token=' + csrfToken;
            }
        }
        
        function goCheckout() {
            window.location.href = '${pageContext.request.contextPath}/checkout';
        }
        
        function showToast(message) {
            var toast = document.getElementById('toast');
            document.getElementById('toastText').textContent = message;
            toast.classList.add('show');
            setTimeout(function() { toast.classList.remove('show'); }, 3000);
        }
        
        var urlParams = new URLSearchParams(window.location.search);
        if (urlParams.get('updated') === 'true') {
            showToast('✅ Cart updated');
        }
        
        document.querySelectorAll('.qty-input').forEach(function(input) {
            input.addEventListener('keypress', function(e) {
                if (e.key === 'Enter') {
                    this.blur();
                }
            });
        });
    </script>
</body>
</html>
