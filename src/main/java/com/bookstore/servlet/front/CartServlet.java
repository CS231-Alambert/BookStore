package com.bookstore.servlet.front;

import com.bookstore.dao.BookDAO;
import com.bookstore.dao.CartDAO;
import com.bookstore.entity.Book;
import com.bookstore.entity.User;
import com.bookstore.filter.CsrfFilter;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.net.URLEncoder;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.logging.Level;
import java.util.logging.Logger;

@WebServlet("/cart")
public class CartServlet extends HttpServlet {
    private static final Logger LOGGER = Logger.getLogger(CartServlet.class.getName());

    private boolean validateCsrfToken(HttpServletRequest req) {
        String sessionToken = (String) req.getSession().getAttribute(CsrfFilter.CSRF_TOKEN_ATTR);
        String requestToken = req.getParameter(CsrfFilter.CSRF_TOKEN_ATTR);
        return sessionToken != null && sessionToken.equals(requestToken);
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = req.getParameter("action");
        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");

        // Require login for cart operations
        if (user == null) {
            // If trying to add without login, fall back to session cart
            if ("add".equals(action)) {
                addToSessionCart(req, resp, session);
                return;
            }
            // For other actions, redirect to login
            resp.sendRedirect(req.getContextPath() + "/login.jsp?redirect=cart");
            return;
        }

        int userId = user.getId();
        CartDAO cartDAO = new CartDAO();

        if ("add".equals(action)) {
            int id = Integer.parseInt(req.getParameter("id"));
            String qtyParam = req.getParameter("quantity");
            int addQty = 1;
            if (qtyParam != null && !qtyParam.isEmpty()) {
                try {
                    addQty = Integer.parseInt(qtyParam);
                    if (addQty < 1) addQty = 1;
                    if (addQty > 99) addQty = 99;
                } catch (NumberFormatException e) {
                    addQty = 1;
                }
            }

            // Get list page state params for redirect
            String category = req.getParameter("category");
            String page = req.getParameter("page");

            StringBuilder redirectUrl = new StringBuilder(req.getContextPath() + "/books?added=true");
            if (category != null && !category.isEmpty()) {
                redirectUrl.append("&category=").append(URLEncoder.encode(category, "UTF-8"));
            }
            if (page != null && !page.isEmpty()) {
                redirectUrl.append("&page=").append(page);
            }

            Book book = new BookDAO().findById(id);
            if (book != null) {
                cartDAO.addItem(userId, id, addQty);
                LOGGER.info("[CartServlet] Added to DB cart: userId=" + userId + ", bookId=" + id + ", qty=" + addQty);
                resp.sendRedirect(redirectUrl.toString());
            } else {
                resp.sendRedirect(req.getContextPath() + "/books");
            }

        } else if ("remove".equals(action)) {
            int id = Integer.parseInt(req.getParameter("id"));
            cartDAO.removeItem(userId, id);
            LOGGER.info("[CartServlet] Removed from DB cart: userId=" + userId + ", bookId=" + id);
            resp.sendRedirect(req.getContextPath() + "/cart.jsp");

        } else if ("update".equals(action)) {
            int id = Integer.parseInt(req.getParameter("id"));
            int quantity = Integer.parseInt(req.getParameter("quantity"));
            if (quantity <= 0) {
                cartDAO.removeItem(userId, id);
            } else {
                cartDAO.updateQuantity(userId, id, quantity);
            }
            LOGGER.info("[CartServlet] DB cart qty updated: userId=" + userId + ", bookId=" + id + ", qty=" + quantity);
            resp.sendRedirect(req.getContextPath() + "/cart.jsp");

        } else if ("clear".equals(action)) {
            cartDAO.clearCart(userId);
            LOGGER.info("[CartServlet] DB cart cleared: userId=" + userId);
            resp.sendRedirect(req.getContextPath() + "/cart.jsp");

        } else if ("view".equals(action) || action == null) {
            resp.sendRedirect(req.getContextPath() + "/cart.jsp");

        } else {
            resp.sendRedirect(req.getContextPath() + "/cart.jsp");
        }
    }

    /**
     * Fallback: add to session cart when user is not logged in.
     * This preserves the anonymous browsing experience.
     */
    private void addToSessionCart(HttpServletRequest req, HttpServletResponse resp, HttpSession session)
            throws IOException {
        int id = Integer.parseInt(req.getParameter("id"));
        String qtyParam = req.getParameter("quantity");
        int addQty = 1;
        if (qtyParam != null && !qtyParam.isEmpty()) {
            try {
                addQty = Integer.parseInt(qtyParam);
                if (addQty < 1) addQty = 1;
                if (addQty > 99) addQty = 99;
            } catch (NumberFormatException e) {
                addQty = 1;
            }
        }

        Map<Integer, Integer> cart = (Map<Integer, Integer>) session.getAttribute("cart");
        if (cart == null) cart = new LinkedHashMap<>();

        String category = req.getParameter("category");
        String page = req.getParameter("page");

        StringBuilder redirectUrl = new StringBuilder(req.getContextPath() + "/books?added=true");
        if (category != null && !category.isEmpty()) {
            redirectUrl.append("&category=").append(URLEncoder.encode(category, "UTF-8"));
        }
        if (page != null && !page.isEmpty()) {
            redirectUrl.append("&page=").append(page);
        }

        Book book = new BookDAO().findById(id);
        if (book != null) {
            int currentQty = cart.getOrDefault(id, 0);
            cart.put(id, currentQty + addQty);
            session.setAttribute("cart", cart);
            LOGGER.info("[CartServlet] Added to session cart: bookId=" + id + ", qty=" + addQty);
            resp.sendRedirect(redirectUrl.toString());
        } else {
            resp.sendRedirect(req.getContextPath() + "/books");
        }
    }
}
