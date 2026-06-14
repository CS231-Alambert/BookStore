// ========== AdminOrderDetailServlet.java ==========
package com.bookstore.servlet.admin;

import com.bookstore.dao.OrderDAO;
import com.bookstore.entity.OrderDetail;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet("/admin/order/detail")
public class AdminOrderDetailServlet extends HttpServlet {
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String idStr = req.getParameter("id");
        if (idStr == null) {
            resp.sendRedirect(req.getContextPath() + "/admin/order/list");
            return;
        }
        int id = Integer.parseInt(idStr);
        OrderDAO dao = new OrderDAO();
        OrderDetail detail = dao.findOrderDetailById(id);
        if (detail == null) {
            resp.sendRedirect(req.getContextPath() + "/admin/order/list");
            return;
        }
        req.setAttribute("detail", detail);
        req.getRequestDispatcher("/admin/order_detail.jsp").forward(req, resp);
    }
}
