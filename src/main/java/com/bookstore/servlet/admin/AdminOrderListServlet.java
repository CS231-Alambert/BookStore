// ========== AdminOrderListServlet.java ==========
package com.bookstore.servlet.admin;

import com.bookstore.dao.OrderDAO;
import com.bookstore.entity.Order;
import com.bookstore.util.PageUtil;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.List;

@WebServlet("/admin/order/list")
public class AdminOrderListServlet extends HttpServlet {
    private int pageSize = 10;
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String status = req.getParameter("status");
        String orderNo = req.getParameter("orderNo");
        String pageStr = req.getParameter("page");
        int cur = 1;
        if (pageStr != null) cur = Integer.parseInt(pageStr);
        OrderDAO dao = new OrderDAO();
        List<Order> orders;
        int total;
        String filter = "all";
        if (orderNo != null && !orderNo.isEmpty()) {
            total = dao.getTotalCountByOrderNo(orderNo);
            orders = dao.findByOrderNoWithPage(orderNo, cur, pageSize);
            req.setAttribute("searchOrderNo", orderNo);
        } else if (status != null && !status.isEmpty() && !"all".equals(status)) {
            int s = Integer.parseInt(status);
            total = dao.getTotalCountByStatus(s);
            orders = dao.findByStatusWithPage(s, cur, pageSize);
            filter = status;
        } else {
            total = dao.getTotalCount();
            orders = dao.findAllWithPage(cur, pageSize);
        }
        PageUtil<Order> pu = new PageUtil<>(pageSize, cur, total, orders);
        req.setAttribute("pageUtil", pu);
        req.setAttribute("filterStatus", filter);
        req.setAttribute("orderNoParam", orderNo == null ? "" : orderNo);
        req.getRequestDispatcher("/admin/orders.jsp").forward(req, resp);
    }
}
