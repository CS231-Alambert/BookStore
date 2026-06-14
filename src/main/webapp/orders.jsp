<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.*, com.bookstore.entity.OrderDetail, com.bookstore.entity.OrderDetail.OrderItemVO, com.bookstore.entity.Order" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%
    List<OrderDetail> orderDetails = (List<OrderDetail>) request.getAttribute("orderDetails");
    if (orderDetails == null) orderDetails = new ArrayList<>();
    
    String[] statusText = {"Unpaid", "Paid", "Shipping", "Completed"};
    
    String username = "";
    if (session.getAttribute("user") != null) {
        username = ((com.bookstore.entity.User) session.getAttribute("user")).getUsername();
    }
    
    int totalOrders = orderDetails.size();
    int pendingCount = 0, paidCount = 0, completedCount = 0;
    for (OrderDetail od : orderDetails) {
        int status = od.getOrder().getStatus();
        if (status == 0) pendingCount++;
        else if (status == 1) paidCount++;
        else if (status == 3) completedCount++;
    }
    
    java.text.SimpleDateFormat sdf = new java.text.SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
    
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
    <title>My Orders - Hanlin Bookstore</title>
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
            --shadow: 0 4px 20px rgba(139, 69, 19, 0.12);
            --shadow-hover: 0 12px 40px rgba(139, 69, 19, 0.2);
            --success: #2E7D32;
            --warning: #F57C00;
            --info: #1976D2;
        }
        
        body {
            font-family: 'Noto Sans SC', sans-serif;
            background: linear-gradient(135deg, var(--bg-cream) 0%, var(--bg-warm) 100%);
            min-height: 100vh;
            color: var(--text-dark);
        }
        
        /* Navbar */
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
        
        .nav-links a:hover::after,
        .nav-links a.active::after { width: 100%; }
        .nav-links a:hover,
        .nav-links a.active { color: white; }
        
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
        
        /* Page header */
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
        
        /* Main container */
        .main-container {
            max-width: 1400px;
            margin: 0 auto;
            padding: 40px 5%;
        }
        
        /* Order stats */
        .order-stats {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 25px;
            margin-bottom: 40px;
        }
        
        .stat-card {
            background: white;
            border-radius: 20px;
            padding: 25px;
            text-align: center;
            box-shadow: var(--shadow);
            transition: all 0.4s cubic-bezier(0.175, 0.885, 0.32, 1.275);
            opacity: 0;
            animation: fadeInUp 0.6s ease-out forwards;
        }
        
        @keyframes fadeInUp {
            from { opacity: 0; transform: translateY(20px); }
            to { opacity: 1; transform: translateY(0); }
        }
        
        .stat-card:hover {
            transform: translateY(-8px);
            box-shadow: var(--shadow-hover);
        }
        
        .stat-card:nth-child(1) { animation-delay: 0.1s; }
        .stat-card:nth-child(2) { animation-delay: 0.15s; }
        .stat-card:nth-child(3) { animation-delay: 0.2s; }
        .stat-card:nth-child(4) { animation-delay: 0.25s; }
        
        .stat-icon {
            width: 60px;
            height: 60px;
            border-radius: 16px;
            display: flex;
            align-items: center;
            justify-content: center;
            margin: 0 auto 15px;
            font-size: 28px;
        }
        
        .stat-icon.total { background: linear-gradient(135deg, #E3F2FD 0%, #BBDEFB 100%); }
        .stat-icon.pending { background: linear-gradient(135deg, #FFF3E0 0%, #FFE0B2 100%); }
        .stat-icon.paid { background: linear-gradient(135deg, #E8F5E9 0%, #C8E6C9 100%); }
        .stat-icon.completed { background: linear-gradient(135deg, #F3E5F5 0%, #E1BEE7 100%); }
        
        .stat-value {
            font-size: 32px;
            font-weight: 700;
            color: var(--text-dark);
            margin-bottom: 5px;
        }
        
        .stat-label {
            font-size: 14px;
            color: var(--text-muted);
        }
        
        /* Order list */
        .order-list {
            display: flex;
            flex-direction: column;
            gap: 25px;
        }
        
        .order-card {
            background: white;
            border-radius: 20px;
            box-shadow: var(--shadow);
            overflow: hidden;
            transition: all 0.4s cubic-bezier(0.175, 0.885, 0.32, 1.275);
            opacity: 0;
            animation: fadeInUp 0.6s ease-out forwards;
        }
        
        .order-card:hover {
            box-shadow: var(--shadow-hover);
        }
        
        .order-card:nth-child(1) { animation-delay: 0.2s; }
        .order-card:nth-child(2) { animation-delay: 0.25s; }
        .order-card:nth-child(3) { animation-delay: 0.3s; }
        .order-card:nth-child(4) { animation-delay: 0.35s; }
        .order-card:nth-child(5) { animation-delay: 0.4s; }
        
        .order-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 20px 25px;
            background: linear-gradient(135deg, #FAFAFA 0%, #F5F5F5 100%);
            border-bottom: 1px solid #eee;
            cursor: pointer;
            transition: all 0.3s;
        }
        
        .order-header:hover {
            background: linear-gradient(135deg, #F5F5F5 0%, #EEEEEE 100%);
        }
        
        .order-info {
            display: flex;
            align-items: center;
            gap: 20px;
            flex: 1;
        }
        
        .order-meta {
            display: flex;
            flex-direction: column;
            gap: 5px;
        }
        
        .order-no {
            font-weight: 600;
            color: var(--text-dark);
            font-size: 15px;
        }
        
        .order-time {
            font-size: 13px;
            color: var(--text-muted);
        }
        
        /* Status tag */
        .status-tag {
            display: inline-block;
            padding: 6px 16px;
            border-radius: 20px;
            font-size: 13px;
            font-weight: 500;
        }
        
        .status-pending {
            background: linear-gradient(135deg, #FFF3E0 0%, #FFE0B2 100%);
            color: var(--warning);
        }
        
        .status-paid {
            background: linear-gradient(135deg, #E3F2FD 0%, #BBDEFB 100%);
            color: var(--info);
        }
        
        .status-shipping {
            background: linear-gradient(135deg, #FFF8E1 0%, #FFECB3 100%);
            color: #F9A825;
        }
        
        .status-completed {
            background: linear-gradient(135deg, #E8F5E9 0%, #C8E6C9 100%);
            color: var(--success);
        }
        
        .order-amount {
            text-align: right;
            margin-right: 15px;
        }
        
        .amount-label {
            font-size: 12px;
            color: var(--text-muted);
        }
        
        .amount-value {
            font-size: 24px;
            font-weight: 700;
            color: var(--accent);
        }
        
        .expand-icon {
            width: 36px;
            height: 36px;
            border-radius: 50%;
            background: white;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 16px;
            color: var(--text-muted);
            transition: all 0.3s;
            box-shadow: 0 2px 8px rgba(0,0,0,0.1);
        }
        
        .order-card.expanded .expand-icon {
            transform: rotate(180deg);
        }
        
        /* Order detail */
        .order-detail {
            max-height: 0;
            overflow: hidden;
            transition: max-height 0.4s ease-out;
        }
        
        .order-card.expanded .order-detail {
            max-height: 1000px;
        }
        
        .order-detail-content {
            padding: 25px;
            border-top: 1px solid #eee;
        }
        
        .detail-section {
            margin-bottom: 25px;
        }
        
        .detail-section:last-child {
            margin-bottom: 0;
        }
        
        .detail-title {
            font-size: 15px;
            font-weight: 600;
            color: var(--text-dark);
            margin-bottom: 15px;
            display: flex;
            align-items: center;
            gap: 10px;
        }
        
        .detail-title::before {
            content: '';
            width: 4px;
            height: 18px;
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-light) 100%);
            border-radius: 2px;
        }
        
        /* Item list */
        .item-list {
            display: flex;
            flex-direction: column;
            gap: 12px;
        }
        
        .item-row {
            display: flex;
            align-items: center;
            padding: 15px 20px;
            background: var(--bg-cream);
            border-radius: 16px;
            transition: all 0.3s;
        }
        
        .item-row:hover {
            transform: translateX(8px);
            box-shadow: 0 4px 15px rgba(139, 69, 19, 0.1);
        }
        
        .item-icon {
            width: 50px;
            height: 50px;
            background: linear-gradient(135deg, var(--secondary) 0%, var(--primary-light) 100%);
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 24px;
            margin-right: 18px;
            flex-shrink: 0;
        }
        
        .item-info {
            flex: 1;
        }
        
        .item-title {
            font-family: 'Noto Serif SC', serif;
            font-weight: 600;
            color: var(--text-dark);
            margin-bottom: 5px;
        }
        
        .item-author {
            font-size: 13px;
            color: var(--text-muted);
        }
        
        .item-qty {
            font-size: 14px;
            color: var(--text-muted);
            margin: 0 25px;
        }
        
        .item-price {
            font-size: 18px;
            font-weight: 700;
            color: var(--accent);
        }
        
        /* Shipping info */
        .address-card {
            background: var(--bg-cream);
            border-radius: 16px;
            padding: 20px 25px;
            display: flex;
            gap: 40px;
        }
        
        .address-item {
            display: flex;
            align-items: flex-start;
            gap: 12px;
        }
        
        .address-icon {
            width: 40px;
            height: 40px;
            background: white;
            border-radius: 10px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 18px;
        }
        
        .address-content {
            display: flex;
            flex-direction: column;
            gap: 4px;
        }
        
        .address-label {
            font-size: 12px;
            color: var(--text-muted);
        }
        
        .address-value {
            font-weight: 500;
            color: var(--text-dark);
        }
        
        /* Buttons */
        .btn {
            padding: 12px 24px;
            border-radius: 25px;
            text-decoration: none;
            font-size: 14px;
            font-weight: 500;
            transition: all 0.3s;
            display: inline-flex;
            align-items: center;
            gap: 8px;
            border: none;
            cursor: pointer;
        }
        
        .btn-primary {
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-light) 100%);
            color: white;
        }
        
        .btn-primary:hover {
            transform: translateY(-2px);
            box-shadow: var(--shadow-hover);
        }
        
        .btn-export {
            background: var(--gold);
            color: var(--text-dark);
        }
        
        .btn-export:hover {
            background: #FFD700;
            transform: translateY(-2px);
        }
        
        /* Empty state */
        .empty-state {
            text-align: center;
            padding: 80px 20px;
            background: white;
            border-radius: 20px;
            box-shadow: var(--shadow);
        }
        
        .empty-icon {
            font-size: 80px;
            margin-bottom: 20px;
        }
        
        .empty-title {
            font-family: 'Noto Serif SC', serif;
            font-size: 24px;
            color: var(--text-dark);
            margin-bottom: 10px;
        }
        
        .empty-desc {
            color: var(--text-muted);
            margin-bottom: 25px;
        }
        
        .empty-btn {
            display: inline-block;
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-light) 100%);
            color: white;
            padding: 12px 30px;
            border-radius: 25px;
            text-decoration: none;
            font-weight: 500;
            transition: all 0.3s;
        }
        
        .empty-btn:hover {
            transform: translateY(-3px);
            box-shadow: 0 10px 30px rgba(139, 69, 19, 0.3);
            color: white;
        }
        
        /* Toast */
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
        
        /* Footer link */
        .footer-link {
            text-align: center;
            margin-top: 40px;
        }
        
        .footer-link a {
            color: var(--text-muted);
            text-decoration: none;
            font-size: 14px;
            transition: all 0.3s;
            display: inline-flex;
            align-items: center;
            gap: 5px;
        }
        
        .footer-link a:hover {
            color: var(--primary);
        }
        
        /* Responsive */
        @media (max-width: 768px) {
            .nav-links { display: none; }
            .page-title { font-size: 28px; }
            .order-stats { grid-template-columns: repeat(2, 1fr); gap: 15px; }
            .stat-card { padding: 20px; }
            .stat-value { font-size: 26px; }
            .order-info { flex-direction: column; align-items: flex-start; gap: 10px; }
            .address-card { flex-direction: column; gap: 20px; }
            .item-row { flex-wrap: wrap; }
            .item-qty { margin: 10px 0; }
        }
    </style>
</head>
<body>
    <!-- Navbar -->
    <nav class="navbar">
        <div class="nav-content">
            <a href="${pageContext.request.contextPath}/" class="logo">
                <div class="logo-icon">📚</div>
                <span class="logo-text">Hanlin Bookstore</span>
            </a>
            
            <div class="nav-links">
                <a href="${pageContext.request.contextPath}/">Home</a>
                <a href="${pageContext.request.contextPath}/books">Bookstore</a>
                <a href="${pageContext.request.contextPath}/cart.jsp">Cart</a>
                <a href="${pageContext.request.contextPath}/myorders" class="active">My Orders</a>
            </div>
            
            <div class="nav-actions">
                <% if (session.getAttribute("user") == null) { %>
                    <a href="${pageContext.request.contextPath}/login.jsp" class="nav-btn nav-btn-outline">Login</a>
                    <a href="${pageContext.request.contextPath}/register.jsp" class="nav-btn nav-btn-outline">Register</a>
                <% } else { %>
                    <span class="user-greeting">📖 <c:out value="<%= username %>" /></span>
                    <a href="${pageContext.request.contextPath}/logout" class="nav-btn nav-btn-outline">Logout</a>
                <% } %>
            </div>
        </div>
    </nav>
    
    <!-- Page header -->
    <div class="page-header">
        <h1 class="page-title">📋 My Orders</h1>
        <p class="page-subtitle">View and manage all your orders</p>
    </div>
    
    <!-- Main container -->
    <div class="main-container">
        <% if (!orderDetails.isEmpty()) { %>
        
        <!-- Order stats -->
        <div class="order-stats">
            <div class="stat-card">
                <div class="stat-icon total">📦</div>
                <div class="stat-value"><%= totalOrders %></div>
                <div class="stat-label">All Orders</div>
            </div>
            <div class="stat-card">
                <div class="stat-icon pending">⏳</div>
                <div class="stat-value"><%= pendingCount %></div>
                <div class="stat-label">Unpaid</div>
            </div>
            <div class="stat-card">
                <div class="stat-icon paid">💳</div>
                <div class="stat-value"><%= paidCount %></div>
                <div class="stat-label">Paid</div>
            </div>
            <div class="stat-card">
                <div class="stat-icon completed">✅</div>
                <div class="stat-value"><%= completedCount %></div>
                <div class="stat-label">Completed</div>
            </div>
        </div>
        
        <!-- Order list -->
        <div class="order-list">
            <% 
            for (OrderDetail od : orderDetails) {
                Order order = od.getOrder();
                List<OrderItemVO> items = od.getItems();
                int statusIdx = order.getStatus();
                String statusClass = statusIdx == 0 ? "status-pending" : statusIdx == 1 ? "status-paid" : statusIdx == 2 ? "status-shipping" : "status-completed";
            %>
            <div class="order-card">
                <div class="order-header" onclick="toggleOrder(this.parentElement)">
                    <div class="order-info">
                        <div class="order-meta">
                            <span class="order-no">Order No: <c:out value="<%= order.getOrderNo() %>" /></span>
                            <span class="order-time">Order Time: <c:out value="<%= sdf.format(order.getCreateTime()) %>" /></span>
                        </div>
                        <span class="status-tag <%= statusClass %>"><%= statusText[statusIdx] %></span>
                    </div>
                    <div style="display: flex; align-items: center;">
                        <div class="order-amount">
                            <div class="amount-label">Total</div>
                            <div class="amount-value">¥<c:out value="<%= String.format(\"%.2f\", order.getTotalAmount()) %>" /></div>
                        </div>
                        <div class="expand-icon">▼</div>
                    </div>
                </div>
                <div class="order-detail">
                    <div class="order-detail-content">
                        <div class="detail-section">
                            <div class="detail-title">Items</div>
                            <div class="item-list">
                                <% for (OrderItemVO item : items) { %>
                                <div class="item-row">
                                    <div class="item-icon">📚</div>
                                    <div class="item-info">
                                        <div class="item-title"><c:out value="<%= item.getBookTitle() %>" /></div>
                                        <div class="item-author"><c:out value="<%= item.getBookAuthor() %>" /></div>
                                    </div>
                                    <div class="item-qty">x <c:out value="<%= item.getQuantity() %>" /></div>
                                    <div class="item-price">¥<c:out value="<%= String.format(\"%.2f\", item.getSubtotal()) %>" /></div>
                                </div>
                                <% } %>
                                <% if (items.isEmpty()) { %>
                                <div class="item-row">
                                    <div class="item-info">
                                        <div class="item-title" style="color: var(--text-muted);">No item information</div>
                                    </div>
                                </div>
                                <% } %>
                            </div>
                        </div>
                        <div class="detail-section">
                            <div class="detail-title">Shipping Info</div>
                            <div class="address-card">
                                <div class="address-item">
                                    <div class="address-icon">📍</div>
                                    <div class="address-content">
                                        <div class="address-label">Shipping Address</div>
                                        <div class="address-value"><c:out value="<%= order.getAddress() != null ? order.getAddress() : \"N/A\" %>" /></div>
                                    </div>
                                </div>
                                <div class="address-item">
                                    <div class="address-icon">📞</div>
                                    <div class="address-content">
                                        <div class="address-label">Phone</div>
                                        <div class="address-value"><c:out value="<%= order.getPhone() != null ? order.getPhone() : \"N/A\" %>" /></div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
            <% } %>
        </div>
        
        <!-- Footer link -->
        <div class="footer-link">
            <a href="${pageContext.request.contextPath}/books">← Back to Bookstore</a>
        </div>
        
        <% } else { %>
        
        <!-- Empty state -->
        <div class="empty-state">
            <div class="empty-icon">📋</div>
            <div class="empty-title">No Orders Yet</div>
            <div class="empty-desc">You haven't placed any orders yet. Browse our collection and find your next read!</div>
            <a href="${pageContext.request.contextPath}/books" class="empty-btn">
                <span>🛒</span> Shop Now
            </a>
        </div>
        
        <% } %>
    </div>
    
    <!-- Toast notification -->
    <div class="toast" id="toast">
        <span class="toast-icon">✓</span>
        <span class="toast-text" id="toastText">Success</span>
    </div>
    
    <script>
        function toggleOrder(card) {
            card.classList.toggle('expanded');
        }
        
        document.getElementById('exportBtn').addEventListener('click', function(e) {
            e.preventDefault();
            var originalHref = this.href;
            showToast('Generating Excel file...');
            
            setTimeout(function() {
                showToast('Order data exported!');
                window.location.href = originalHref;
            }, 500);
        });
        
        function showToast(message) {
            var toast = document.getElementById('toast');
            document.getElementById('toastText').textContent = message;
            toast.classList.add('show');
            setTimeout(function() { toast.classList.remove('show'); }, 3000);
        }
        
        var urlParams = new URLSearchParams(window.location.search);
        if (urlParams.get('exported') === 'true') {
            showToast('📋 Order data exported!');
        }
    </script>
</body>
</html>
