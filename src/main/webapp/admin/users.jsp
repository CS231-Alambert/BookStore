<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.bookstore.util.PageUtil, com.bookstore.entity.User" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%
  PageUtil<User> pageUtil = (PageUtil<User>) request.getAttribute("pageUtil");
  if(pageUtil==null) { response.sendRedirect(request.getContextPath()+"/admin/user/list"); return; }

  // Generate CSRF Token
  if (session.getAttribute("csrf_token") == null) {
      session.setAttribute("csrf_token", java.util.UUID.randomUUID().toString().replace("-", ""));
  }
  String csrfToken = (String) session.getAttribute("csrf_token");

  // Add user form status
  boolean showAddForm = request.getAttribute("showAddForm") != null;
  String errorMsg = (String) request.getAttribute("error");
%>
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>User Management - Hanlin Bookstore Admin</title>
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
      <a href="${pageContext.request.contextPath}/admin/orders.jsp" class="nav-item">📦 Order Management</a>
      <a href="${pageContext.request.contextPath}/admin/users.jsp" class="nav-item active">👥 User Management</a>
      <a href="${pageContext.request.contextPath}/" class="nav-item">🌐 Back to Front</a>
    </nav>
  </aside>

  <!-- Main content -->
  <main class="admin-content">
    <div class="admin-container">
      <div class="admin-header">
        <h1><span class="icon">👥</span> User Management</h1>
      </div>

      <table class="admin-table">
        <thead>
          <tr>
            <th>ID</th>
            <th>Username</th>
            <th>Role</th>
            <th>Actions</th>
          </tr>
        </thead>
        <tbody>
        <c:forEach var="user" items="${pageUtil.data}">
          <tr>
            <td><c:out value="${user.id}" /></td>
            <td><c:out value="${user.username}" /></td>
            <td><c:out value="${user.role}" /></td>
            <td>
              <a href="${pageContext.request.contextPath}/admin/user/resetPwd?id=${user.id}&csrf_token=<%= csrfToken %>" class="admin-btn admin-btn-warning" onclick="return confirm('Reset password to 123456?')">Reset Password</a>
              <c:if test="${user.id != 1}">
                <a href="${pageContext.request.contextPath}/admin/user/delete?id=${user.id}&csrf_token=<%= csrfToken %>" class="admin-btn admin-btn-danger" onclick="return confirm('Delete this user?')">Delete</a>
              </c:if>
            </td>
          </tr>
        </c:forEach>
        </tbody>
      </table>

      <!-- Pagination -->
      <div class="pagination">
        <c:if test="${pageUtil.hasPrev()}">
          <a href="${pageContext.request.contextPath}/admin/user/list?page=${pageUtil.prevPage}">« Previous</a>
        </c:if>
        <c:forEach var="i" begin="1" end="${pageUtil.totalPages}">
          <a href="${pageContext.request.contextPath}/admin/user/list?page=${i}" class="${i == pageUtil.currentPage ? 'current' : ''}">${i}</a>
        </c:forEach>
        <c:if test="${pageUtil.hasNext()}">
          <a href="${pageContext.request.contextPath}/admin/user/list?page=${pageUtil.nextPage}">Next »</a>
        </c:if>
      </div>

      <!-- Add user form -->
      <div class="admin-form" style="margin-top: 30px;">
        <h3 style="margin-bottom: 20px;">Add User</h3>
        <% if (errorMsg != null && !errorMsg.isEmpty()) { %>
          <div style="color: #e74c3c; margin-bottom: 15px; padding: 10px; background: #fdf0ef; border-radius: 4px;"><%= org.apache.commons.text.StringEscapeUtils.escapeHtml4(errorMsg) %></div>
        <% } %>
        <form action="${pageContext.request.contextPath}/admin/user/add" method="post">
          <input type="hidden" name="csrf_token" value="<%= csrfToken %>" />
          <div class="form-group">
            <label>Username:</label>
            <input type="text" name="username" required>
          </div>
          <div class="form-group">
            <label>Password:</label>
            <input type="password" name="password" required>
          </div>
          <div class="form-group">
            <label>Role:</label>
            <select name="role">
              <option value="user">Regular User</option>
              <option value="admin">Admin</option>
            </select>
          </div>
          <div class="form-group">
            <button type="submit" class="admin-btn admin-btn-primary">Add</button>
          </div>
        </form>
      </div>
    </div>
  </main>
</div>
</body>
</html>
