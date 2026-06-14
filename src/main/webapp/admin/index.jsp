<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Admin - Hanlin Bookstore</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/admin.css">
</head>
<body>
<div class="admin-wrapper">
  <!-- Sidebar -->
  <aside class="admin-sidebar">
    <div class="logo">📚 Hanlin Bookstore</div>
    <nav>
      <a href="${pageContext.request.contextPath}/admin/index.jsp" class="nav-item active">📊 Dashboard</a>
      <a href="${pageContext.request.contextPath}/admin/books.jsp" class="nav-item">📚 Book Management</a>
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
        <h1><span class="icon">📊</span> Dashboard</h1>
      </div>

      <!-- Stats cards -->
      <div class="admin-stats">
        <div class="stat-card">
          <div class="icon">📦</div>
          <div class="value">${orderCount}</div>
          <div class="label">Total Orders</div>
        </div>
        <div class="stat-card">
          <div class="icon">💰</div>
          <div class="value">${totalSales}</div>
          <div class="label">Total Sales</div>
        </div>
        <div class="stat-card">
          <div class="icon">👥</div>
          <div class="value">${userCount}</div>
          <div class="label">Registered Users</div>
        </div>
        <div class="stat-card">
          <div class="icon">📚</div>
          <div class="value">${bookCount}</div>
          <div class="label">Total Books</div>
        </div>
      </div>

      <!-- Quick links -->
      <div class="card" style="margin-top: 20px;">
        <h3 style="margin-bottom: 15px;">Quick Actions</h3>
        <div style="display: flex; gap: 10px; flex-wrap: wrap;">
          <a href="${pageContext.request.contextPath}/admin/books.jsp" class="admin-btn admin-btn-primary">📚 Book Management</a>
          <a href="${pageContext.request.contextPath}/admin/categories.jsp" class="admin-btn admin-btn-info">🏷️ Category Management</a>
          <a href="${pageContext.request.contextPath}/admin/orders.jsp" class="admin-btn admin-btn-success">📦 Order Management</a>
          <a href="${pageContext.request.contextPath}/admin/users.jsp" class="admin-btn admin-btn-warning">👥 User Management</a>
          <a href="${pageContext.request.contextPath}/" class="admin-btn admin-btn-secondary">🌐 Back to Front</a>
        </div>
      </div>
    </div>
  </main>
</div>
</body>
</html>
