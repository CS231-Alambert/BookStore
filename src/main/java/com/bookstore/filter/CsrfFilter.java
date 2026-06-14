package com.bookstore.filter;

import jakarta.servlet.*;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.UUID;

/**
 * CSRF protection filter
 * Validates CSRF Token for all POST requests
 */
public class CsrfFilter implements Filter {
    
    public static final String CSRF_TOKEN_ATTR = "csrf_token";
    public static final String CSRF_HEADER_NAME = "X-CSRF-Token";
    
    @Override
    public void init(FilterConfig filterConfig) throws ServletException {
        // Initialization
    }
    
    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse resp = (HttpServletResponse) response;
        
        // Only check POST, PUT, DELETE requests
        String method = req.getMethod();
        if ("POST".equalsIgnoreCase(method) || "PUT".equalsIgnoreCase(method) || "DELETE".equalsIgnoreCase(method)) {
            // Get CSRF Token from request
            String requestToken = req.getHeader(CSRF_HEADER_NAME);
            if (requestToken == null) {
                requestToken = req.getParameter(CSRF_TOKEN_ATTR);
            }
            
            // Get CSRF Token from Session
            HttpSession session = req.getSession(false);
            String sessionToken = session != null ? (String) session.getAttribute(CSRF_TOKEN_ATTR) : null;
            
            // Validate Token
            if (sessionToken == null || !sessionToken.equals(requestToken)) {
                resp.setStatus(HttpServletResponse.SC_FORBIDDEN);
                resp.setContentType("application/json;charset=UTF-8");
                resp.getWriter().write("{\"error\":\"CSRF validation failed. Please refresh the page and try again.\"}");
                return;
            }
        }
        
        chain.doFilter(request, response);
    }
    
    @Override
    public void destroy() {
        // Cleanup resources
    }
    
    /**
     * Generate a CSRF Token
     */
    public static String generateToken() {
        return UUID.randomUUID().toString().replace("-", "");
    }
}
