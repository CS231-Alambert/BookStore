<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.bookstore.entity.OrderDetail" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%
  OrderDetail detail = (OrderDetail) request.getAttribute("detail");
  if (detail == null) {
    response.sendRedirect(request.getContextPath() + "/admin/order/list");
    return;
  }
%>
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Order Detail - Hanlin Bookstore Admin</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/admin.css">
  <style>
    .detail-card { background: #fff; border-radius: 12px; box-shadow: var(--shadow); padding: 25px; margin-bottom: 20px; }
    .detail-card h3 { font-size: 16px; color: var(--text-dark); margin-bottom: 15px; padding-bottom: 10px; border-bottom: 1px solid #eee; }
    .detail-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(200px, 1fr)); gap: 15px; }
    .detail-field label { display: block; font-size: 12px; color: var(--text-muted); margin-bottom: 4px; }
    .detail-field .value { font-size: 15px; color: var(--text-dark); font-weight: 500; }
    .status-badge { display: inline-block; padding: 3px 10px; border-radius: 12px; font-size: 13px; font-weight: 500; }
    .status-pending { background: #fff3cd; color: #856404; }
    .status-paid { background: #d4edda; color: #155724; }
    .status-shipping { background: #cce5ff; color: #004085; }
    .status-completed { background: #e2e3e5; color: #383d41; }
    .back-link { margin-bottom: 20px; display: inline-block; }
  </style>
</head>
<body>
<div class="admin-wrapper">
  <!-- Sidebar -->
  <aside class="admin-sidebar">
    <div class="logo">📚 Hanlin Bookstore</div>
    <nav>
      <a href="${pageContext.request.contextPath}/admin/index.jsp" class="nav-item">📊 Dashboard</a>
      <a href="${pageContext.request.contextPath}/admin/books.jsp" class="nav-item">📚 Book Management</a>
      <a href="${pageContext.request.contextPath}/admin/categories.jsp" class="nav-item">🏷️ Category Management</a>
      <a href="${pageContext.request.contextPath}/admin/orders.jsp" class="nav-item active">📦 Order Management</a>
      <a href="${pageContext.request.contextPath}/admin/users.jsp" class="nav-item">👥 User Management</a>
      <a href="${pageContext.request.contextPath}/" class="nav-item">🌐 Back to Front</a>
    </nav>
  </aside>

  <!-- Main content -->
  <main class="admin-content">
    <div class="admin-container">
      <a href="${pageContext.request.contextPath}/admin/order/list" class="admin-btn admin-btn-secondary back-link">← Back to Order List</a>

      <div class="admin-header">
        <h1><span class="icon">📋</span> Order Detail</h1>
      </div>

      <!-- Order basic info -->
      <div class="detail-card">
        <h3>Order Info</h3>
        <div class="detail-grid">
          <div class="detail-field">
            <label>Order No</label>
            <div class="value"><c:out value="${detail.order.orderNo}" /></div>
          </div>
          <div class="detail-field">
            <label>Status</label>
            <div class="value">
              <span class="status-badge status-<c:choose><c:when test="${detail.order.status == 0}">pending</c:when><c:when test="${detail.order.status == 1}">paid</c:when><c:when test="${detail.order.status == 2}">shipping</c:when><c:when test="${detail.order.status == 3}">completed</c:when></c:choose>">
                <c:choose>
                  <c:when test="${detail.order.status == 0}">Unpaid</c:when>
                  <c:when test="${detail.order.status == 1}">Paid</c:when>
                  <c:when test="${detail.order.status == 2}">Shipping</c:when>
                  <c:when test="${detail.order.status == 3}">Completed</c:when>
                </c:choose>
              </span>
            </div>
          </div>
          <div class="detail-field">
            <label>User ID</label>
            <div class="value"><c:out value="${detail.order.userId}" /></div>
          </div>
          <div class="detail-field">
            <label>Total Amount</label>
            <div class="value">¥<c:out value="${detail.order.totalAmount}" /></div>
          </div>
          <div class="detail-field">
            <label>Order Time</label>
            <div class="value"><c:out value="${detail.order.createTime}" /></div>
          </div>
          <div class="detail-field">
            <label>Phone</label>
            <div class="value"><c:out value="${detail.order.phone}" /></div>
          </div>
          <div class="detail-field" style="grid-column: 1 / -1;">
            <label>Shipping Address</label>
            <div class="value"><c:out value="${detail.order.address}" /></div>
          </div>
        </div>
      </div>

      <!-- Item list -->
      <div class="detail-card">
        <h3>Items</h3>
        <table class="admin-table">
          <thead>
            <tr>
              <th>Title</th>
              <th>Author</th>
              <th>Price</th>
              <th>Qty</th>
              <th>Subtotal</th>
            </tr>
          </thead>
          <tbody>
            <c:forEach var="item" items="${detail.items}" varStatus="loop">
              <tr>
                <td><c:out value="${item.bookTitle}" /></td>
                <td><c:out value="${item.bookAuthor}" /></td>
                <td>¥<c:out value="${item.price}" /></td>
                <td><c:out value="${item.quantity}" /></td>
                <td>¥<c:out value="${item.subtotal}" /></td>
              </tr>
            </c:forEach>
          </tbody>
        </table>
      </div>
    </div>
  </main>
</div>
</body>
</html>
