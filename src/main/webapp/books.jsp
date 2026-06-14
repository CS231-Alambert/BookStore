<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.bookstore.util.PageUtil, com.bookstore.entity.Book, java.util.List" %>
<%
  PageUtil<Book> pageUtil = (PageUtil<Book>) request.getAttribute("pageUtil");
  String errorMsg = (String) request.getAttribute("errorMessage");
  
  List<String> categories = (List<String>) request.getAttribute("categories");
  if (categories == null) categories = new java.util.ArrayList<>();
  
  String curCat = (String) request.getAttribute("currentCategory");
  if (curCat == null) curCat = "全部";
  String catParam = (String) request.getAttribute("categoryParam");
  if (catParam == null) catParam = "";
  
  List<Book> bookList = pageUtil != null ? pageUtil.getData() : null;
  if (bookList == null) bookList = new java.util.ArrayList<>();
  
  if (pageUtil == null) {
    response.sendRedirect(request.getContextPath() + "/books");
    return;
  }
  
  String username = "";
  if (session.getAttribute("user") != null) {
      username = ((com.bookstore.entity.User)session.getAttribute("user")).getUsername();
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
    <title>Bookstore - Hanlin Bookstore</title>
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
        
        .nav-btn-cart {
            background: var(--gold);
            color: var(--text-dark);
            position: relative;
        }
        
        .nav-btn-cart:hover {
            background: #FFD700;
            transform: translateY(-2px);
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
        
        /* Error banner */
        .error-banner {
            background: linear-gradient(135deg, #ffebee, #ffcdd2);
            color: #c62828;
            padding: 15px 25px;
            border-radius: 12px;
            margin-bottom: 30px;
            display: flex;
            align-items: center;
            gap: 10px;
        }
        
        /* Category filter */
        .filter-section {
            background: white;
            border-radius: 20px;
            padding: 25px 30px;
            margin-bottom: 40px;
            box-shadow: var(--shadow);
        }
        
        .filter-header {
            display: flex;
            align-items: center;
            gap: 10px;
            margin-bottom: 20px;
            padding-bottom: 15px;
            border-bottom: 2px solid var(--bg-cream);
        }
        
        .filter-title {
            font-size: 16px;
            font-weight: 600;
            color: var(--text-dark);
        }
        
        .filter-count {
            background: var(--bg-cream);
            color: var(--primary);
            padding: 3px 12px;
            border-radius: 12px;
            font-size: 13px;
        }
        
        .category-tabs {
            display: flex;
            flex-wrap: wrap;
            gap: 12px;
        }
        
        .category-tab {
            padding: 10px 22px;
            border-radius: 25px;
            text-decoration: none;
            font-size: 14px;
            transition: all 0.3s;
            border: 2px solid transparent;
            background: var(--bg-cream);
            color: var(--text-muted);
        }
        
        .category-tab:hover {
            border-color: var(--secondary);
            color: var(--primary);
        }
        
        .category-tab.active {
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-light) 100%);
            color: white;
            border-color: transparent;
        }
        
        /* Books grid */
        .books-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
            gap: 30px;
        }
        
        .book-card {
            background: white;
            border-radius: 20px;
            overflow: hidden;
            transition: transform 0.25s cubic-bezier(0.4, 0, 0.2, 1), box-shadow 0.25s ease;
            box-shadow: var(--shadow);
            text-decoration: none;
            display: flex;
            flex-direction: column;
        }
        
        .book-cover {
            height: 200px;
            background: linear-gradient(135deg, var(--bg-cream) 0%, var(--secondary) 100%);
            display: flex;
            align-items: center;
            justify-content: center;
            position: relative;
            overflow: hidden;
        }
        
        .book-cover::before {
            content: '';
            position: absolute;
            top: -50%;
            left: -50%;
            width: 200%;
            height: 200%;
            background: linear-gradient(45deg, transparent 40%, rgba(255,255,255,0.4) 50%, transparent 60%);
            animation: shimmer 3s infinite;
        }
        
        @keyframes shimmer {
            0% { transform: translateX(-100%) rotate(45deg); }
            100% { transform: translateX(100%) rotate(45deg); }
        }
        
        .book-cover-icon {
            font-size: 70px;
            opacity: 0.8;
        }
        
        .book-badge {
            position: absolute;
            top: 15px;
            right: 15px;
            background: var(--accent);
            color: white;
            padding: 5px 14px;
            border-radius: 12px;
            font-size: 12px;
            font-weight: 600;
        }
        
        .book-badge-new {
            background: var(--gold);
            color: var(--text-dark);
        }
        
        .book-info {
            padding: 20px;
            flex: 1;
            display: flex;
            flex-direction: column;
        }
        
        .book-category-tag {
            display: inline-block;
            background: var(--bg-cream);
            color: var(--primary);
            padding: 4px 12px;
            border-radius: 10px;
            font-size: 12px;
            margin-bottom: 10px;
            width: fit-content;
        }
        
        .book-title {
            font-family: 'Noto Serif SC', serif;
            font-size: 17px;
            font-weight: 600;
            color: var(--text-dark);
            margin-bottom: 8px;
            display: -webkit-box;
            -webkit-line-clamp: 2;
            -webkit-box-orient: vertical;
            overflow: hidden;
            line-height: 1.4;
        }
        
        .book-author {
            font-size: 14px;
            color: var(--text-muted);
            margin-bottom: 10px;
        }
        
        .book-desc {
            font-size: 13px;
            color: var(--text-muted);
            line-height: 1.6;
            display: -webkit-box;
            -webkit-line-clamp: 2;
            -webkit-box-orient: vertical;
            overflow: hidden;
            flex: 1;
        }
        
        .book-footer {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-top: 15px;
            padding-top: 15px;
            border-top: 1px solid #eee;
        }
        
        .book-price {
            font-size: 22px;
            font-weight: 700;
            color: var(--accent);
        }
        
        .book-price span {
            font-size: 14px;
            font-weight: normal;
        }
        
        .add-cart-btn {
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-light) 100%);
            color: white;
            padding: 10px 18px;
            border-radius: 25px;
            font-size: 14px;
            font-weight: 500;
            transition: all 0.3s;
            border: none;
            cursor: pointer;
        }
        
        .add-cart-btn:hover {
            background: linear-gradient(135deg, var(--accent) 0%, #E91E63 100%);
            transform: scale(1.05);
        }
        
        /* Quantity modal */
        .modal-overlay {
            position: fixed;
            inset: 0;
            background: rgba(0,0,0,0.5);
            z-index: 2000;
            display: flex;
            align-items: center;
            justify-content: center;
            opacity: 0;
            visibility: hidden;
            transition: all 0.3s;
        }
        
        .modal-overlay.show {
            opacity: 1;
            visibility: visible;
        }
        
        .modal-content {
            background: white;
            border-radius: 20px;
            padding: 30px;
            width: 90%;
            max-width: 400px;
            transform: scale(0.9);
            transition: transform 0.3s;
            box-shadow: 0 20px 60px rgba(0,0,0,0.3);
        }
        
        .modal-overlay.show .modal-content {
            transform: scale(1);
        }
        
        .modal-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-bottom: 25px;
            padding-bottom: 15px;
            border-bottom: 2px solid var(--bg-cream);
        }
        
        .modal-title {
            font-family: 'Noto Serif SC', serif;
            font-size: 20px;
            color: var(--text-dark);
        }
        
        .modal-close {
            width: 36px;
            height: 36px;
            border: none;
            background: var(--bg-cream);
            border-radius: 50%;
            font-size: 18px;
            cursor: pointer;
            transition: all 0.3s;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        
        .modal-close:hover {
            background: var(--accent);
            color: white;
            transform: rotate(90deg);
        }
        
        .modal-book {
            display: flex;
            gap: 15px;
            margin-bottom: 25px;
            padding: 15px;
            background: var(--bg-cream);
            border-radius: 12px;
        }
        
        .modal-book-cover {
            width: 80px;
            height: 100px;
            background: linear-gradient(135deg, var(--secondary) 0%, var(--primary-light) 100%);
            border-radius: 10px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 40px;
            flex-shrink: 0;
        }
        
        .modal-book-info {
            flex: 1;
        }
        
        .modal-book-title {
            font-family: 'Noto Serif SC', serif;
            font-size: 16px;
            font-weight: 600;
            color: var(--text-dark);
            margin-bottom: 8px;
            display: -webkit-box;
            -webkit-line-clamp: 2;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }
        
        .modal-book-author {
            font-size: 13px;
            color: var(--text-muted);
            margin-bottom: 8px;
        }
        
        .modal-book-price {
            font-size: 22px;
            font-weight: 700;
            color: var(--accent);
        }
        
        .modal-book-price span {
            font-size: 14px;
        }
        
        .modal-section {
            margin-bottom: 25px;
        }
        
        .modal-label {
            font-size: 14px;
            font-weight: 500;
            color: var(--text-dark);
            margin-bottom: 12px;
        }
        
        .quantity-selector {
            display: flex;
            align-items: center;
            justify-content: center;
            background: var(--bg-cream);
            border-radius: 15px;
            padding: 8px;
            gap: 8px;
        }
        
        .qty-btn {
            width: 44px;
            height: 44px;
            border: none;
            border-radius: 12px;
            background: white;
            color: var(--text-dark);
            font-size: 22px;
            cursor: pointer;
            transition: all 0.3s;
            display: flex;
            align-items: center;
            justify-content: center;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }
        
        .qty-btn:hover {
            transform: scale(1.1);
        }
        
        .qty-btn:active {
            transform: scale(0.95);
        }
        
        .qty-btn.minus:hover {
            background: var(--accent);
            color: white;
        }
        
        .qty-btn.plus:hover {
            background: var(--success);
            color: white;
        }
        
        .qty-input {
            width: 70px;
            height: 44px;
            border: none;
            background: white;
            border-radius: 12px;
            text-align: center;
            font-size: 20px;
            font-weight: 600;
            font-family: 'Noto Sans SC', sans-serif;
            color: var(--text-dark);
            box-shadow: inset 0 2px 5px rgba(0,0,0,0.08);
        }
        
        .qty-input:focus {
            outline: none;
            box-shadow: 0 0 0 2px var(--primary);
        }
        
        .modal-total {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 20px;
            background: linear-gradient(135deg, var(--bg-cream) 0%, #fff 100%);
            border-radius: 12px;
            margin-bottom: 25px;
        }
        
        .total-label {
            font-size: 15px;
            color: var(--text-muted);
        }
        
        .total-value {
            font-size: 26px;
            font-weight: 700;
            color: var(--accent);
        }
        
        .total-value span {
            font-size: 16px;
        }
        
        .modal-actions {
            display: flex;
            gap: 12px;
        }
        
        .modal-btn {
            flex: 1;
            padding: 14px;
            border-radius: 12px;
            font-size: 15px;
            font-weight: 600;
            font-family: 'Noto Sans SC', sans-serif;
            cursor: pointer;
            transition: all 0.3s;
            border: none;
        }
        
        .modal-btn-cancel {
            background: var(--bg-cream);
            color: var(--text-dark);
        }
        
        .modal-btn-cancel:hover {
            background: #e0d6c8;
        }
        
        .modal-btn-confirm {
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-light) 100%);
            color: white;
        }
        
        .modal-btn-confirm:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 20px rgba(139, 69, 19, 0.3);
        }
        
        /* Empty state */
        .empty-state {
            text-align: center;
            padding: 80px 20px;
            grid-column: 1 / -1;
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
        
        .empty-text {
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
        }
        
        /* Pagination */
        .pagination {
            display: flex;
            justify-content: center;
            align-items: center;
            gap: 8px;
            margin-top: 50px;
            padding: 30px;
            background: white;
            border-radius: 20px;
            box-shadow: var(--shadow);
        }
        
        .pagination-btn {
            padding: 10px 18px;
            border-radius: 12px;
            text-decoration: none;
            color: var(--text-dark);
            background: var(--bg-cream);
            transition: all 0.3s;
            font-size: 14px;
        }
        
        .pagination-btn:hover {
            background: var(--secondary);
            color: white;
        }
        
        .pagination-btn.disabled {
            opacity: 0.5;
            cursor: not-allowed;
        }
        
        .pagination-btn.current {
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-light) 100%);
            color: white;
        }
        
        /* Toast notification */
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
        
        /* Responsive */
        @media (max-width: 768px) {
            .nav-links { display: none; }
            .page-title { font-size: 28px; }
            .filter-section { padding: 20px; }
            .category-tab { padding: 8px 16px; font-size: 13px; }
            .books-grid { grid-template-columns: repeat(auto-fill, minmax(160px, 1fr)); gap: 15px; }
            .book-cover { height: 150px; }
            .book-cover-icon { font-size: 50px; }
            .book-info { padding: 15px; }
            .book-title { font-size: 15px; }
            .book-price { font-size: 18px; }
            .add-cart-btn { padding: 8px 14px; font-size: 12px; }
            .pagination { flex-wrap: wrap; gap: 5px; }
            .pagination-btn { padding: 8px 12px; font-size: 12px; }
            /* Mobile search area */
            .advanced-search-section { flex-direction: column; }
            .search-field { width: 100%; }
        }
        
        /* ===== Advanced search ===== */
        .advanced-search-section {
            background: linear-gradient(135deg, #fff9f0 0%, #fff5e6 100%);
            border-radius: 16px;
            padding: 20px;
            margin-top: 20px;
            border: 2px dashed var(--secondary);
        }
        
        .search-toggle {
            display: flex;
            align-items: center;
            justify-content: space-between;
            cursor: pointer;
            user-select: none;
        }
        
        .search-toggle-left {
            display: flex;
            align-items: center;
            gap: 8px;
            color: var(--primary);
            font-weight: 600;
        }
        
        .search-toggle-icon {
            font-size: 20px;
            transition: transform 0.3s;
        }
        
        .search-toggle.open .search-toggle-icon {
            transform: rotate(180deg);
        }
        
        .search-toggle-arrow {
            color: var(--text-muted);
            font-size: 12px;
            transition: transform 0.3s;
        }
        
        .search-toggle.open .search-toggle-arrow {
            transform: rotate(180deg);
        }
        
        .advanced-search-form {
            display: none;
            margin-top: 20px;
            padding-top: 20px;
            border-top: 1px solid #e8dcc8;
        }
        
        .advanced-search-form.show {
            display: block;
            animation: slideDown 0.3s ease-out;
        }
        
        @keyframes slideDown {
            from { opacity: 0; transform: translateY(-10px); }
            to { opacity: 1; transform: translateY(0); }
        }
        
        .search-fields-row {
            display: flex;
            flex-wrap: wrap;
            gap: 15px;
            margin-bottom: 20px;
        }
        
        .search-field {
            flex: 1;
            min-width: 180px;
        }
        
        .search-field label {
            display: block;
            font-size: 13px;
            color: var(--text-muted);
            margin-bottom: 6px;
            font-weight: 500;
        }
        
        .search-field input,
        .search-field select {
            width: 100%;
            padding: 10px 14px;
            border: 2px solid #e8dcc8;
            border-radius: 10px;
            font-size: 14px;
            font-family: 'Noto Sans SC', sans-serif;
            color: var(--text-dark);
            background: white;
            transition: all 0.3s;
        }
        
        .search-field input:focus,
        .search-field select:focus {
            outline: none;
            border-color: var(--primary);
            box-shadow: 0 0 0 3px rgba(139, 69, 19, 0.1);
        }
        
        .search-field input::placeholder {
            color: #b8a88a;
        }
        
        .search-actions {
            display: flex;
            gap: 10px;
            justify-content: flex-end;
        }
        
        .search-btn {
            padding: 10px 24px;
            border-radius: 25px;
            font-size: 14px;
            font-weight: 500;
            cursor: pointer;
            transition: all 0.3s;
            border: none;
            display: flex;
            align-items: center;
            gap: 6px;
        }
        
        .search-btn-primary {
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-light) 100%);
            color: white;
        }
        
        .search-btn-primary:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(139, 69, 19, 0.3);
        }
        
        .search-btn-secondary {
            background: white;
            color: var(--text-dark);
            border: 2px solid var(--secondary);
        }
        
        .search-btn-secondary:hover {
            background: var(--bg-cream);
        }
        
        /* ===== Search results modal ===== */
        .search-results-overlay {
            position: fixed;
            inset: 0;
            background: rgba(0,0,0,0.5);
            z-index: 3000;
            display: flex;
            align-items: flex-start;
            justify-content: center;
            padding-top: 80px;
            opacity: 0;
            visibility: hidden;
            transition: all 0.3s;
        }
        
        .search-results-overlay.show {
            opacity: 1;
            visibility: visible;
        }
        
        .search-results-panel {
            background: white;
            border-radius: 20px;
            width: 90%;
            max-width: 700px;
            max-height: 70vh;
            overflow: hidden;
            transform: translateY(-20px);
            transition: transform 0.3s;
            box-shadow: 0 25px 60px rgba(0,0,0,0.3);
        }
        
        .search-results-overlay.show .search-results-panel {
            transform: translateY(0);
        }
        
        .search-results-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 20px 25px;
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-light) 100%);
            color: white;
        }
        
        .search-results-title {
            font-family: 'Noto Serif SC', serif;
            font-size: 18px;
            display: flex;
            align-items: center;
            gap: 10px;
        }
        
        .search-results-count {
            background: rgba(255,255,255,0.2);
            padding: 4px 12px;
            border-radius: 12px;
            font-size: 13px;
        }
        
        .search-results-close {
            width: 36px;
            height: 36px;
            border: none;
            background: rgba(255,255,255,0.2);
            border-radius: 50%;
            color: white;
            font-size: 18px;
            cursor: pointer;
            transition: all 0.3s;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        
        .search-results-close:hover {
            background: rgba(255,255,255,0.3);
            transform: rotate(90deg);
        }
        
        .search-results-body {
            max-height: 500px;
            overflow-y: auto;
            padding: 15px;
        }
        
        .search-result-item {
            display: flex;
            gap: 15px;
            padding: 15px;
            border-radius: 12px;
            cursor: pointer;
            transition: all 0.3s;
            border: 2px solid transparent;
        }
        
        .search-result-item:hover {
            background: var(--bg-cream);
            border-color: var(--secondary);
        }
        
        .search-result-item:active {
            transform: scale(0.98);
        }
        
        .search-result-cover {
            width: 60px;
            height: 80px;
            background: linear-gradient(135deg, var(--bg-cream) 0%, var(--secondary) 100%);
            border-radius: 8px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 28px;
            flex-shrink: 0;
        }
        
        .search-result-info {
            flex: 1;
            min-width: 0;
        }
        
        .search-result-title {
            font-family: 'Noto Serif SC', serif;
            font-size: 15px;
            font-weight: 600;
            color: var(--text-dark);
            margin-bottom: 6px;
            display: -webkit-box;
            -webkit-line-clamp: 1;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }
        
        .search-result-author {
            font-size: 13px;
            color: var(--text-muted);
            margin-bottom: 6px;
        }
        
        .search-result-desc {
            font-size: 12px;
            color: var(--text-muted);
            display: -webkit-box;
            -webkit-line-clamp: 2;
            -webkit-box-orient: vertical;
            overflow: hidden;
            margin-bottom: 8px;
        }
        
        .search-result-footer {
            display: flex;
            align-items: center;
            justify-content: space-between;
        }
        
        .search-result-category {
            background: var(--bg-cream);
            color: var(--primary);
            padding: 3px 10px;
            border-radius: 8px;
            font-size: 11px;
        }
        
        .search-result-price {
            font-size: 16px;
            font-weight: 700;
            color: var(--accent);
        }
        
        .search-results-empty {
            text-align: center;
            padding: 60px 20px;
            color: var(--text-muted);
        }
        
        .search-results-empty-icon {
            font-size: 60px;
            margin-bottom: 15px;
            opacity: 0.5;
        }
        
        /* ===== Loading state ===== */
        .search-loading {
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 40px;
            color: var(--text-muted);
        }
        
        .loading-spinner {
            width: 30px;
            height: 30px;
            border: 3px solid var(--bg-cream);
            border-top-color: var(--primary);
            border-radius: 50%;
            animation: spin 0.8s linear infinite;
            margin-right: 10px;
        }
        
        @keyframes spin {
            to { transform: rotate(360deg); }
        }
        
        /* ===== Highlight effect ===== */
        .book-card.highlighted {
            animation: highlightPulse 0.5s cubic-bezier(0.4, 0, 0.2, 1) forwards;
            box-shadow: 0 0 0 3px var(--gold), 0 8px 25px rgba(218, 165, 32, 0.4) !important;
            z-index: 100;
            position: relative;
        }
        
        @keyframes highlightPulse {
            0% { 
                box-shadow: 0 0 0 3px var(--gold), 0 0 0 0 rgba(218, 165, 32, 0.5);
                transform: scale(1);
            }
            40% { 
                box-shadow: 0 0 0 3px var(--gold), 0 0 15px 8px rgba(218, 165, 32, 0.3);
                transform: scale(1.02);
            }
            100% { 
                box-shadow: 0 0 0 3px rgba(218, 165, 32, 0.4), 0 0 0 0 rgba(218, 165, 32, 0);
                transform: scale(1);
            }
        }
        
        .highlight-indicator {
            position: fixed;
            top: 50%;
            left: 50%;
            transform: translate(-50%, -50%);
            background: var(--gold);
            color: var(--text-dark);
            padding: 12px 24px;
            border-radius: 25px;
            font-size: 14px;
            font-weight: 600;
            z-index: 9999;
            opacity: 0;
            pointer-events: none;
            box-shadow: 0 8px 25px rgba(218, 165, 32, 0.4);
        }
        
        .highlight-indicator.show {
            animation: indicatorShow 0.5s ease-out forwards;
        }
        
        @keyframes indicatorShow {
            0% { opacity: 0; transform: translate(-50%, -50%) scale(0.9); }
            30% { opacity: 1; transform: translate(-50%, -50%) scale(1); }
            70% { opacity: 1; }
            100% { opacity: 0; transform: translate(-50%, -60%) scale(1); }
        }
        
        /* ===== Search status indicator ===== */
        .search-status {
            display: none;
            align-items: center;
            gap: 8px;
            padding: 8px 16px;
            background: var(--bg-cream);
            border-radius: 20px;
            font-size: 13px;
            color: var(--primary);
        }
        
        .search-status.show {
            display: flex;
            animation: fadeIn 0.3s;
        }
        
        @keyframes fadeIn {
            from { opacity: 0; }
            to { opacity: 1; }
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
                <a href="${pageContext.request.contextPath}/books" class="active">Bookstore</a>
                <a href="${pageContext.request.contextPath}/cart.jsp">Cart</a>
                <a href="${pageContext.request.contextPath}/myorders">My Orders</a>
            </div>
            
            <div class="nav-actions">
                <a href="${pageContext.request.contextPath}/cart.jsp" class="nav-btn nav-btn-cart">🛒 Cart</a>
                <% if (session.getAttribute("user") == null) { %>
                    <a href="${pageContext.request.contextPath}/login.jsp" class="nav-btn nav-btn-outline">Login</a>
                <% } else { %>
                    <span class="user-greeting">📖 <%= username %></span>
                    <a href="${pageContext.request.contextPath}/logout" class="nav-btn nav-btn-outline">Logout</a>
                <% } %>
            </div>
        </div>
    </nav>
    
    <!-- Page header -->
    <div class="page-header">
        <h1 class="page-title">📚 Bookstore</h1>
        <p class="page-subtitle">Discover infinite wonders, starting with reading</p>
    </div>
    
    <!-- Main container -->
    <div class="main-container">
        <!-- Error banner -->
        <% if (errorMsg != null && !errorMsg.isEmpty()) { %>
        <div class="error-banner">
            <span>⚠️</span>
            <span><%= errorMsg %></span>
        </div>
        <% } %>
        
        <!-- Category filter -->
        <div class="filter-section">
            <div class="filter-header">
                <span class="filter-title">📂 Categories</span>
                <span class="filter-count"><%= pageUtil.getTotalCount() %> books total</span>
                <span class="search-status" id="searchStatus">
                    <span>🔍</span>
                    <span id="searchStatusText">Searching...</span>
                </span>
            </div>
            <div class="category-tabs">
                <a href="${pageContext.request.contextPath}/books" class="category-tab <%= "全部".equals(curCat) ? "active" : "" %>">All</a>
                <% for(String c : categories) { %>
                <a href="${pageContext.request.contextPath}/books?category=<%= c %>" class="category-tab <%= c.equals(curCat) ? "active" : "" %>"><%= c %></a>
                <% } %>
            </div>
            
            <!-- Advanced search -->
            <div class="advanced-search-section">
                <div class="search-toggle" onclick="toggleAdvancedSearch()">
                    <div class="search-toggle-left">
                        <span>🔎</span>
                        <span>Advanced Search</span>
                    </div>
                    <div style="display: flex; align-items: center; gap: 8px;">
                        <span style="font-size: 12px; color: var(--text-muted);">Title / Author / Desc / Category</span>
                        <span class="search-toggle-arrow">▼</span>
                    </div>
                </div>
                <div class="advanced-search-form" id="advancedSearchForm">
                    <div class="search-fields-row">
                        <div class="search-field">
                            <label>Title</label>
                            <input type="text" id="searchTitle" placeholder="Enter title keyword">
                        </div>
                        <div class="search-field">
                            <label>Author</label>
                            <input type="text" id="searchAuthor" placeholder="Enter author name">
                        </div>
                        <div class="search-field">
                            <label>Description</label>
                            <input type="text" id="searchDescription" placeholder="Enter description">
                        </div>
                        <div class="search-field">
                            <label>Category</label>
                            <select id="searchCategory">
                                <option value="">All Categories</option>
                                <% for(String c : categories) { %>
                                <option value="<%= c %>"><%= c %></option>
                                <% } %>
                            </select>
                        </div>
                    </div>
                    <div class="search-actions">
                        <button type="button" class="search-btn search-btn-secondary" onclick="clearSearch()">
                            <span>↺</span> Reset
                        </button>
                        <button type="button" class="search-btn search-btn-primary" onclick="performAdvancedSearch()">
                            <span>🔍</span> Search
                        </button>
                    </div>
                </div>
            </div>
        </div>
        
        <!-- Books grid -->
        <div class="books-grid">
            <% if (bookList == null || bookList.isEmpty()) { %>
            <div class="empty-state">
                <div class="empty-icon">📚</div>
                <h3 class="empty-title">No Books Found</h3>
                <p class="empty-text">No books in this category. Check back later!</p>
                <a href="${pageContext.request.contextPath}/books" class="empty-btn">View All Books</a>
            </div>
            <% } else { %>
            
            <%
            String[] badges = {"Hot", "New", "Pick", "Trend", "Flash", "Classic", "Select", "Premier"};
            int badgeIdx = 0;
            for(Book b : bookList) {
                if(b != null) {
                    String badgeClass = badgeIdx % 2 == 0 ? "book-badge" : "book-badge book-badge-new";
                    String badge = badges[badgeIdx % badges.length];
                    String title = b.getTitle() != null ? b.getTitle().replace("'", "\\'") : "Untitled";
                    String author = b.getAuthor() != null ? b.getAuthor().replace("'", "\\'") : "Unknown";
                    // Generate unique index for each book
                    String bookIndex = "book_" + b.getId();
            %>
            <div class="book-card" data-book-id="<%= b.getId() %>" data-book-index="<%= bookIndex %>" id="<%= bookIndex %>" onclick="addToCart(<%= b.getId() %>, '<%= title %>', <%= b.getPrice() %>, '<%= author %>')">
                <div class="book-cover">
                    <span class="book-cover-icon">📚</span>
                    <span class="<%= badgeClass %>"><%= badge %></span>
                </div>
                <div class="book-info">
                    <span class="book-category-tag"><%= b.getCategory() != null ? b.getCategory() : "Uncategorized" %></span>
                    <div class="book-title"><%= b.getTitle() != null ? b.getTitle() : "Untitled" %></div>
                    <div class="book-author">📝 <%= b.getAuthor() != null ? b.getAuthor() : "Unknown" %></div>
                    <div class="book-desc"><%= b.getDescription() != null ? b.getDescription() : "No description" %></div>
                    <div class="book-footer">
                        <span class="book-price"><span>¥</span><%= String.format("%.0f", b.getPrice()) %></span>
                        <button class="add-cart-btn" onclick="event.stopPropagation(); addToCart(<%= b.getId() %>, '<%= title %>', <%= b.getPrice() %>, '<%= author %>')">Add to Cart</button>
                    </div>
                </div>
            </div>
            <% badgeIdx++; } } %>
            <% } %>
        </div>
        
        <!-- Pagination -->
        <% if (pageUtil.getTotalPages() > 1) { %>
        <div class="pagination">
            <% if (pageUtil.hasPrev()) { %>
            <a href="${pageContext.request.contextPath}/books?category=<%= catParam %>&page=<%= pageUtil.getPrevPage() %>" class="pagination-btn">« Previous</a>
            <% } else { %>
            <span class="pagination-btn disabled">« Previous</span>
            <% } %>

            <% for(int i = 1; i <= pageUtil.getTotalPages(); i++) { %>
            <a href="${pageContext.request.contextPath}/books?category=<%= catParam %>&page=<%= i %>" class="pagination-btn <%= i == pageUtil.getCurrentPage() ? "current" : "" %>"><%= i %></a>
            <% } %>

            <% if (pageUtil.hasNext()) { %>
            <a href="${pageContext.request.contextPath}/books?category=<%= catParam %>&page=<%= pageUtil.getNextPage() %>" class="pagination-btn">Next »</a>
            <% } else { %>
            <span class="pagination-btn disabled">Next »</span>
            <% } %>
        </div>
        <% } %>
    </div>
    
    <!-- Quantity modal -->
    <div class="modal-overlay" id="quantityModal">
        <div class="modal-content">
            <div class="modal-header">
                <h3 class="modal-title">📚 Select Quantity</h3>
                <button class="modal-close" onclick="closeModal()">✕</button>
            </div>

            <div class="modal-book">
                <div class="modal-book-cover" id="modalCover">📖</div>
                <div class="modal-book-info">
                    <div class="modal-book-title" id="modalTitle">Book Title</div>
                    <div class="modal-book-author" id="modalAuthor">Author</div>
                    <div class="modal-book-price">
                        <span>¥</span><span id="modalPrice">0.00</span>
                    </div>
                </div>
            </div>

            <div class="modal-section">
                <div class="modal-label">Quantity</div>
                <div class="quantity-selector">
                    <button class="qty-btn minus" onclick="changeQuantity(-1)">−</button>
                    <input type="number" class="qty-input" id="modalQtyInput" value="1" min="1" max="99">
                    <button class="qty-btn plus" onclick="changeQuantity(1)">+</button>
                </div>
            </div>

            <div class="modal-total">
                <span class="total-label">Subtotal</span>
                <span class="total-value">
                    <span>¥</span><span id="modalSubtotal">0.00</span>
                </span>
            </div>

            <div class="modal-actions">
                <button class="modal-btn modal-btn-cancel" onclick="closeModal()">Cancel</button>
                <button class="modal-btn modal-btn-confirm" onclick="confirmAddToCart()">Confirm</button>
            </div>
        </div>
    </div>
    
    <!-- Toast notification -->
    <div class="toast" id="toast">
        <span class="toast-icon">✓</span>
        <span class="toast-text" id="toastText">Success</span>
    </div>

    <!-- Highlight indicator -->
    <div class="highlight-indicator" id="highlightIndicator">
        📍 Located target book
    </div>

    <!-- Search results modal -->
    <div class="search-results-overlay" id="searchResultsOverlay" onclick="closeSearchResults(event)">
        <div class="search-results-panel">
            <div class="search-results-header">
                <div class="search-results-title">
                    <span>🔍</span>
                    <span>Search Results</span>
                    <span class="search-results-count" id="searchResultsCount">0</span>
                </div>
                <button class="search-results-close" onclick="closeSearchResultsDirect()">✕</button>
            </div>
            <div class="search-results-body" id="searchResultsBody">
                <!-- Search results will be dynamically inserted -->
            </div>
        </div>
    </div>
    
    <script>
        var currentBookId = null;
        var currentPrice = 0;
        var csrfToken = '<%= csrfToken %>';
        var currentCategory = '<%= catParam %>';
        var currentPage = '<%= pageUtil.getCurrentPage() %>';
        
        // ===== Advanced Search =====
        var searchDebounceTimer = null;
        var currentHighlightedBook = null;
        
        // Toggle advanced search expand/collapse
        function toggleAdvancedSearch() {
            var form = document.getElementById('advancedSearchForm');
            var toggle = document.querySelector('.search-toggle');
            form.classList.toggle('show');
            toggle.classList.toggle('open');
        }
        
        // Clear search criteria
        function clearSearch() {
            document.getElementById('searchTitle').value = '';
            document.getElementById('searchAuthor').value = '';
            document.getElementById('searchDescription').value = '';
            document.getElementById('searchCategory').value = '';
            closeSearchResultsDirect();
        }
        
        // Execute advanced search
        function performAdvancedSearch() {
            var title = document.getElementById('searchTitle').value.trim();
            var author = document.getElementById('searchAuthor').value.trim();
            var description = document.getElementById('searchDescription').value.trim();
            var category = document.getElementById('searchCategory').value;
            
            // Check if any search condition is provided
            if (!title && !author && !description && !category) {
                showToast('Please enter at least one search condition');
                return;
            }
            
            // Show loading state
            showSearchLoading();
            
            // Build query params
            var params = new URLSearchParams();
            if (title) params.append('title', title);
            if (author) params.append('author', author);
            if (description) params.append('description', description);
            if (category) params.append('category', category);
            
            // Send Ajax request
            fetch('${pageContext.request.contextPath}/api/book/search?' + params.toString())
                .then(function(response) { return response.json(); })
                .then(function(result) {
                    hideSearchLoading();
                    if (result.success) {
                        displaySearchResults(result.data, result.total);
                    } else {
                        showToast(result.message || 'Search failed');
                    }
                })
                .catch(function(error) {
                    hideSearchLoading();
                    console.error('Search request failed:', error);
                    showToast('Search request failed. Please try again later.');
                });
        }
        
        // Show search loading state
        function showSearchLoading() {
            var statusEl = document.getElementById('searchStatus');
            var statusText = document.getElementById('searchStatusText');
            statusEl.classList.add('show');
            statusText.textContent = 'Searching...';
        }
        
        // Hide search loading state
        function hideSearchLoading() {
            var statusEl = document.getElementById('searchStatus');
            statusEl.classList.remove('show');
        }
        
        // Show search results modal
        function displaySearchResults(books, total) {
            var overlay = document.getElementById('searchResultsOverlay');
            var body = document.getElementById('searchResultsBody');
            var countEl = document.getElementById('searchResultsCount');
            
            countEl.textContent = total;
            
            if (!books || books.length === 0) {
                body.innerHTML = 
                    '<div class="search-results-empty">' +
                    '<div class="search-results-empty-icon">📚</div>' +
                    '<p>No matching books found</p>' +
                    '<p style="font-size: 13px; margin-top: 8px;">Try different keywords~</p>' +
                    '</div>';
            } else {
                var html = '';
                books.forEach(function(book) {
                    html += 
                        '<div class="search-result-item" onclick="locateBook(' + book.id + ', \'' + escapeQuotes(book.title) + '\')">' +
                        '<div class="search-result-cover">📖</div>' +
                        '<div class="search-result-info">' +
                        '<div class="search-result-title">' + escapeHtml(book.title) + '</div>' +
                        '<div class="search-result-author">📝 ' + escapeHtml(book.author) + '</div>' +
                        '<div class="search-result-desc">' + escapeHtml(book.description) + '</div>' +
                        '<div class="search-result-footer">' +
                        '<span class="search-result-category">' + escapeHtml(book.category) + '</span>' +
                        '<span class="search-result-price">¥' + book.price.toFixed(2) + '</span>' +
                        '</div></div></div>';
                });
                body.innerHTML = html;
            }
            
            overlay.classList.add('show');
        }
        
        // Close search results (click outside or button)
        function closeSearchResults(event) {
            if (event.target === document.getElementById('searchResultsOverlay')) {
                closeSearchResultsDirect();
            }
        }
        
        function closeSearchResultsDirect() {
            var overlay = document.getElementById('searchResultsOverlay');
            overlay.classList.remove('show');
        }
        
        // Locate and highlight book
        function locateBook(bookId, bookTitle) {
            closeSearchResultsDirect();
            
            // Clear previous highlight
            clearHighlight();
            
            // Find book card
            var bookCard = document.querySelector('[data-book-id="' + bookId + '"]');
            
            if (bookCard) {
                // Smooth scroll into view
                bookCard.scrollIntoView({
                    behavior: 'smooth',
                    block: 'center',
                    inline: 'nearest'
                });
                
                // Short delay for scroll to complete (150ms)
                requestAnimationFrame(function() {
                    requestAnimationFrame(function() {
                        // Add highlight immediately
                        bookCard.classList.add('highlighted');
                        currentHighlightedBook = bookCard;
                        
                        // Show location hint
                        showHighlightIndicator(bookTitle);
                        
                        // Remove highlight after 2s
                        setTimeout(function() {
                            bookCard.classList.remove('highlighted');
                            currentHighlightedBook = null;
                        }, 2000);
                    });
                });
            } else {
                showToast('This book is not on the current page');
            }
        }
        
        // Show highlight indicator
        function showHighlightIndicator(title) {
            var indicator = document.getElementById('highlightIndicator');
            indicator.querySelector('span:last-child') || (indicator.textContent = '📍 Located: ' + title);
            indicator.textContent = '📍 Located: ' + title;
            indicator.classList.remove('show');
            
            // Force repaint
            void indicator.offsetWidth;
            
            indicator.classList.add('show');
            
            setTimeout(function() {
                indicator.classList.remove('show');
            }, 1500);
        }
        
        // Clear highlight
        function clearHighlight() {
            var highlighted = document.querySelectorAll('.book-card.highlighted');
            highlighted.forEach(function(el) {
                el.classList.remove('highlighted');
            });
            currentHighlightedBook = null;
        }
        
        // HTML escape
        function escapeHtml(text) {
            if (!text) return '';
            var div = document.createElement('div');
            div.textContent = text;
            return div.innerHTML;
        }
        
        // Escape quotes
        function escapeQuotes(text) {
            if (!text) return '';
            return text.replace(/'/g, "\\'").replace(/"/g, '\\"');
        }
        
        // Enter triggers form submit
        document.addEventListener('DOMContentLoaded', function() {
            var inputs = document.querySelectorAll('.search-field input');
            inputs.forEach(function(input) {
                input.addEventListener('keydown', function(e) {
                    if (e.key === 'Enter') {
                        e.preventDefault();
                        performAdvancedSearch();
                    }
                });
            });
            
            // ESC closes modal
            document.addEventListener('keydown', function(e) {
                if (e.key === 'Escape') {
                    closeSearchResultsDirect();
                    var form = document.getElementById('advancedSearchForm');
                    if (form.classList.contains('show')) {
                        toggleAdvancedSearch();
                    }
                }
            });
        });
        
        function addToCart(bookId, bookTitle, price, author) {
            currentBookId = bookId;
            currentPrice = price;
            
            document.getElementById('modalTitle').textContent = bookTitle;
            document.getElementById('modalAuthor').textContent = author || 'Unknown';
            document.getElementById('modalPrice').textContent = price.toFixed(2);
            document.getElementById('modalQtyInput').value = 1;
            updateModalSubtotal();
            
            document.getElementById('quantityModal').classList.add('show');
        }
        
        function closeModal() {
            document.getElementById('quantityModal').classList.remove('show');
        }
        
        function changeQuantity(delta) {
            var input = document.getElementById('modalQtyInput');
            var qty = parseInt(input.value) + delta;
            
            if (qty < 1) qty = 1;
            if (qty > 99) {
                showToast('Maximum purchase quantity is 99');
                qty = 99;
            }
            
            input.value = qty;
            updateModalSubtotal();
        }
        
        function updateModalSubtotal() {
            var qty = parseInt(document.getElementById('modalQtyInput').value) || 1;
            var subtotal = qty * currentPrice;
            document.getElementById('modalSubtotal').textContent = subtotal.toFixed(2);
        }
        
        document.getElementById('modalQtyInput').addEventListener('input', function() {
            var qty = parseInt(this.value);
            if (isNaN(qty) || qty < 1) qty = 1;
            if (qty > 99) {
                qty = 99;
                this.value = 99;
                showToast('Maximum purchase quantity is 99');
            }
            updateModalSubtotal();
        });
        
        function confirmAddToCart() {
            var qty = parseInt(document.getElementById('modalQtyInput').value) || 1;
            closeModal();
            
            var url = '${pageContext.request.contextPath}/cart?action=add&id=' + currentBookId + '&quantity=' + qty + '&csrf_token=' + csrfToken;
            
            // Preserve list page state params
            if (currentCategory) {
                url += '&category=' + encodeURIComponent(currentCategory);
            }
            if (currentPage && currentPage !== '1') {
                url += '&page=' + currentPage;
            }
            
            window.location.href = url;
        }
        
        document.getElementById('quantityModal').addEventListener('click', function(e) {
            if (e.target === this) {
                closeModal();
            }
        });
        
        document.addEventListener('keydown', function(e) {
            if (e.key === 'Escape') {
                closeModal();
            }
        });
        
        function showToast(message) {
            var toast = document.getElementById('toast');
            document.getElementById('toastText').textContent = message;
            toast.classList.add('show');
            setTimeout(function() { toast.classList.remove('show'); }, 3000);
        }
        
        var urlParams = new URLSearchParams(window.location.search);
        if (urlParams.get('added') === 'true') {
            showToast('📚 Book added to cart');
        }
    </script>
</body>
</html>
