package com.bookstore.servlet.front;

import com.bookstore.dao.UserDAO;
import com.bookstore.entity.User;
import com.bookstore.filter.CsrfFilter;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.logging.Level;
import java.util.logging.Logger;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {
    private static final Logger LOGGER = Logger.getLogger(LoginServlet.class.getName());
    
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        // Validate CSRF token
        if (!validateCsrfToken(req)) {
            LOGGER.warning("[LoginServlet] CSRF validation failed");
            req.setAttribute("error", "CSRF validation failed, please refresh and retry");
            req.getRequestDispatcher("/login.jsp").forward(req, resp);
            return;
        }
        
        String username = req.getParameter("username");
        String password = req.getParameter("password");
        
        // Param validation
        if (username == null || username.trim().isEmpty() || 
            password == null || password.trim().isEmpty()) {
            req.setAttribute("error", "Username and password are required");
            req.getRequestDispatcher("/login.jsp").forward(req, resp);
            return;
        }
        
        UserDAO dao = new UserDAO();
        User user = dao.login(username.trim(), password);
        
        if (user != null) {
            HttpSession session = req.getSession();
            session.setAttribute("user", user);
            session.setAttribute("role", user.getRole());

            // Merge anonymous session cart into DB cart (if any)
            @SuppressWarnings("unchecked")
            java.util.Map<Integer, Integer> anonymousCart =
                (java.util.Map<Integer, Integer>) session.getAttribute("cart");
            if (anonymousCart != null && !anonymousCart.isEmpty()) {
                com.bookstore.dao.CartDAO cartDAO = new com.bookstore.dao.CartDAO();
                cartDAO.mergeAnonymousCart(user.getId(), anonymousCart);
                session.removeAttribute("cart");
                LOGGER.info("[LoginServlet] Merged anonymous cart for user: " + username);
            }

            // Refresh CSRF token after login
            session.setAttribute(CsrfFilter.CSRF_TOKEN_ATTR, CsrfFilter.generateToken());

            LOGGER.info("[LoginServlet] User login OK: " + username);
            resp.sendRedirect(req.getContextPath() + "/index.jsp");
        } else {
            LOGGER.warning("[LoginServlet] Login failed: " + username);
            req.setAttribute("error", "Invalid username or password");
            req.getRequestDispatcher("/login.jsp").forward(req, resp);
        }
    }
    
    private boolean validateCsrfToken(HttpServletRequest req) {
        String sessionToken = (String) req.getSession().getAttribute(CsrfFilter.CSRF_TOKEN_ATTR);
        String requestToken = req.getParameter(CsrfFilter.CSRF_TOKEN_ATTR);
        return sessionToken != null && sessionToken.equals(requestToken);
    }
}
