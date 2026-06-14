// ========== AdminOrderStatusServlet.java ==========
package com.bookstore.servlet.admin;

import com.bookstore.dao.OrderDAO;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.logging.Logger;
import java.util.logging.Level;

@WebServlet("/admin/order/status")
public class AdminOrderStatusServlet extends HttpServlet {
    private static final Logger LOGGER = Logger.getLogger(AdminOrderStatusServlet.class.getName());
    
    // CSRF validation
    private boolean validateCsrfToken(HttpServletRequest req) {
        String sessionToken = (String) req.getSession().getAttribute("csrf_token");
        String paramToken = req.getParameter("csrf_token");
        return sessionToken != null && sessionToken.equals(paramToken);
    }
    
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        // CSRF validation
        if (!validateCsrfToken(req)) {
            LOGGER.warning("[AdminOrderStatusServlet] CSRF validation failed");
            resp.sendRedirect(req.getContextPath() + "/admin/order/list");
            return;
        }
        
        String idStr = req.getParameter("id");
        String action = req.getParameter("action");
        if (idStr == null) { resp.sendRedirect(req.getContextPath() + "/admin/order/list"); return; }
        int id = Integer.parseInt(idStr);
        
        LOGGER.info("[AdminOrderStatusServlet] Order operation: id=" + id + ", action=" + action);
        
        OrderDAO dao = new OrderDAO();
        if ("pay".equals(action)) dao.updateStatus(id, 1);
        else if ("ship".equals(action)) dao.updateStatus(id, 2);
        else if ("complete".equals(action)) dao.updateStatus(id, 3);
        else if ("delete".equals(action)) dao.deleteOrder(id);
        resp.sendRedirect(req.getContextPath() + "/admin/order/list");
    }
}
