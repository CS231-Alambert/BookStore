<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%
    // Generate CSRF Token
    if (session.getAttribute("csrf_token") == null) {
        session.setAttribute("csrf_token", java.util.UUID.randomUUID().toString().replace("-", ""));
    }
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Login - Hanlin Bookstore</title>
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
            --success: #2E7D32;
            --error: #C62828;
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
        
        /* Auth container */
        .auth-container {
            min-height: calc(100vh - 70px);
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 40px 20px;
        }
        
        .auth-wrapper {
            display: grid;
            grid-template-columns: 1fr 1fr;
            max-width: 1000px;
            width: 100%;
            background: white;
            border-radius: 24px;
            overflow: hidden;
            box-shadow: 0 20px 60px rgba(139, 69, 19, 0.2);
        }
        
        /* Brand area (left) */
        .auth-brand {
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-light) 100%);
            padding: 60px 40px;
            display: flex;
            flex-direction: column;
            justify-content: center;
            align-items: center;
            text-align: center;
            color: white;
            position: relative;
            overflow: hidden;
        }
        
        .auth-brand::before {
            content: '';
            position: absolute;
            top: -50%;
            right: -50%;
            width: 100%;
            height: 200%;
            background: radial-gradient(circle, rgba(255,255,255,0.1) 0%, transparent 70%);
            animation: float 6s ease-in-out infinite;
        }
        
        @keyframes float {
            0%, 100% { transform: translateY(0) rotate(0deg); }
            50% { transform: translateY(-20px) rotate(5deg); }
        }
        
        .auth-brand-icon {
            font-size: 80px;
            margin-bottom: 30px;
            position: relative;
            z-index: 1;
        }
        
        .auth-brand-title {
            font-family: 'Noto Serif SC', serif;
            font-size: 32px;
            font-weight: 700;
            margin-bottom: 15px;
            letter-spacing: 3px;
            position: relative;
            z-index: 1;
        }
        
        .auth-brand-subtitle {
            font-size: 16px;
            opacity: 0.9;
            line-height: 1.8;
            position: relative;
            z-index: 1;
        }
        
        .auth-brand-features {
            margin-top: 40px;
            text-align: left;
            position: relative;
            z-index: 1;
        }
        
        .auth-brand-feature {
            display: flex;
            align-items: center;
            gap: 12px;
            margin-bottom: 15px;
            font-size: 14px;
        }
        
        .auth-brand-feature-icon {
            width: 36px;
            height: 36px;
            background: rgba(255,255,255,0.2);
            border-radius: 10px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 18px;
        }
        
        /* Form area (right) */
        .auth-form-wrapper {
            padding: 60px 50px;
            display: flex;
            flex-direction: column;
            justify-content: center;
        }
        
        .auth-header {
            margin-bottom: 40px;
        }
        
        .auth-title {
            font-family: 'Noto Serif SC', serif;
            font-size: 28px;
            color: var(--text-dark);
            margin-bottom: 10px;
        }
        
        .auth-subtitle {
            color: var(--text-muted);
            font-size: 15px;
        }
        
        .form-group {
            margin-bottom: 25px;
        }
        
        .form-label {
            display: block;
            margin-bottom: 8px;
            font-size: 14px;
            font-weight: 500;
            color: var(--text-dark);
        }
        
        .form-input-wrapper {
            position: relative;
        }
        
        .form-input-icon {
            position: absolute;
            left: 16px;
            top: 50%;
            transform: translateY(-50%);
            font-size: 18px;
            color: var(--text-muted);
            z-index: 1;
        }
        
        .form-input {
            width: 100%;
            padding: 14px 16px 14px 48px;
            border: 2px solid #E8E0D8;
            border-radius: 12px;
            font-size: 15px;
            font-family: 'Noto Sans SC', sans-serif;
            color: var(--text-dark);
            background: #FDFBF7;
            transition: all 0.3s;
        }
        
        .form-input:focus {
            outline: none;
            border-color: var(--primary);
            background: white;
            box-shadow: 0 0 0 4px rgba(139, 69, 19, 0.1);
        }
        
        .form-input::placeholder {
            color: #B0A89E;
        }
        
        .form-options {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-bottom: 30px;
        }
        
        .form-remember {
            display: flex;
            align-items: center;
            gap: 8px;
            cursor: pointer;
        }
        
        .form-remember input {
            width: 18px;
            height: 18px;
            accent-color: var(--primary);
        }
        
        .form-remember span {
            font-size: 14px;
            color: var(--text-muted);
        }
        
        .form-forgot {
            font-size: 14px;
            color: var(--primary);
            text-decoration: none;
            transition: color 0.3s;
        }
        
        .form-forgot:hover {
            color: var(--accent);
        }
        
        .form-submit {
            width: 100%;
            padding: 16px;
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-light) 100%);
            color: white;
            border: none;
            border-radius: 12px;
            font-size: 16px;
            font-weight: 600;
            font-family: 'Noto Sans SC', sans-serif;
            cursor: pointer;
            transition: all 0.3s;
            position: relative;
            overflow: hidden;
        }
        
        .form-submit::before {
            content: '';
            position: absolute;
            top: 0;
            left: -100%;
            width: 100%;
            height: 100%;
            background: linear-gradient(90deg, transparent, rgba(255,255,255,0.2), transparent);
            transition: left 0.5s;
        }
        
        .form-submit:hover::before {
            left: 100%;
        }
        
        .form-submit:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 25px rgba(139, 69, 19, 0.3);
        }
        
        .auth-divider {
            display: flex;
            align-items: center;
            margin: 30px 0;
            gap: 15px;
        }
        
        .auth-divider::before,
        .auth-divider::after {
            content: '';
            flex: 1;
            height: 1px;
            background: #E8E0D8;
        }
        
        .auth-divider span {
            font-size: 13px;
            color: var(--text-muted);
        }
        
        .auth-footer {
            text-align: center;
            font-size: 15px;
            color: var(--text-muted);
        }
        
        .auth-footer a {
            color: var(--primary);
            text-decoration: none;
            font-weight: 500;
            transition: color 0.3s;
        }
        
        .auth-footer a:hover {
            color: var(--accent);
        }
        
        /* Messages */
        .message {
            padding: 14px 18px;
            border-radius: 12px;
            margin-bottom: 25px;
            font-size: 14px;
            display: flex;
            align-items: center;
            gap: 10px;
            animation: slideIn 0.4s ease-out;
        }
        
        @keyframes slideIn {
            from { opacity: 0; transform: translateY(-10px); }
            to { opacity: 1; transform: translateY(0); }
        }
        
        .message-success {
            background: linear-gradient(135deg, rgba(46, 125, 50, 0.1) 0%, rgba(46, 125, 50, 0.05) 100%);
            border: 1px solid rgba(46, 125, 50, 0.3);
            color: var(--success);
        }
        
        .message-error {
            background: linear-gradient(135deg, rgba(198, 40, 40, 0.1) 0%, rgba(198, 40, 40, 0.05) 100%);
            border: 1px solid rgba(198, 40, 40, 0.3);
            color: var(--error);
        }
        
        .message-icon {
            font-size: 18px;
        }
        
        /* Footer */
        .footer {
            background: var(--text-dark);
            color: rgba(255,255,255,0.8);
            padding: 30px 5%;
            text-align: center;
        }
        
        .footer p {
            font-size: 13px;
            opacity: 0.6;
        }
        
        /* Responsive */
        @media (max-width: 768px) {
            .auth-wrapper {
                grid-template-columns: 1fr;
                max-width: 450px;
            }
            
            .auth-brand {
                padding: 40px 30px;
            }
            
            .auth-brand-icon {
                font-size: 60px;
            }
            
            .auth-brand-title {
                font-size: 24px;
            }
            
            .auth-brand-features {
                display: none;
            }
            
            .auth-form-wrapper {
                padding: 40px 30px;
            }
            
            .form-options {
                flex-direction: column;
                gap: 15px;
                align-items: flex-start;
            }
        }
        
        /* Animations */
        .fade-in {
            animation: fadeIn 0.6s ease-out;
        }
        
        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(20px); }
            to { opacity: 1; transform: translateY(0); }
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
            <div class="nav-actions">
                <a href="${pageContext.request.contextPath}/register.jsp" class="nav-btn nav-btn-primary">Register</a>
            </div>
        </div>
    </nav>
    
    <!-- Main container -->
    <div class="auth-container">
        <div class="auth-wrapper fade-in">
            <!-- Brand area (left) -->
            <div class="auth-brand">
                <div class="auth-brand-icon">📚</div>
                <h1 class="auth-brand-title">Hanlin Bookstore</h1>
                <p class="auth-brand-subtitle">Discover the Beauty of Reading<br>Knowledge at Your Fingertips</p>
                
                <div class="auth-brand-features">
                    <div class="auth-brand-feature">
                        <div class="auth-brand-feature-icon">📖</div>
                        <span>Extensive Book Collection</span>
                    </div>
                    <div class="auth-brand-feature">
                        <div class="auth-brand-feature-icon">🛒</div>
                        <span>Easy Shopping</span>
                    </div>
                    <div class="auth-brand-feature">
                        <div class="auth-brand-feature-icon">📦</div>
                        <span>Real-time Order Tracking</span>
                    </div>
                    <div class="auth-brand-feature">
                        <div class="auth-brand-feature-icon">💎</div>
                        <span>Member Exclusive Deals</span>
                    </div>
                </div>
            </div>
            
            <!-- Form area (right) -->
            <div class="auth-form-wrapper">
                <div class="auth-header">
                    <h2 class="auth-title">Welcome Back</h2>
                    <p class="auth-subtitle">Login to your Hanlin Bookstore account</p>
                </div>
                
                <% if(request.getParameter("msg") != null) { %>
                <div class="message message-success">
                    <span class="message-icon">✓</span>
                    <span>${param.msg}</span>
                </div>
                <% } %>
                
                <% if(request.getAttribute("error") != null) { %>
                <div class="message message-error">
                    <span class="message-icon">✕</span>
                    <span>${error}</span>
                </div>
                <% } %>
                
                <form action="${pageContext.request.contextPath}/login" method="post">
                    <input type="hidden" name="csrf_token" value="<%= session.getAttribute("csrf_token") %>" />
                    <div class="form-group">
                        <label class="form-label">Username</label>
                        <div class="form-input-wrapper">
                            <span class="form-input-icon">👤</span>
                            <input type="text" name="username" class="form-input" placeholder="Enter username" required>
                        </div>
                    </div>
                    
                    <div class="form-group">
                        <label class="form-label">Password</label>
                        <div class="form-input-wrapper">
                            <span class="form-input-icon">🔒</span>
                            <input type="password" name="password" class="form-input" placeholder="Enter password" required>
                        </div>
                    </div>
                    
                    <div class="form-options">
                        <label class="form-remember">
                            <input type="checkbox" name="remember">
                            <span>Remember Me</span>
                        </label>
                        <a href="#" class="form-forgot">Forgot Password?</a>
                    </div>
                    
                    <button type="submit" class="form-submit">Login</button>
                </form>
                
                <div class="auth-divider">
                    <span>Don't have an account?</span>
                </div>
                
                <div class="auth-footer">
                    <a href="${pageContext.request.contextPath}/register.jsp">Register Now →</a>
                </div>
            </div>
        </div>
    </div>
    
    <!-- Footer -->
    <footer class="footer">
        <p>© 2024 Hanlin Bookstore · Make Reading a Way of Life</p>
    </footer>
</body>
</html>
