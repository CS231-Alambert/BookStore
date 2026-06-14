// ========== AdminBookDeleteServlet.java ==========
package com.bookstore.servlet.admin;

import com.bookstore.dao.BookDAO;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.logging.Logger;
import java.util.logging.Level;

@WebServlet("/admin/book/delete")
public class AdminBookDeleteServlet extends HttpServlet {
    private static final Logger LOGGER = Logger.getLogger(AdminBookDeleteServlet.class.getName());
    
    // CSRF validation
    private boolean validateCsrfToken(HttpServletRequest req) {
        String sessionToken = (String) req.getSession().getAttribute("csrf_token");
        String paramToken = req.getParameter("csrf_token");
        return sessionToken != null && sessionToken.equals(paramToken);
    }
    
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        // CSRF validation
        if (!validateCsrfToken(req)) {
            LOGGER.warning("[AdminBookDeleteServlet] CSRF validation failed");
            resp.sendRedirect(req.getContextPath() + "/admin/book/list");
            return;
        }
        
        int id = Integer.parseInt(req.getParameter("id"));
        LOGGER.info("[AdminBookDeleteServlet] Deleting book: id=" + id);
        new BookDAO().delete(id);
        resp.sendRedirect(req.getContextPath() + "/admin/book/list");
    }
}
