package com.bookstore.servlet.front;

import com.bookstore.dao.BookDAO;
import com.bookstore.dao.CartDAO;
import com.bookstore.dao.OrderDAO;
import com.bookstore.entity.Book;
import com.bookstore.entity.Order;
import com.bookstore.entity.OrderItem;
import com.bookstore.entity.User;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.*;

@WebServlet("/checkout")
public class CheckoutServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");

        // Not logged in, redirect to login
        if (user == null) {
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        // Read cart from database
        CartDAO cartDAO = new CartDAO();
        Map<Integer, Integer> cart = cartDAO.getCartItems(user.getId());

        // Cart is empty, redirect to cart
        if (cart.isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/cart.jsp");
            return;
        }

        // Pass user info to frontend
        req.setAttribute("userName", user.getUsername());

        // Generate CSRF token
        if (session.getAttribute("csrf_token") == null) {
            session.setAttribute("csrf_token", UUID.randomUUID().toString().replace("-", ""));
        }

        req.getRequestDispatcher("/checkout.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");

        // Not logged in, redirect to login
        if (user == null) {
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        // Read cart from database
        CartDAO cartDAO = new CartDAO();
        Map<Integer, Integer> cart = cartDAO.getCartItems(user.getId());

        // Cart is empty, redirect to cart
        if (cart.isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/cart.jsp");
            return;
        }

        // Get shipping info
        String name = req.getParameter("name");
        String phone = req.getParameter("phone");
        String address = req.getParameter("address");

        // Validate required fields
        if (name == null || name.trim().isEmpty()) {
            req.setAttribute("error", "Please enter recipient name");
            req.getRequestDispatcher("/checkout.jsp").forward(req, resp);
            return;
        }
        if (phone == null || phone.trim().isEmpty()) {
            req.setAttribute("error", "Please enter phone number");
            req.getRequestDispatcher("/checkout.jsp").forward(req, resp);
            return;
        }
        if (address == null || address.trim().isEmpty()) {
            req.setAttribute("error", "Please enter shipping address");
            req.getRequestDispatcher("/checkout.jsp").forward(req, resp);
            return;
        }

        // Combine shipping info
        String fullAddress = name + "，" + phone + "，" + address;

        // Get book info and calc total
        BookDAO bookDAO = new BookDAO();
        double subtotal = 0;
        List<OrderItem> items = new ArrayList<>();

        for (Map.Entry<Integer, Integer> entry : cart.entrySet()) {
            Book book = bookDAO.findById(entry.getKey());
            if (book != null) {
                subtotal += book.getPrice() * entry.getValue();
                items.add(new OrderItem(0, book.getId(), entry.getValue(), book.getPrice()));
            }
        }

        double freight = subtotal > 99 ? 0 : 10;
        double total = subtotal + freight;

        // Generate order no
        String orderNo = "ORD" + System.currentTimeMillis() + (int)(Math.random()*1000);

        // Create order
        Order order = new Order(orderNo, user.getId(), total, 0, fullAddress, phone);
        OrderDAO orderDao = new OrderDAO();

        // Save order with all items in a single transaction
        int orderId = orderDao.saveOrderWithItems(order, items);
        if (orderId == -1) {
            req.setAttribute("error", "Order submission failed, please retry");
            req.getRequestDispatcher("/checkout.jsp").forward(req, resp);
            return;
        }

        // Clear cart from database
        cartDAO.clearCart(user.getId());

        // Pass order info to success page
        req.setAttribute("orderNo", orderNo);
        req.setAttribute("total", total);
        req.getRequestDispatcher("/order_success.jsp").forward(req, resp);
    }
}
