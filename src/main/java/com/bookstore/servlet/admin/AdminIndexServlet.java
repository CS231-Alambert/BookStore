// ========== AdminIndexServlet.java ==========
package com.bookstore.servlet.admin;

import com.bookstore.dao.BookDAO;
import com.bookstore.dao.OrderDAO;
import com.bookstore.dao.UserDAO;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet("/admin/index")
public class AdminIndexServlet extends HttpServlet {
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        OrderDAO orderDao = new OrderDAO();
        req.setAttribute("orderCount", orderDao.getOrderCount());
        req.setAttribute("paidOrderCount", orderDao.getPaidOrderCount());
        req.setAttribute("totalSales", orderDao.getTotalSales());
        req.setAttribute("userCount", new UserDAO().getUserCount());
        req.setAttribute("bookCount", new BookDAO().getBookCount());
        req.getRequestDispatcher("/admin/index.jsp").forward(req, resp);
    }
}