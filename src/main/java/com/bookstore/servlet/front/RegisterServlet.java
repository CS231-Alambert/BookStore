package com.bookstore.servlet.front;

import com.bookstore.dao.UserDAO;
import com.bookstore.entity.User;
import com.bookstore.filter.CsrfFilter;
import com.bookstore.util.DBUtil;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.logging.Level;
import java.util.logging.Logger;

@WebServlet("/register")
public class RegisterServlet extends HttpServlet {
    private static final Logger LOGGER = Logger.getLogger(RegisterServlet.class.getName());
    
    @Override
    public void init() {
        DBUtil.init(getServletContext());
    }
    
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        // Validate CSRF token
        if (!validateCsrfToken(req)) {
            LOGGER.warning("[RegisterServlet] CSRF validation failed");
            req.setAttribute("error", "CSRF validation failed, please refresh and retry");
            req.getRequestDispatcher("/register.jsp").forward(req, resp);
            return;
        }
        
        String username = req.getParameter("username");
        String password = req.getParameter("password");
        
        // Param validation
        if (username == null || username.trim().isEmpty()) {
            req.setAttribute("error", "Username is required");
            req.getRequestDispatcher("/register.jsp").forward(req, resp);
            return;
        }
        
        if (username.trim().length() < 3 || username.trim().length() > 20) {
            req.setAttribute("error", "Username must be 3-20 characters");
            req.getRequestDispatcher("/register.jsp").forward(req, resp);
            return;
        }
        
        if (password == null || password.length() < 6) {
            req.setAttribute("error", "Password must be at least 6 characters");
            req.getRequestDispatcher("/register.jsp").forward(req, resp);
            return;
        }
        
        UserDAO dao = new UserDAO();
        
        // Check if username exists
        if (dao.existsByUsername(username.trim())) {
            LOGGER.warning("[RegisterServlet] Username already exists: " + username);
            req.setAttribute("error", "Username already exists");
            req.getRequestDispatcher("/register.jsp").forward(req, resp);
            return;
        }
        
        User user = new User();
        user.setUsername(username.trim());
        user.setPassword(password);
        
        if (dao.register(user)) {
            LOGGER.info("[RegisterServlet] User registered: " + username);
            
            // Refresh CSRF token after registration
            HttpSession session = req.getSession();
            session.setAttribute(CsrfFilter.CSRF_TOKEN_ATTR, CsrfFilter.generateToken());
            
            resp.sendRedirect("login.jsp?msg=Registration successful");
        } else {
            LOGGER.severe("[RegisterServlet] User registration failed: " + username);
            req.setAttribute("error", "System error, registration failed, please retry later");
            req.getRequestDispatcher("/register.jsp").forward(req, resp);
        }
    }
    
    private boolean validateCsrfToken(HttpServletRequest req) {
        String sessionToken = (String) req.getSession().getAttribute(CsrfFilter.CSRF_TOKEN_ATTR);
        String requestToken = req.getParameter(CsrfFilter.CSRF_TOKEN_ATTR);
        return sessionToken != null && sessionToken.equals(requestToken);
    }
}
