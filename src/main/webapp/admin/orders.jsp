<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.bookstore.util.PageUtil, com.bookstore.entity.Order" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%
  PageUtil<Order> pageUtil = (PageUtil<Order>) request.getAttribute("pageUtil");
  if(pageUtil==null) { response.sendRedirect(request.getContextPath()+"/admin/order/list"); return; }
  String filter = (String) request.getAttribute("filterStatus");
  String orderNoParam = (String) request.getAttribute("orderNoParam");
  if (filter == null) filter = "all";
  if (orderNoParam == null) orderNoParam = "";
  
  // Status text mapping
  String[] statusText = {"Unpaid", "Paid", "Shipping", "Completed"};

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
  <title>Order Management - Hanlin Bookstore Admin</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/admin.css">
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
      <div class="admin-header">
        <h1><span class="icon">📦</span> Order Management</h1>
        <a href="${pageContext.request.contextPath}/admin/order/export?status=<%= filter %>&orderNo=<%= orderNoParam %>" class="admin-btn admin-btn-success">📎 Export Excel</a>
      </div>

      <!-- Search bar -->
      <div class="admin-toolbar">
        <form method="get" action="${pageContext.request.contextPath}/admin/order/list" style="display: flex; gap: 10px; align-items: center;">
          <input type="text" name="orderNo" placeholder="Order No" value="<%= orderNoParam %>">
          <input type="hidden" name="status" value="<%= filter %>">
          <button type="submit">Search</button>
          <a href="${pageContext.request.contextPath}/admin/order/list" class="admin-btn admin-btn-secondary">Reset</a>
        </form>
      </div>

      <!-- Status filter -->
      <div class="status-filter">
        <a href="${pageContext.request.contextPath}/admin/order/list?status=all" class="<%= "all".equals(filter) ? "active" : "" %>">All</a>
        <a href="${pageContext.request.contextPath}/admin/order/list?status=0" class="<%= "0".equals(filter) ? "active" : "" %>">Unpaid</a>
        <a href="${pageContext.request.contextPath}/admin/order/list?status=1" class="<%= "1".equals(filter) ? "active" : "" %>">Paid</a>
        <a href="${pageContext.request.contextPath}/admin/order/list?status=2" class="<%= "2".equals(filter) ? "active" : "" %>">Shipping</a>
        <a href="${pageContext.request.contextPath}/admin/order/list?status=3" class="<%= "3".equals(filter) ? "active" : "" %>">Completed</a>
      </div>

      <table class="admin-table">
        <thead>
          <tr>
            <th>Order No</th>
            <th>User ID</th>
            <th>Amount</th>
            <th>Status</th>
            <th>Order Time</th>
            <th>Shipping Info</th>
            <th>Actions</th>
          </tr>
        </thead>
        <tbody>
        <c:forEach var="order" items="${pageUtil.data}">
          <tr>
            <td><c:out value="${order.orderNo}" /></td>
            <td><c:out value="${order.userId}" /></td>
            <td>¥<c:out value="${order.totalAmount}" /></td>
            <td><span class="status-tag status-<c:choose><c:when test="${order.status == 0}">pending</c:when><c:when test="${order.status == 1}">paid</c:when><c:when test="${order.status == 2}">shipping</c:when><c:when test="${order.status == 3}">completed</c:when></c:choose>"><c:choose><c:when test="${order.status == 0}">Unpaid</c:when><c:when test="${order.status == 1}">Paid</c:when><c:when test="${order.status == 2}">Shipping</c:when><c:when test="${order.status == 3}">Completed</c:when></c:choose></span></td>
            <td><c:out value="${order.createTime}" /></td>
            <td>
              <c:out value="${order.address}" /><br>
              <c:out value="${order.phone}" />
            </td>
            <td>
              <c:if test="${order.status == 0}">
                <a href="${pageContext.request.contextPath}/admin/order/status?action=pay&id=${order.id}&csrf_token=<%= csrfToken %>" class="admin-btn admin-btn-success">Confirm Payment</a>
              </c:if>
              <c:if test="${order.status == 1}">
                <a href="${pageContext.request.contextPath}/admin/order/status?action=ship&id=${order.id}&csrf_token=<%= csrfToken %>" class="admin-btn admin-btn-info">Ship</a>
              </c:if>
              <c:if test="${order.status == 2}">
                <a href="${pageContext.request.contextPath}/admin/order/status?action=complete&id=${order.id}&csrf_token=<%= csrfToken %>" class="admin-btn admin-btn-success">Complete</a>
              </c:if>
              <a href="${pageContext.request.contextPath}/admin/order/status?action=delete&id=${order.id}&csrf_token=<%= csrfToken %>" class="admin-btn admin-btn-danger" onclick="return confirm('Delete this order?')">Delete</a>
              <a href="${pageContext.request.contextPath}/admin/order/detail?id=${order.id}" class="admin-btn admin-btn-secondary">Detail</a>
            </td>
          </tr>
        </c:forEach>
        </tbody>
      </table>

      <!-- Pagination -->
      <div class="pagination">
        <c:if test="${pageUtil.hasPrev()}">
          <a href="${pageContext.request.contextPath}/admin/order/list?status=<%= filter %>&orderNo=<%= orderNoParam %>&page=${pageUtil.prevPage}">« Previous</a>
        </c:if>
        <c:forEach var="i" begin="1" end="${pageUtil.totalPages}">
          <a href="${pageContext.request.contextPath}/admin/order/list?status=<%= filter %>&orderNo=<%= orderNoParam %>&page=${i}" class="${i == pageUtil.currentPage ? 'current' : ''}">${i}</a>
        </c:forEach>
        <c:if test="${pageUtil.hasNext()}">
          <a href="${pageContext.request.contextPath}/admin/order/list?status=<%= filter %>&orderNo=<%= orderNoParam %>&page=${pageUtil.nextPage}">Next »</a>
        </c:if>
      </div>
    </div>
  </main>
</div>
</body>
</html>
