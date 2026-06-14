<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.bookstore.util.PageUtil, com.bookstore.entity.Book, java.util.List" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%
  PageUtil<Book> pageUtil = (PageUtil<Book>) request.getAttribute("pageUtil");
  if(pageUtil==null) { response.sendRedirect(request.getContextPath()+"/admin/book/list"); return; }
  String curCat = (String) request.getAttribute("currentCategory");
  String catParam = (String) request.getAttribute("categoryParam");
  List<String> categories = (List<String>) request.getAttribute("categories");
  Book editBook = (Book) request.getAttribute("editBook");
  
  if (curCat == null) curCat = "全部";
  if (catParam == null) catParam = "";
  
  // Generate CSRF Token
  if (session.getAttribute("csrf_token") == null) {
      session.setAttribute("csrf_token", java.util.UUID.randomUUID().toString().replace("-", ""));
  }
  String csrfToken = (String) session.getAttribute("csrf_token");

  // Page title
  String pageTitle = editBook == null ? "Add Book" : "Edit Book";
  String actionUrl = editBook == null ? "add" : "edit";
  String submitText = editBook == null ? "Add" : "Save";
%>
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Book Management - Hanlin Bookstore Admin</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/admin.css">
</head>
<body>
<div class="admin-wrapper">
  <!-- Sidebar -->
  <aside class="admin-sidebar">
    <div class="logo">📚 Hanlin Bookstore</div>
    <nav>
      <a href="${pageContext.request.contextPath}/admin/index.jsp" class="nav-item">📊 Dashboard</a>
      <a href="${pageContext.request.contextPath}/admin/books.jsp" class="nav-item active">📚 Book Management</a>
      <a href="${pageContext.request.contextPath}/admin/categories.jsp" class="nav-item">🏷️ Category Management</a>
      <a href="${pageContext.request.contextPath}/admin/orders.jsp" class="nav-item">📦 Order Management</a>
      <a href="${pageContext.request.contextPath}/admin/users.jsp" class="nav-item">👥 User Management</a>
      <a href="${pageContext.request.contextPath}/" class="nav-item">🌐 Back to Front</a>
    </nav>
  </aside>
  
  <!-- Main content -->
  <main class="admin-content">
    <div class="admin-container">
      <div class="admin-header">
        <h1><span class="icon">📚</span> Book Management</h1>
      </div>

      <!-- Category filter -->
      <div class="status-filter">
        <a href="${pageContext.request.contextPath}/admin/book/list?category=全部" class="<%= "全部".equals(curCat) ? "active" : "" %>">All</a>
        <c:forEach var="c" items="${categories}">
          <a href="${pageContext.request.contextPath}/admin/book/list?category=${c}" class="${c eq currentCategory ? 'active' : ''}">${c}</a>
        </c:forEach>
      </div>

      <table class="admin-table">
        <thead>
          <tr>
            <th>ID</th>
            <th>Title</th>
            <th>Author</th>
            <th>Price</th>
            <th>Category</th>
            <th>Actions</th>
          </tr>
        </thead>
        <tbody>
        <c:forEach var="book" items="${pageUtil.data}">
          <tr>
            <td><c:out value="${book.id}" /></td>
            <td><c:out value="${book.title}" /></td>
            <td><c:out value="${book.author}" /></td>
            <td>¥<c:out value="${book.price}" /></td>
            <td><c:out value="${book.category}" /></td>
            <td>
              <a href="${pageContext.request.contextPath}/admin/book/list?action=edit&id=${book.id}" class="admin-btn admin-btn-info">Edit</a>
              <a href="${pageContext.request.contextPath}/admin/book/delete?id=${book.id}&csrf_token=<%= csrfToken %>" class="admin-btn admin-btn-danger" onclick="return confirm('Delete this book?')">Delete</a>
            </td>
          </tr>
        </c:forEach>
        </tbody>
      </table>

      <!-- Pagination -->
      <div class="pagination">
        <c:if test="${pageUtil.hasPrev()}">
          <a href="${pageContext.request.contextPath}/admin/book/list?category=<%= catParam %>&page=${pageUtil.prevPage}">« Previous</a>
        </c:if>
        <c:forEach var="i" begin="1" end="${pageUtil.totalPages}">
          <a href="${pageContext.request.contextPath}/admin/book/list?category=<%= catParam %>&page=${i}" class="${i == pageUtil.currentPage ? 'current' : ''}">${i}</a>
        </c:forEach>
        <c:if test="${pageUtil.hasNext()}">
          <a href="${pageContext.request.contextPath}/admin/book/list?category=<%= catParam %>&page=${pageUtil.nextPage}">Next »</a>
        </c:if>
      </div>

      <!-- Add/Edit form -->
      <div class="admin-form" style="margin-top: 30px;">
        <h3 style="margin-bottom: 20px;"><%= pageTitle %></h3>
        <form action="${pageContext.request.contextPath}/admin/book/<%= actionUrl %>" method="post">
          <input type="hidden" name="csrf_token" value="<%= csrfToken %>" />
          <% if(editBook != null){ %>
            <input type="hidden" name="id" value="<%= editBook.getId() %>">
          <% } %>
          <div class="form-group">
            <label>Title:</label>
            <input type="text" name="title" value="<%= editBook != null ? org.apache.commons.text.StringEscapeUtils.escapeHtml4(editBook.getTitle()) : "" %>" required>
          </div>
          <div class="form-group">
            <label>Author:</label>
            <input type="text" name="author" value="<%= editBook != null ? org.apache.commons.text.StringEscapeUtils.escapeHtml4(editBook.getAuthor()) : "" %>">
          </div>
          <div class="form-group">
            <label>Price:</label>
            <input type="number" step="0.01" name="price" value="<%= editBook != null ? editBook.getPrice() : "" %>" required>
          </div>
          <div class="form-group">
            <label>Category:</label>
            <select name="category">
              <c:forEach var="c" items="${categories}">
                <option value="${c}" ${c eq editBook.category ? 'selected' : ''}>${c}</option>
              </c:forEach>
            </select>
          </div>
          <div class="form-group">
            <label>Description:</label>
            <textarea name="description" rows="3"><%= editBook != null && editBook.getDescription() != null ? org.apache.commons.text.StringEscapeUtils.escapeHtml4(editBook.getDescription()) : "" %></textarea>
          </div>
          <div class="form-group">
            <button type="submit" class="admin-btn admin-btn-primary"><%= submitText %></button>
            <% if(editBook != null){ %>
              <a href="${pageContext.request.contextPath}/admin/books.jsp" class="admin-btn admin-btn-secondary">Cancel</a>
            <% } %>
          </div>
        </form>
      </div>
    </div>
  </main>
</div>
</body>
</html>
