<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String orderNo = (String) request.getAttribute("orderNo");
    Double total = (Double) request.getAttribute("total");
    if(orderNo == null) orderNo = "";
    if(total == null) total = 0.0;
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Order Submitted Successfully - Bookstore</title>
    <style>
        * { box-sizing: border-box; margin: 0; padding: 0; }
        body { font-family: Arial, sans-serif; background: #f5f5f5; min-height: 100vh; display: flex; align-items: center; justify-content: center; padding: 20px; }
        
        .success-container { background: white; border-radius: 12px; padding: 40px; max-width: 500px; width: 100%; text-align: center; box-shadow: 0 4px 20px rgba(0,0,0,0.1); }
        
        .success-icon { width: 80px; height: 80px; background: linear-gradient(135deg, #4CAF50, #66BB6A); border-radius: 50%; display: flex; align-items: center; justify-content: center; margin: 0 auto 25px; animation: pulse 2s infinite; }
        .success-icon::after { content: '✓'; font-size: 40px; color: white; font-weight: bold; }
        
        @keyframes pulse {
            0%, 100% { transform: scale(1); }
            50% { transform: scale(1.05); }
        }
        
        h2 { color: #333; margin-bottom: 15px; font-size: 24px; }
        .subtitle { color: #666; margin-bottom: 30px; font-size: 14px; }
        
        .order-info { background: #f9f9f9; border-radius: 8px; padding: 20px; margin-bottom: 25px; }
        .order-row { display: flex; justify-content: space-between; padding: 8px 0; border-bottom: 1px dashed #ddd; }
        .order-row:last-child { border-bottom: none; }
        .order-label { color: #666; }
        .order-value { color: #333; font-weight: 500; }
        .order-value.highlight { color: #f44336; font-weight: bold; font-size: 18px; }
        
        .tips { background: #e8f5e9; border-radius: 8px; padding: 15px; margin-bottom: 25px; text-align: left; }
        .tips h4 { color: #2e7d32; margin-bottom: 10px; font-size: 14px; }
        .tips ul { list-style: none; padding: 0; margin: 0; }
        .tips li { color: #388e3c; font-size: 13px; padding: 5px 0; padding-left: 20px; position: relative; }
        .tips li::before { content: '•'; position: absolute; left: 5px; }
        
        .btn-group { display: flex; gap: 15px; }
        .btn { flex: 1; padding: 12px 20px; border-radius: 8px; text-decoration: none; text-align: center; font-size: 15px; font-weight: bold; }
        .btn-orders { background: #e0e0e0; color: #333; }
        .btn-orders:hover { background: #bdbdbd; }
        .btn-continue { background: #4CAF50; color: white; }
        .btn-continue:hover { background: #388e3c; }
    </style>
</head>
<body>
<div class="success-container">
    <div class="success-icon"></div>
    <h2>Order Submitted Successfully!</h2>
    <p class="subtitle">Thank you for your purchase. Your order has been submitted.</p>
    
    <div class="order-info">
        <div class="order-row">
            <span class="order-label">Order No.</span>
            <span class="order-value"><%= orderNo %></span>
        </div>
        <div class="order-row">
            <span class="order-label">Total Amount</span>
            <span class="order-value highlight">¥<%= String.format("%.2f", total) %></span>
        </div>
        <div class="order-row">
            <span class="order-label">Order Status</span>
            <span class="order-value" style="color: #4CAF50;">Pending Shipment</span>
        </div>
    </div>
    
    <div class="tips">
        <h4>📋 Important Notes</h4>
        <ul>
            <li>We will ship your order within 1-2 business days</li>
            <li>Check your order status under "My Orders"</li>
            <li>Contact customer service if you have any questions</li>
        </ul>
    </div>
    
    <div class="btn-group">
        <a href="${pageContext.request.contextPath}/myorders" class="btn btn-orders">View Orders</a>
        <a href="${pageContext.request.contextPath}/books" class="btn btn-continue">Continue Shopping</a>
    </div>
</div>
</body>
</html>
