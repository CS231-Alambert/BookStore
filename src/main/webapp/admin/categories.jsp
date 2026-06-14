<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.bookstore.util.PageUtil, com.bookstore.entity.Category" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%
  PageUtil<Category> pageUtil = (PageUtil<Category>) request.getAttribute("pageUtil");
  if(pageUtil==null) { response.sendRedirect(request.getContextPath()+"/admin/category/list"); return; }
  Category editCat = (Category) request.getAttribute("editCategory");
  
  // Generate CSRF Token
  if (session.getAttribute("csrf_token") == null) {
      session.setAttribute("csrf_token", java.util.UUID.randomUUID().toString().replace("-", ""));
  }
  String csrfToken = (String) session.getAttribute("csrf_token");

  // Page title
  String pageTitle = editCat == null ? "Add Category" : "Edit Category";
  String actionUrl = editCat == null ? "add" : "edit";
  String submitText = editCat == null ? "Add" : "Save";
%>
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Category Management - Hanlin Bookstore Admin</title>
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
      <a href="${pageContext.request.contextPath}/admin/categories.jsp" class="nav-item active">🏷️ Category Management</a>
      <a href="${pageContext.request.contextPath}/admin/orders.jsp" class="nav-item">📦 Order Management</a>
      <a href="${pageContext.request.contextPath}/admin/users.jsp" class="nav-item">👥 User Management</a>
      <a href="${pageContext.request.contextPath}/" class="nav-item">🌐 Back to Front</a>
    </nav>
  </aside>
  
  <!-- Main content -->
  <main class="admin-content">
    <div class="admin-container">
      <div class="admin-header">
        <h1><span class="icon">🏷️</span> Category Management</h1>
      </div>

      <table class="admin-table">
        <thead>
          <tr>
            <th>ID</th>
            <th>Name</th>
            <th>Sort Order</th>
            <th>Actions</th>
          </tr>
        </thead>
        <tbody>
        <c:forEach var="cat" items="${pageUtil.data}">
          <tr>
            <td><c:out value="${cat.id}" /></td>
            <td><c:out value="${cat.name}" /></td>
            <td><c:out value="${cat.sortOrder}" /></td>
            <td>
              <a href="${pageContext.request.contextPath}/admin/category/list?action=edit&id=${cat.id}" class="admin-btn admin-btn-info">Edit</a>
              <a href="${pageContext.request.contextPath}/admin/category/delete?id=${cat.id}&csrf_token=<%= csrfToken %>" class="admin-btn admin-btn-danger" onclick="return confirm('Delete this category?')">Delete</a>
            </td>
          </tr>
        </c:forEach>
        </tbody>
      </table>

      <!-- Pagination -->
      <div class="pagination">
        <c:if test="${pageUtil.hasPrev()}">
          <a href="${pageContext.request.contextPath}/admin/category/list?page=${pageUtil.prevPage}">« Previous</a>
        </c:if>
        <c:forEach var="i" begin="1" end="${pageUtil.totalPages}">
          <a href="${pageContext.request.contextPath}/admin/category/list?page=${i}" class="${i == pageUtil.currentPage ? 'current' : ''}">${i}</a>
        </c:forEach>
        <c:if test="${pageUtil.hasNext()}">
          <a href="${pageContext.request.contextPath}/admin/category/list?page=${pageUtil.nextPage}">Next »</a>
        </c:if>
      </div>

      <!-- Add/Edit form -->
      <div class="admin-form" style="margin-top: 30px;">
        <h3 style="margin-bottom: 20px;"><%= pageTitle %></h3>
        <form action="${pageContext.request.contextPath}/admin/category/<%= actionUrl %>" method="post">
          <input type="hidden" name="csrf_token" value="<%= csrfToken %>" />
          <% if(editCat != null){ %>
            <input type="hidden" name="id" value="<%= editCat.getId() %>">
          <% } %>
          <div class="form-group">
            <label>Name:</label>
            <input type="text" name="name" value="<%= editCat != null ? org.apache.commons.text.StringEscapeUtils.escapeHtml4(editCat.getName()) : "" %>" required>
          </div>
          <div class="form-group">
            <label>Sort Order:</label>
            <input type="number" name="sortOrder" value="<%= editCat != null ? editCat.getSortOrder() : 0 %>">
          </div>
          <div class="form-group">
            <button type="submit" class="admin-btn admin-btn-primary"><%= submitText %></button>
            <% if(editCat != null){ %>
              <a href="${pageContext.request.contextPath}/admin/categories.jsp" class="admin-btn admin-btn-secondary">Cancel</a>
            <% } %>
          </div>
        </form>
      </div>
    </div>
  </main>
</div>
</body>
</html>
