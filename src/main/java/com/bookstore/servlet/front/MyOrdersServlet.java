package com.bookstore.servlet.front;

import com.bookstore.dao.OrderDAO;
import com.bookstore.entity.OrderDetail;
import com.bookstore.entity.User;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.List;

@WebServlet("/myorders")
public class MyOrdersServlet extends HttpServlet {
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User user = (User) req.getSession().getAttribute("user");
        if (user == null) { resp.sendRedirect(req.getContextPath() + "/login.jsp"); return; }
        OrderDAO dao = new OrderDAO();
        List<OrderDetail> orderDetails = dao.findOrderDetailsByUserId(user.getId());
        req.setAttribute("orderDetails", orderDetails);
        req.getRequestDispatcher("/orders.jsp").forward(req, resp);
    }
}