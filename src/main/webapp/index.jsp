<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.*, com.bookstore.entity.Book, com.bookstore.dao.BookDAO, com.bookstore.dao.OrderDAO" %>
<%
    // Get recommended books (top 6)
    BookDAO bookDao = new BookDAO();
    List<Book> recommendBooks = bookDao.findAll();
    if (recommendBooks == null) recommendBooks = new ArrayList<>();
    if (recommendBooks.size() > 6) recommendBooks = recommendBooks.subList(0, 6);
    
    // Get category list
    List<String> categories = bookDao.findAllCategories();
    if (categories == null) categories = new ArrayList<>();
    
    // Get stats data
    OrderDAO orderDao = new OrderDAO();
    int totalBooks = bookDao.getTotalCount();
    int totalOrders = orderDao.getOrderCount();
    double totalSales = orderDao.getTotalSales();
    
    // Get user info
    String username = "";
    if (session.getAttribute("user") != null) {
        com.bookstore.entity.User user = (com.bookstore.entity.User)session.getAttribute("user");
        username = user.getUsername();
    }
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Hanlin Bookstore - Discover the Beauty of Reading</title>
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
            --shadow: 0 4px 20px rgba(139, 69, 19, 0.15);
            --shadow-hover: 0 8px 30px rgba(139, 69, 19, 0.25);
        }
        
        body {
            font-family: 'Noto Sans SC', sans-serif;
            background: linear-gradient(135deg, var(--bg-cream) 0%, var(--bg-warm) 100%);
            min-height: 100vh;
            color: var(--text-dark);
            line-height: 1.6;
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
        
        .nav-links a:hover::after { width: 100%; }
        .nav-links a:hover { color: white; }
        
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
        
        .nav-btn-primary {
            background: var(--gold);
            color: var(--text-dark);
        }
        
        .nav-btn-primary:hover {
            background: #FFD700;
            transform: translateY(-2px);
        }
        
        .user-greeting {
            color: rgba(255,255,255,0.9);
            font-size: 14px;
        }
        
        /* Carousel */
        .carousel {
            position: relative;
            height: 420px;
            overflow: hidden;
            margin-bottom: 50px;
        }
        
        .carousel-track {
            display: flex;
            height: 100%;
            transition: transform 0.5s ease-in-out;
        }
        
        .carousel-slide {
            min-width: 100%;
            height: 100%;
            display: flex;
            align-items: center;
            position: relative;
        }
        
        .carousel-slide::before {
            content: '';
            position: absolute;
            inset: 0;
            background: linear-gradient(135deg, rgba(139,69,19,0.85) 0%, rgba(160,82,45,0.7) 100%);
            z-index: 1;
        }
        
        .carousel-bg-1 { background: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"><rect fill="%23D4A574" width="100" height="100"/></svg>') center/cover; }
        .carousel-bg-2 { background: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"><rect fill="%238B4513" width="100" height="100"/></svg>') center/cover; }
        .carousel-bg-3 { background: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"><rect fill="%23C41E3A" width="100" height="100"/></svg>') center/cover; }
        
        .carousel-content {
            position: relative;
            z-index: 2;
            max-width: 1400px;
            margin: 0 auto;
            padding: 0 5%;
            width: 100%;
            display: flex;
            align-items: center;
            gap: 60px;
        }
        
        .carousel-text { color: white; flex: 1; }
        
        .carousel-tag {
            display: inline-block;
            background: var(--gold);
            color: var(--text-dark);
            padding: 5px 15px;
            border-radius: 20px;
            font-size: 13px;
            font-weight: 500;
            margin-bottom: 15px;
        }
        
        .carousel-title {
            font-family: 'Noto Serif SC', serif;
            font-size: 42px;
            font-weight: 700;
            margin-bottom: 15px;
            line-height: 1.3;
        }
        
        .carousel-desc {
            font-size: 16px;
            opacity: 0.9;
            margin-bottom: 25px;
            max-width: 450px;
        }
        
        .carousel-btn {
            display: inline-block;
            background: white;
            color: var(--primary);
            padding: 12px 30px;
            border-radius: 30px;
            text-decoration: none;
            font-weight: 600;
            transition: all 0.3s;
        }
        
        .carousel-btn:hover {
            transform: translateY(-3px);
            box-shadow: 0 10px 30px rgba(0,0,0,0.2);
        }
        
        .carousel-book {
            width: 280px;
            height: 350px;
            background: linear-gradient(145deg, #fff 0%, #f5f0e6 100%);
            border-radius: 15px;
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            padding: 30px;
            box-shadow: 0 20px 60px rgba(0,0,0,0.3);
            transform: rotateY(-10deg) rotateX(5deg);
            transition: transform 0.5s;
        }
        
        .carousel-book:hover { transform: rotateY(0) rotateX(0); }
        
        .carousel-book-icon {
            font-size: 80px;
            margin-bottom: 20px;
        }
        
        .carousel-book-title {
            font-family: 'Noto Serif SC', serif;
            font-size: 20px;
            color: var(--text-dark);
            text-align: center;
            font-weight: 600;
        }
        
        .carousel-book-author {
            color: var(--text-muted);
            font-size: 14px;
            margin-top: 8px;
        }
        
        .carousel-dots {
            position: absolute;
            bottom: 30px;
            left: 50%;
            transform: translateX(-50%);
            display: flex;
            gap: 12px;
            z-index: 10;
        }
        
        .carousel-dot {
            width: 12px;
            height: 12px;
            border-radius: 50%;
            background: rgba(255,255,255,0.4);
            cursor: pointer;
            transition: all 0.3s;
        }
        
        .carousel-dot.active {
            background: var(--gold);
            transform: scale(1.2);
        }
        
        /* Main container */
        .main-container {
            max-width: 1400px;
            margin: 0 auto;
            padding: 0 5%;
        }
        
        /* Section header */
        .section-header {
            text-align: center;
            margin-bottom: 40px;
        }
        
        .section-tag {
            display: inline-block;
            background: linear-gradient(135deg, var(--secondary) 0%, var(--primary-light) 100%);
            color: white;
            padding: 5px 20px;
            border-radius: 20px;
            font-size: 13px;
            margin-bottom: 12px;
        }
        
        .section-title {
            font-family: 'Noto Serif SC', serif;
            font-size: 32px;
            color: var(--text-dark);
            margin-bottom: 10px;
        }
        
        .section-subtitle {
            color: var(--text-muted);
            font-size: 15px;
        }
        
        /* Category nav */
        .categories-section {
            margin-bottom: 60px;
        }
        
        .categories-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(150px, 1fr));
            gap: 20px;
        }
        
        .category-card {
            background: white;
            border-radius: 16px;
            padding: 30px 20px;
            text-align: center;
            text-decoration: none;
            transition: all 0.4s cubic-bezier(0.175, 0.885, 0.32, 1.275);
            box-shadow: var(--shadow);
            position: relative;
            overflow: hidden;
        }
        
        .category-card::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 4px;
            background: linear-gradient(90deg, var(--secondary), var(--gold));
            transform: scaleX(0);
            transition: transform 0.3s;
        }
        
        .category-card:hover::before { transform: scaleX(1); }
        
        .category-card:hover {
            transform: translateY(-8px);
            box-shadow: var(--shadow-hover);
        }
        
        .category-icon {
            font-size: 48px;
            margin-bottom: 15px;
            display: block;
        }
        
        .category-name {
            font-size: 16px;
            font-weight: 600;
            color: var(--text-dark);
        }
        
        .category-count {
            font-size: 13px;
            color: var(--text-muted);
            margin-top: 5px;
        }
        
        /* Recommended books */
        .recommend-section {
            margin-bottom: 60px;
        }
        
        .books-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
            gap: 30px;
        }
        
        .book-card {
            background: white;
            border-radius: 20px;
            overflow: hidden;
            transition: all 0.4s cubic-bezier(0.175, 0.885, 0.32, 1.275);
            box-shadow: var(--shadow);
            text-decoration: none;
            display: flex;
            flex-direction: column;
        }
        
        .book-card:hover {
            transform: translateY(-10px);
            box-shadow: var(--shadow-hover);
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
            background: linear-gradient(45deg, transparent 40%, rgba(255,255,255,0.3) 50%, transparent 60%);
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
            padding: 4px 12px;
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
            padding: 3px 12px;
            border-radius: 10px;
            font-size: 12px;
            margin-bottom: 10px;
            width: fit-content;
        }
        
        .book-title {
            font-family: 'Noto Serif SC', serif;
            font-size: 18px;
            font-weight: 600;
            color: var(--text-dark);
            margin-bottom: 8px;
            display: -webkit-box;
            -webkit-line-clamp: 2;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }
        
        .book-author {
            font-size: 14px;
            color: var(--text-muted);
            margin-bottom: 12px;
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
        
        .book-action {
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-light) 100%);
            color: white;
            padding: 10px 20px;
            border-radius: 25px;
            font-size: 14px;
            font-weight: 500;
            transition: all 0.3s;
        }
        
        .book-card:hover .book-action {
            background: linear-gradient(135deg, var(--accent) 0%, #E91E63 100%);
        }
        
        /* Bestseller */
        .bestseller-section {
            margin-bottom: 60px;
        }
        
        .bestseller-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
            gap: 25px;
        }
        
        .bestseller-card {
            background: white;
            border-radius: 16px;
            padding: 25px;
            display: flex;
            gap: 20px;
            align-items: center;
            transition: all 0.3s;
            box-shadow: var(--shadow);
            text-decoration: none;
        }
        
        .bestseller-card:hover {
            transform: translateX(10px);
            box-shadow: var(--shadow-hover);
        }
        
        .bestseller-rank {
            width: 50px;
            height: 50px;
            background: linear-gradient(135deg, var(--gold) 0%, #FFD700 100%);
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 24px;
            font-weight: 700;
            color: var(--text-dark);
            flex-shrink: 0;
        }
        
        .bestseller-rank.top-1 {
            background: linear-gradient(135deg, #FFD700 0%, #FFA500 100%);
            font-size: 28px;
        }
        
        .bestseller-rank.top-2 {
            background: linear-gradient(135deg, #C0C0C0 0%, #A8A8A8 100%);
        }
        
        .bestseller-rank.top-3 {
            background: linear-gradient(135deg, #CD7F32 0%, #B87333 100%);
            color: white;
        }
        
        .bestseller-info { flex: 1; }
        
        .bestseller-title {
            font-weight: 600;
            color: var(--text-dark);
            margin-bottom: 5px;
            font-size: 15px;
        }
        
        .bestseller-author {
            font-size: 13px;
            color: var(--text-muted);
        }
        
        .bestseller-price {
            font-weight: 700;
            color: var(--accent);
            font-size: 18px;
        }
        
        /* DTD interactive component */
        .dtd-section {
            margin-bottom: 60px;
            padding: 40px;
            background: white;
            border-radius: 24px;
            box-shadow: var(--shadow);
        }
        
        .dtd-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-bottom: 30px;
        }
        
        .dtd-title {
            display: flex;
            align-items: center;
            gap: 15px;
        }
        
        .dtd-title-icon {
            width: 50px;
            height: 50px;
            background: linear-gradient(135deg, var(--accent) 0%, #E91E63 100%);
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 24px;
        }
        
        .dtd-title h2 {
            font-family: 'Noto Serif SC', serif;
            font-size: 24px;
            color: var(--text-dark);
        }
        
        .dtd-title p {
            font-size: 14px;
            color: var(--text-muted);
        }
        
        .dtd-actions {
            display: flex;
            gap: 10px;
        }
        
        .dtd-btn {
            padding: 8px 16px;
            border-radius: 8px;
            font-size: 13px;
            cursor: pointer;
            transition: all 0.3s;
            border: none;
            background: var(--bg-cream);
            color: var(--text-dark);
        }
        
        .dtd-btn:hover {
            background: var(--secondary);
            color: white;
        }
        
        .dtd-btn.active {
            background: var(--primary);
            color: white;
        }
        
        /* DTD tree */
        .dtd-tree {
            font-family: 'Consolas', 'Monaco', monaco, monospace;
            font-size: 14px;
            line-height: 1.8;
            background: linear-gradient(135deg, #1a1a2e 0%, #16213e 100%);
            border-radius: 16px;
            padding: 25px 30px;
            color: #e0e0e0;
            overflow-x: auto;
        }
        
        .dtd-node {
            position: relative;
            padding-left: 20px;
        }
        
        .dtd-node::before {
            content: '';
            position: absolute;
            left: 0;
            top: 0;
            height: 100%;
            width: 1px;
            background: rgba(255,255,255,0.15);
        }
        
        .dtd-element {
            position: relative;
            cursor: pointer;
            transition: all 0.3s;
            padding: 8px 15px;
            border-radius: 8px;
            margin: 4px 0;
            user-select: none;
        }
        
        .dtd-element:hover {
            background: rgba(255,255,255,0.1);
            transform: translateX(5px);
        }
        
        .dtd-element.active {
            background: rgba(255,255,255,0.15);
        }
        
        .dtd-element .toggle {
            position: absolute;
            left: -20px;
            top: 50%;
            transform: translateY(-50%);
            width: 16px;
            height: 16px;
            display: flex;
            align-items: center;
            justify-content: center;
            color: var(--gold);
            font-size: 10px;
            transition: transform 0.3s;
        }
        
        .dtd-element.collapsed .toggle {
            transform: translateY(-50%) rotate(-90deg);
        }
        
        .dtd-element .tag-name {
            color: #ff6b6b;
            font-weight: 600;
        }
        
        .dtd-element .attr-name {
            color: #feca57;
        }
        
        .dtd-element .attr-value {
            color: #48dbfb;
        }
        
        .dtd-element .node-count {
            color: #1dd1a1;
            font-size: 12px;
            margin-left: 8px;
        }
        
        .dtd-element .node-icon {
            margin-right: 8px;
        }
        
        /* Child node container */
        .dtd-children {
            padding-left: 25px;
            border-left: 1px dashed rgba(255,255,255,0.1);
            margin-left: 8px;
            transition: all 0.4s ease-out;
            overflow: hidden;
        }
        
        .dtd-element.collapsed + .dtd-children {
            display: none;
        }
        
        /* Node detail panel */
        .dtd-detail {
            position: fixed;
            top: 100px;
            right: 30px;
            width: 320px;
            background: white;
            border-radius: 16px;
            box-shadow: 0 20px 60px rgba(0,0,0,0.3);
            z-index: 1001;
            opacity: 0;
            visibility: hidden;
            transform: translateX(50px);
            transition: all 0.4s cubic-bezier(0.175, 0.885, 0.32, 1.275);
        }
        
        .dtd-detail.show {
            opacity: 1;
            visibility: visible;
            transform: translateX(0);
        }
        
        .dtd-detail-header {
            padding: 20px;
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-light) 100%);
            color: white;
            border-radius: 16px 16px 0 0;
            display: flex;
            align-items: center;
            justify-content: space-between;
        }
        
        .dtd-detail-title {
            display: flex;
            align-items: center;
            gap: 12px;
        }
        
        .dtd-detail-title .icon {
            width: 40px;
            height: 40px;
            background: rgba(255,255,255,0.2);
            border-radius: 10px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 20px;
        }
        
        .dtd-detail-title h3 {
            font-size: 16px;
            font-weight: 600;
        }
        
        .dtd-detail-title span {
            font-size: 12px;
            opacity: 0.8;
        }
        
        .dtd-detail-close {
            width: 30px;
            height: 30px;
            background: rgba(255,255,255,0.2);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            transition: all 0.3s;
        }
        
        .dtd-detail-close:hover {
            background: rgba(255,255,255,0.3);
            transform: rotate(90deg);
        }
        
        .dtd-detail-body {
            padding: 20px;
        }
        
        .dtd-detail-stats {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 15px;
            margin-bottom: 20px;
        }
        
        .dtd-stat {
            background: var(--bg-cream);
            border-radius: 12px;
            padding: 15px;
            text-align: center;
        }
        
        .dtd-stat-value {
            font-size: 24px;
            font-weight: 700;
            color: var(--accent);
        }
        
        .dtd-stat-label {
            font-size: 12px;
            color: var(--text-muted);
        }
        
        .dtd-detail-desc {
            font-size: 14px;
            color: var(--text-muted);
            line-height: 1.6;
            margin-bottom: 20px;
        }
        
        .dtd-detail-actions {
            display: flex;
            gap: 10px;
        }
        
        .dtd-action-btn {
            flex: 1;
            padding: 12px;
            border-radius: 10px;
            text-align: center;
            text-decoration: none;
            font-size: 14px;
            font-weight: 500;
            transition: all 0.3s;
            cursor: pointer;
            border: none;
        }
        
        .dtd-action-btn.primary {
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-light) 100%);
            color: white;
        }
        
        .dtd-action-btn.primary:hover {
            transform: translateY(-2px);
            box-shadow: var(--shadow);
        }
        
        .dtd-action-btn.secondary {
            background: var(--bg-cream);
            color: var(--text-dark);
        }
        
        .dtd-action-btn.secondary:hover {
            background: var(--secondary);
            color: white;
        }
        
        /* Overlay */
        .dtd-overlay {
            position: fixed;
            inset: 0;
            background: rgba(0,0,0,0.3);
            z-index: 1000;
            opacity: 0;
            visibility: hidden;
            transition: all 0.3s;
        }
        
        .dtd-overlay.show {
            opacity: 1;
            visibility: visible;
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
            transform: translateX(200%);
            transition: transform 0.4s cubic-bezier(0.175, 0.885, 0.32, 1.275);
        }
        
        .toast.show { transform: translateX(0); }
        .toast-icon { font-size: 24px; }
        .toast-text { font-size: 14px; color: var(--text-dark); }
        
        /* Tooltip */
        .dtd-tooltip {
            position: absolute;
            background: rgba(0,0,0,0.85);
            color: white;
            padding: 8px 14px;
            border-radius: 8px;
            font-size: 13px;
            white-space: nowrap;
            z-index: 1002;
            pointer-events: none;
            opacity: 0;
            transition: opacity 0.3s;
        }
        
        .dtd-tooltip.show {
            opacity: 1;
        }

        /* Personal section */
        .personal-section {
            margin-bottom: 60px;
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-light) 100%);
            border-radius: 24px;
            padding: 50px;
            color: white;
            position: relative;
            overflow: hidden;
        }
        
        .personal-section::before {
            content: '';
            position: absolute;
            top: -50%;
            right: -20%;
            width: 60%;
            height: 200%;
            background: rgba(255,255,255,0.05);
            transform: rotate(15deg);
        }
        
        .personal-content {
            position: relative;
            z-index: 1;
        }
        
        .personal-header {
            text-align: center;
            margin-bottom: 40px;
        }
        
        .personal-title {
            font-family: 'Noto Serif SC', serif;
            font-size: 28px;
            margin-bottom: 10px;
        }
        
        .personal-subtitle {
            opacity: 0.8;
            font-size: 15px;
        }
        
        .personal-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 20px;
        }
        
        .personal-card {
            background: rgba(255,255,255,0.1);
            backdrop-filter: blur(10px);
            border-radius: 16px;
            padding: 25px;
            text-align: center;
            transition: all 0.3s;
            cursor: pointer;
            border: 1px solid rgba(255,255,255,0.2);
        }
        
        .personal-card:hover {
            background: rgba(255,255,255,0.2);
            transform: translateY(-5px);
        }
        
        .personal-icon {
            font-size: 40px;
            margin-bottom: 15px;
        }
        
        .personal-name {
            font-weight: 600;
            margin-bottom: 8px;
        }
        
        .personal-desc {
            font-size: 13px;
            opacity: 0.8;
        }
        
        /* Footer */
        .footer {
            background: var(--text-dark);
            color: rgba(255,255,255,0.8);
            padding: 50px 5% 30px;
            margin-top: 60px;
        }
        
        .footer-content {
            max-width: 1400px;
            margin: 0 auto;
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 40px;
        }
        
        .footer-section h4 {
            color: white;
            font-size: 16px;
            margin-bottom: 20px;
        }
        
        .footer-section a {
            display: block;
            color: rgba(255,255,255,0.6);
            text-decoration: none;
            padding: 5px 0;
            font-size: 14px;
            transition: color 0.3s;
        }
        
        .footer-section a:hover { color: var(--gold); }
        
        .footer-bottom {
            text-align: center;
            padding-top: 30px;
            margin-top: 30px;
            border-top: 1px solid rgba(255,255,255,0.1);
            font-size: 13px;
            opacity: 0.6;
        }
        
        /* Responsive */
        @media (max-width: 768px) {
            .nav-links { display: none; }
            .carousel { height: 350px; }
            .carousel-title { font-size: 28px; }
            .carousel-book { width: 180px; height: 220px; }
            .carousel-book-icon { font-size: 50px; }
            .carousel-content { gap: 20px; }
            .section-title { font-size: 24px; }
            .personal-section { padding: 30px 20px; }
        }
        
        /* Animation */
        @keyframes fadeInUp {
            from { opacity: 0; transform: translateY(30px); }
            to { opacity: 1; transform: translateY(0); }
        }
        
        .animate-in {
            animation: fadeInUp 0.6s ease-out forwards;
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
            transform: translateX(200%);
            transition: transform 0.4s cubic-bezier(0.175, 0.885, 0.32, 1.275);
        }
        
        .toast.show { transform: translateX(0); }
        .toast-icon { font-size: 24px; }
        .toast-text { font-size: 14px; color: var(--text-dark); }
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
                <a href="${pageContext.request.contextPath}/myorders">My Orders</a>
            </div>

            <div class="nav-actions">
                <% if (session.getAttribute("user") == null) { %>
                    <a href="${pageContext.request.contextPath}/login.jsp" class="nav-btn nav-btn-outline">Login</a>
                    <a href="${pageContext.request.contextPath}/register.jsp" class="nav-btn nav-btn-primary">Register</a>
                <% } else { %>
                    <span class="user-greeting">📖 <%= username %></span>
                    <a href="${pageContext.request.contextPath}/logout" class="nav-btn nav-btn-outline">Logout</a>
                <% } %>
            </div>
        </div>
    </nav>
    
    <!-- Carousel -->
    <div class="carousel">
        <div class="carousel-track" id="carouselTrack">
            <div class="carousel-slide carousel-bg-1">
                <div class="carousel-content">
                    <div class="carousel-text">
                        <span class="carousel-tag">🌟 Monthly Pick</span>
                        <h1 class="carousel-title">Explore the Ocean of Knowledge<br>Make Reading a Habit</h1>
                        <p class="carousel-desc">Curated quality books covering literature, technology, humanities, and more. Embark on a wonderful journey of knowledge.</p>
                        <a href="${pageContext.request.contextPath}/books" class="carousel-btn">Shop Now →</a>
                    </div>
                    <div class="carousel-book">
                        <div class="carousel-book-icon">📖</div>
                        <div class="carousel-book-title">Classic Literature</div>
                        <div class="carousel-book-author">Limited Offer 25% Off</div>
                    </div>
                </div>
            </div>
            <div class="carousel-slide carousel-bg-2">
                <div class="carousel-content">
                    <div class="carousel-text">
                        <span class="carousel-tag">🔥 Limited Offer</span>
                        <h1 class="carousel-title">Sci-Fi Masterpiece<br>Three-Body Problem Collection</h1>
                        <p class="carousel-desc">Liu Cixin's groundbreaking sci-fi trilogy, a milestone in Chinese science fiction. Experience the vastness of the cosmos.</p>
                        <a href="${pageContext.request.contextPath}/books" class="carousel-btn">Learn More →</a>
                    </div>
                    <div class="carousel-book">
                        <div class="carousel-book-icon">🚀</div>
                        <div class="carousel-book-title">Three-Body Trilogy</div>
                        <div class="carousel-book-author">by Liu Cixin</div>
                    </div>
                </div>
            </div>
            <div class="carousel-slide carousel-bg-3">
                <div class="carousel-content">
                    <div class="carousel-text">
                        <span class="carousel-tag">📚 New Arrivals</span>
                        <h1 class="carousel-title">Programming Series<br>Deep Dive into Computer Systems</h1>
                        <p class="carousel-desc">A must-read classic for programmers. Understand computer architecture from the ground up and sharpen your coding skills.</p>
                        <a href="${pageContext.request.contextPath}/books" class="carousel-btn">View Details →</a>
                    </div>
                    <div class="carousel-book">
                        <div class="carousel-book-icon">💻</div>
                        <div class="carousel-book-title">Computer Systems</div>
                        <div class="carousel-book-author">A Programmer's Perspective</div>
                    </div>
                </div>
            </div>
        </div>
        <div class="carousel-dots">
            <span class="carousel-dot active" data-index="0"></span>
            <span class="carousel-dot" data-index="1"></span>
            <span class="carousel-dot" data-index="2"></span>
        </div>
    </div>
    
    <!-- Main container -->
    <div class="main-container">
        <!-- Category navigation -->
        <section class="categories-section">
            <div class="section-header">
                <span class="section-tag">📂 Explore Categories</span>
                <h2 class="section-title">Discover Topics You Love</h2>
                <p class="section-subtitle">From classic literature to modern technology, find the book for you</p>
            </div>
            <div class="categories-grid">
                <a href="${pageContext.request.contextPath}/books?category=Programming" class="category-card">
                    <span class="category-icon">💻</span>
                    <div class="category-name">Programming</div>
                    <div class="category-count">Explore coding</div>
                </a>
                <a href="${pageContext.request.contextPath}/books?category=Science+Fiction+%26+Fantasy" class="category-card">
                    <span class="category-icon">🚀</span>
                    <div class="category-name">Science Fiction &amp; Fantasy</div>
                    <div class="category-count">Imagine the future</div>
                </a>
                <a href="${pageContext.request.contextPath}/books?category=History" class="category-card">
                    <span class="category-icon">🏛️</span>
                    <div class="category-name">History</div>
                    <div class="category-count">Understand civilization</div>
                </a>
                <a href="${pageContext.request.contextPath}/books?category=Literary+Fiction" class="category-card">
                    <span class="category-icon">📜</span>
                    <div class="category-name">Literary Fiction</div>
                    <div class="category-count">Savor the beauty of words</div>
                </a>
                <a href="${pageContext.request.contextPath}/books" class="category-card">
                    <span class="category-icon">✨</span>
                    <div class="category-name">All Books</div>
                    <div class="category-count">Discover more</div>
                </a>
            </div>
        </section>

        <!-- Bestseller list -->
        <section class="bestseller-section">
            <div class="section-header">
                <span class="section-tag">🏆 Bestsellers</span>
                <h2 class="section-title">This Week's Hot Picks</h2>
                <p class="section-subtitle">Readers' most beloved selections</p>
            </div>
            <div class="bestseller-grid">
                <a href="${pageContext.request.contextPath}/books" class="bestseller-card">
                    <div class="bestseller-rank top-1">1</div>
                    <div class="bestseller-info">
                        <div class="bestseller-title">Thinking in Java</div>
                        <div class="bestseller-author">Bruce Eckel</div>
                    </div>
                    <div class="bestseller-price">¥108</div>
                </a>
                <a href="${pageContext.request.contextPath}/books" class="bestseller-card">
                    <div class="bestseller-rank top-2">2</div>
                    <div class="bestseller-info">
                        <div class="bestseller-title">The Three-Body Problem</div>
                        <div class="bestseller-author">Liu Cixin</div>
                    </div>
                    <div class="bestseller-price">¥68</div>
                </a>
                <a href="${pageContext.request.contextPath}/books" class="bestseller-card">
                    <div class="bestseller-rank top-3">3</div>
                    <div class="bestseller-info">
                        <div class="bestseller-title">Sapiens</div>
                        <div class="bestseller-author">Yuval Noah Harari</div>
                    </div>
                    <div class="bestseller-price">¥98</div>
                </a>
            </div>
        </section>

        <!-- Recommended books -->
        <section class="recommend-section">
            <div class="section-header">
                <span class="section-tag">⭐ Editor's Pick</span>
                <h2 class="section-title">Handpicked for You</h2>
                <p class="section-subtitle">Every book is worth savoring</p>
            </div>
            <div class="books-grid">
                <% 
                String[] badges = {"Hot", "New", "Pick", "Trend", "Flash", "Classic"};
                int badgeIndex = 0;
                for(Book b : recommendBooks) { 
                    if(b != null) {
                        String badgeClass = badgeIndex % 2 == 0 ? "book-badge" : "book-badge book-badge-new";
                        String badge = badges[badgeIndex % badges.length];
                %>
                <a href="${pageContext.request.contextPath}/cart?action=add&id=<%= b.getId() %>" class="book-card">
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
                            <span class="book-action">Add to Cart</span>
                        </div>
                    </div>
                </a>
                <% badgeIndex++; } } %>
                
                <% if(recommendBooks.isEmpty()) { %>
                <div style="grid-column: 1/-1; text-align: center; padding: 60px 20px; color: var(--text-muted);">
                    <p style="font-size: 48px; margin-bottom: 15px;">📚</p>
                    <p>No books yet, please add book data first</p>
                    <a href="${pageContext.request.contextPath}/initBooks" style="color: var(--primary); margin-top: 10px; display: inline-block;">Initialize Data</a>
                </div>
                <% } %>
            </div>
        </section>
        
        <!-- Personalized recommendations -->
        <section class="personal-section">
            <div class="personal-content">
                <div class="personal-header">
                    <h2 class="personal-title">🎯 Recommended for You</h2>
                    <p class="personal-subtitle">Smart recommendations based on your reading preferences</p>
                </div>
                <div class="personal-grid">
                    <div class="personal-card" onclick="location.href='${pageContext.request.contextPath}/books?category=Programming'">
                        <div class="personal-icon">🧠</div>
                        <div class="personal-name">Tech Growth</div>
                        <div class="personal-desc">Level up your programming skills</div>
                    </div>
                    <div class="personal-card" onclick="location.href='${pageContext.request.contextPath}/books?category=Science+Fiction+%26+Fantasy'">
                        <div class="personal-icon">🌌</div>
                        <div class="personal-name">Science Fiction &amp; Fantasy</div>
                        <div class="personal-desc">Explore the universe, imagine the impossible</div>
                    </div>
                    <div class="personal-card" onclick="location.href='${pageContext.request.contextPath}/books?category=History'">
                        <div class="personal-icon">🏛️</div>
                        <div class="personal-name">History</div>
                        <div class="personal-desc">Learn from the past, understand the present</div>
                    </div>
                    <div class="personal-card" onclick="location.href='${pageContext.request.contextPath}/books?category=Literary+Fiction'">
                        <div class="personal-icon">📖</div>
                        <div class="personal-name">Literary Fiction</div>
                        <div class="personal-desc">Read the classics, experience life</div>
                    </div>
                </div>
            </div>
        </section>
        
        <!-- DTD interactive component -->
        <section class="dtd-section">
            <div class="dtd-header">
                <div class="dtd-title">
                    <div class="dtd-title-icon">🌲</div>
                    <div>
                        <h2>Website Data Architecture</h2>
                        <p>Click nodes to expand details and understand the system data structure</p>
                    </div>
                </div>
                <div class="dtd-actions">
                    <button class="dtd-btn active" onclick="expandAll(this)">Expand All</button>
                    <button class="dtd-btn" onclick="collapseAll(this)">Collapse All</button>
                </div>
            </div>

            <div class="dtd-tree" id="dtdTree">
                <!-- Root node: BookStore -->
                <div class="dtd-node">
                    <div class="dtd-element" data-node="bookstore" data-icon="🏪" data-desc="Online bookstore core data model">
                        <span class="toggle">▼</span>
                        <span class="node-icon">🏪</span>
                        <span class="tag-name">&lt;BookStore&gt;</span>
                        <span class="node-count">(Hanlin Bookstore)</span>
                    </div>
                    <div class="dtd-children">
                        <!-- User module -->
                        <div class="dtd-node">
                            <div class="dtd-element" data-node="users" data-icon="👥" data-desc="User info management: registration, login, profile" onclick="showNodeDetail('users')">
                                <span class="toggle">▼</span>
                                <span class="node-icon">👥</span>
                                <span class="tag-name">&lt;Users&gt;</span>
                                <span class="node-count">(Users)</span>
                            </div>
                            <div class="dtd-children">
                                <div class="dtd-element" onclick="showNodeDetail('user')">
                                    <span class="tag-name">&lt;User&gt;</span>
                                    <span class="attr-name">id</span>=<span class="attr-value">"INT"</span>
                                    <span class="attr-name">username</span>=<span class="attr-value">"VARCHAR"</span>
                                    <span class="attr-name">role</span>=<span class="attr-value">"user|admin"</span>
                                </div>
                            </div>
                        </div>

                        <!-- Book module -->
                        <div class="dtd-node">
                            <div class="dtd-element" data-node="books" data-icon="📚" data-desc="Book product info: title, author, price, category" onclick="showNodeDetail('books')">
                                <span class="toggle">▼</span>
                                <span class="node-icon">📚</span>
                                <span class="tag-name">&lt;Books&gt;</span>
                                <span class="node-count">(<%= totalBooks %> books)</span>
                            </div>
                            <div class="dtd-children">
                                <div class="dtd-element" onclick="showNodeDetail('book')">
                                    <span class="tag-name">&lt;Book&gt;</span>
                                    <span class="attr-name">id</span>=<span class="attr-value">"INT"</span>
                                    <span class="attr-name">title</span>=<span class="attr-value">"Title"</span>
                                    <span class="attr-name">author</span>=<span class="attr-value">"Author"</span>
                                </div>
                                <div class="dtd-element">
                                    <span class="tag-name">&lt;Category&gt;</span>
                                    <span class="attr-name">name</span>=<span class="attr-value">"Category"</span>
                                </div>
                            </div>
                        </div>

                        <!-- Order module -->
                        <div class="dtd-node">
                            <div class="dtd-element" data-node="orders" data-icon="📦" data-desc="Order management: creation, payment, shipping, completion" onclick="showNodeDetail('orders')">
                                <span class="toggle">▼</span>
                                <span class="node-icon">📦</span>
                                <span class="tag-name">&lt;Orders&gt;</span>
                                <span class="node-count">(<%= totalOrders %> orders)</span>
                            </div>
                            <div class="dtd-children">
                                <div class="dtd-element" onclick="showNodeDetail('order')">
                                    <span class="tag-name">&lt;Order&gt;</span>
                                    <span class="attr-name">orderNo</span>=<span class="attr-value">"Order No"</span>
                                    <span class="attr-name">status</span>=<span class="attr-value">"0-3"</span>
                                </div>
                                <div class="dtd-element">
                                    <span class="tag-name">&lt;OrderItem&gt;</span>
                                    <span class="attr-name">bookId</span>=<span class="attr-value">"Book ID"</span>
                                    <span class="attr-name">quantity</span>=<span class="attr-value">"Qty"</span>
                                </div>
                            </div>
                        </div>

                        <!-- Cart module -->
                        <div class="dtd-node">
                            <div class="dtd-element" data-node="cart" data-icon="🛒" data-desc="Shopping cart: temporary storage, quantity modification, add/delete operations" onclick="showNodeDetail('cart')">
                                <span class="toggle">▼</span>
                                <span class="node-icon">🛒</span>
                                <span class="tag-name">&lt;Cart&gt;</span>
                                <span class="node-count">(Cart)</span>
                            </div>
                            <div class="dtd-children">
                                <div class="dtd-element">
                                    <span class="tag-name">&lt;CartItem&gt;</span>
                                    <span class="attr-name">bookId</span>=<span class="attr-value">"Book"</span>
                                    <span class="attr-name">quantity</span>=<span class="attr-value">"Qty"</span>
                                </div>
                            </div>
                        </div>

                        <!-- Statistics module -->
                        <div class="dtd-node">
                            <div class="dtd-element" data-node="stats" data-icon="📊" data-desc="System statistics: total sales, order count, popular books" onclick="showNodeDetail('stats')">
                                <span class="toggle">▼</span>
                                <span class="node-icon">📊</span>
                                <span class="tag-name">&lt;Statistics&gt;</span>
                                <span class="node-count">(Stats)</span>
                            </div>
                            <div class="dtd-children">
                                <div class="dtd-element">
                                    <span class="tag-name">&lt;TotalSales&gt;</span>
                                    <span class="attr-value">¥<%= String.format("%.2f", totalSales) %></span>
                                </div>
                                <div class="dtd-element">
                                    <span class="tag-name">&lt;OrderCount&gt;</span>
                                    <span class="attr-value"><%= totalOrders %></span>
                                </div>
                                <div class="dtd-element">
                                    <span class="tag-name">&lt;BookCount&gt;</span>
                                    <span class="attr-value"><%= totalBooks %></span>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </section>

        <!-- DTD detail panel -->
        <div class="dtd-overlay" id="dtdOverlay" onclick="hideDetail()"></div>
        <div class="dtd-detail" id="dtdDetail">
            <div class="dtd-detail-header">
                <div class="dtd-detail-title">
                    <div class="icon" id="detailIcon">📚</div>
                    <div>
                        <h3 id="detailTitle">Book List</h3>
                        <span id="detailSubtitle">Book Management</span>
                    </div>
                </div>
                <div class="dtd-detail-close" onclick="hideDetail()">✕</div>
            </div>
            <div class="dtd-detail-body">
                <div class="dtd-detail-stats" id="detailStats">
                    <!-- Dynamically populated -->
                </div>
                <p class="dtd-detail-desc" id="detailDesc">Description</p>
                <div class="dtd-detail-actions">
                    <a href="#" class="dtd-action-btn primary" id="detailAction1">View Details</a>
                    <a href="#" class="dtd-action-btn secondary" id="detailAction2">Manage</a>
                </div>
            </div>
        </div>

        <!-- Tooltip -->
        <div class="dtd-tooltip" id="dtdTooltip"></div>
    </div>

    <!-- Footer -->
    <footer class="footer">
        <div class="footer-content">
            <div class="footer-section">
                <h4>About Hanlin Bookstore</h4>
                <a href="#">About Us</a>
                <a href="#">Contact Us</a>
                <a href="#">Careers</a>
            </div>
            <div class="footer-section">
                <h4>Help Center</h4>
                <a href="#">Shopping Guide</a>
                <a href="#">Payment Methods</a>
                <a href="#">Shipping Info</a>
            </div>
            <div class="footer-section">
                <h4>Service Guarantee</h4>
                <a href="#">Return Policy</a>
                <a href="#">Privacy Protection</a>
                <a href="#">User Agreement</a>
            </div>
            <div class="footer-section">
                <h4>Follow Us</h4>
                <a href="#">WeChat Official</a>
                <a href="#">Weibo</a>
                <a href="#">Reading Community</a>
            </div>
        </div>
        <div class="footer-bottom">
            <p>© 2024 Hanlin Bookstore · Make Reading a Way of Life</p>
        </div>
    </footer>

    <!-- Toast notification -->
    <div class="toast" id="toast">
        <span class="toast-icon">✓</span>
        <span class="toast-text" id="toastText">Success</span>
    </div>
    
    <script>
        // Auto carousel rotation
        const track = document.getElementById('carouselTrack');
        const dots = document.querySelectorAll('.carousel-dot');
        let currentSlide = 0;
        const totalSlides = 3;
        
        function goToSlide(index) {
            currentSlide = index;
            track.style.transform = `translateX(-${index * 100}%)`;
            dots.forEach((dot, i) => {
                dot.classList.toggle('active', i === index);
            });
        }
        
        dots.forEach(dot => {
            dot.addEventListener('click', () => {
                goToSlide(parseInt(dot.dataset.index));
            });
        });
        
        // Auto carousel
        setInterval(() => {
            goToSlide((currentSlide + 1) % totalSlides);
        }, 5000);
        
        // Toast notification
        function showToast(message) {
            const toast = document.getElementById('toast');
            document.getElementById('toastText').textContent = message;
            toast.classList.add('show');
            setTimeout(() => toast.classList.remove('show'), 3000);
        }
        
        // Check URL params for success message
        const urlParams = new URLSearchParams(window.location.search);
        if (urlParams.get('added') === 'true') {
            showToast('📚 Book added to cart');
        }
        
        // DTD interactive functionality
        const contextPath = '${pageContext.request.contextPath}';
        
        // DTD node data configuration
        const nodeData = {
            users: {
                icon: '👥',
                title: 'User Management',
                subtitle: 'User Management',
                desc: 'User module manages system users, including registration, login authentication, and profile management. Supports two roles: regular user and admin.',
                stats: [
                    { value: '<%= totalBooks %>', label: 'Registered Users' },
                    { value: '2', label: 'User Roles' }
                ],
                action1: { text: 'User List', href: contextPath + '/admin/user/list' },
                action2: { text: 'Add User', href: contextPath + '/admin/user/add' }
            },
            books: {
                icon: '📚',
                title: 'Book Management',
                subtitle: 'Book Management',
                desc: 'Book module manages all book product information, supporting category filtering, price sorting, and search. Includes detailed descriptions and author info.',
                stats: [
                    { value: '<%= totalBooks %>', label: 'Total Books' },
                    { value: '<%= categories.size() %>', label: 'Categories' }
                ],
                action1: { text: 'Browse Books', href: contextPath + '/books' },
                action2: { text: 'Add Book', href: contextPath + '/admin/book/list' }
            },
            orders: {
                icon: '📦',
                title: 'Order Management',
                subtitle: 'Order Management',
                desc: 'Order module handles user shopping orders, including creation, payment, shipping, delivery, and completion. Supports order number lookup and status tracking.',
                stats: [
                    { value: '<%= totalOrders %>', label: 'Total Orders' },
                    { value: '¥<%= String.format("%.2f", totalSales) %>', label: 'Total Sales' }
                ],
                action1: { text: 'My Orders', href: contextPath + '/myorders' },
                action2: { text: 'Order List', href: contextPath + '/admin/orders.jsp' }
            },
            cart: {
                icon: '🛒',
                title: 'Shopping Cart',
                subtitle: 'Shopping Cart',
                desc: 'Shopping cart temporarily stores selected items, supporting quantity modification, item removal, and cart emptying. Orders are generated upon checkout.',
                stats: [
                    { value: 'Session', label: 'Storage' },
                    { value: 'Real-time', label: 'Status Updates' }
                ],
                action1: { text: 'View Cart', href: contextPath + '/cart.jsp' },
                action2: { text: 'Shop More', href: contextPath + '/books' }
            },
            stats: {
                icon: '📊',
                title: 'Statistics',
                subtitle: 'Statistics',
                desc: 'Statistics module displays real-time operational data including total sales, order count, and popular books, supporting data-driven decisions.',
                stats: [
                    { value: '<%= totalOrders %>', label: 'Total Orders' },
                    { value: '¥<%= String.format("%.2f", totalSales) %>', label: 'Total Sales' }
                ],
                action1: { text: 'Admin Panel', href: contextPath + '/admin/index' },
                action2: { text: 'Export Report', href: contextPath + '/exportMyOrders' }
            },
            user: {
                icon: '👤',
                title: 'User Detail',
                subtitle: 'User Detail',
                desc: 'User entity contains unique ID, username, encrypted password, and role. Supports profile editing and password updates.',
                stats: [
                    { value: 'id', label: 'User ID' },
                    { value: 'VARCHAR', label: 'Username' }
                ],
                action1: { text: 'Login', href: contextPath + '/login.jsp' },
                action2: { text: 'Register', href: contextPath + '/register.jsp' }
            },
            book: {
                icon: '📖',
                title: 'Book Detail',
                subtitle: 'Book Detail',
                desc: 'Book entity contains title, author, price, category, and description. Price is precise to cents, supports multi-level category management.',
                stats: [
                    { value: 'INT', label: 'Book ID' },
                    { value: 'DOUBLE', label: 'Price' }
                ],
                action1: { text: 'Browse Books', href: contextPath + '/books' },
                action2: { text: 'Search', href: contextPath + '/books' }
            },
            order: {
                icon: '📋',
                title: 'Order Detail',
                subtitle: 'Order Detail',
                desc: 'Order entity records the purchased items, including order number, user ID, total amount, status, shipping address, and phone number.',
                stats: [
                    { value: 'VARCHAR', label: 'Order No' },
                    { value: 'INT(0-3)', label: 'Status Code' }
                ],
                action1: { text: 'My Orders', href: contextPath + '/myorders' },
                action2: { text: 'Shop More', href: contextPath + '/books' }
            }
        };
        
        // Show node detail
        function showNodeDetail(nodeKey) {
            const data = nodeData[nodeKey];
            if (!data) return;
            
            const detail = document.getElementById('dtdDetail');
            const overlay = document.getElementById('dtdOverlay');
            const tooltip = document.getElementById('dtdTooltip');
            
            // Populate data
            document.getElementById('detailIcon').textContent = data.icon;
            document.getElementById('detailTitle').textContent = data.title;
            document.getElementById('detailSubtitle').textContent = data.subtitle;
            document.getElementById('detailDesc').textContent = data.desc;
            
            // Populate stats
            let statsHtml = '';
            data.stats.forEach(stat => {
                statsHtml += `<div class="dtd-stat">
                    <div class="dtd-stat-value">${stat.value}</div>
                    <div class="dtd-stat-label">${stat.label}</div>
                </div>`;
            });
            document.getElementById('detailStats').innerHTML = statsHtml;
            
            // Set buttons
            document.getElementById('detailAction1').textContent = data.action1.text;
            document.getElementById('detailAction1').href = data.action1.href;
            document.getElementById('detailAction2').textContent = data.action2.text;
            document.getElementById('detailAction2').href = data.action2.href;
            
            // Show panel
            detail.classList.add('show');
            overlay.classList.add('show');
            
            // Hide tooltip
            tooltip.classList.remove('show');
            
            // Show action hint
            showToast(`${data.icon} ${data.title} - Click the button to proceed`);
        }
        
        // Hide detail panel
        function hideDetail() {
            document.getElementById('dtdDetail').classList.remove('show');
            document.getElementById('dtdOverlay').classList.remove('show');
        }
        
        // Expand all
        function expandAll(btn) {
            document.querySelectorAll('.dtd-element.collapsed').forEach(el => {
                el.classList.remove('collapsed');
            });
            document.querySelectorAll('.dtd-btn').forEach(b => b.classList.remove('active'));
            btn.classList.add('active');
            showToast('🌲 All nodes expanded');
        }
        
        // Collapse all
        function collapseAll(btn) {
            // Only collapse nodes with children
            document.querySelectorAll('.dtd-element:has(.toggle)').forEach(el => {
                el.classList.add('collapsed');
            });
            document.querySelectorAll('.dtd-btn').forEach(b => b.classList.remove('active'));
            btn.classList.add('active');
            showToast('📁 All nodes collapsed');
        }
        
        // Node click event handler
        document.querySelectorAll('.dtd-element').forEach(el => {
            el.addEventListener('click', function(e) {
                // Toggle expand/collapse on click
                const toggle = this.querySelector('.toggle');
                if (toggle && !this.getAttribute('data-node')) {
                    e.stopPropagation();
                    this.classList.toggle('collapsed');
                }
                
                // Show detail if node-key attribute exists
                const nodeKey = this.getAttribute('data-node');
                if (nodeKey) {
                    e.stopPropagation();
                    showNodeDetail(nodeKey);
                }
                
                // Highlight current selection
                document.querySelectorAll('.dtd-element.active').forEach(a => a.classList.remove('active'));
                this.classList.add('active');
            });
            
            // Hover tooltip
            el.addEventListener('mouseenter', function(e) {
                const nodeKey = this.getAttribute('data-node');
                if (nodeKey) {
                    const data = nodeData[nodeKey];
                    if (data) {
                        const tooltip = document.getElementById('dtdTooltip');
                        tooltip.textContent = `Click to view ${data.title} details`;
                        tooltip.style.left = e.pageX + 10 + 'px';
                        tooltip.style.top = e.pageY + 10 + 'px';
                        tooltip.classList.add('show');
                    }
                }
            });
            
            el.addEventListener('mouseleave', function() {
                document.getElementById('dtdTooltip').classList.remove('show');
            });
        });
        
        // Keyboard ESC to close detail panel
        document.addEventListener('keydown', function(e) {
            if (e.key === 'Escape') {
                hideDetail();
            }
        });
        
        // Node highlight animation
        function highlightNode(nodeKey) {
            const node = document.querySelector(`[data-node="${nodeKey}"]`);
            if (node) {
                node.classList.add('active');
                node.scrollIntoView({ behavior: 'smooth', block: 'center' });
                setTimeout(() => node.classList.remove('active'), 2000);
            }
        }
    </script>
</body>
</html>
