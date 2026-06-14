// ========== AdminBookEditServlet.java ==========
package com.bookstore.servlet.admin;

import com.bookstore.dao.BookDAO;
import com.bookstore.entity.Book;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.logging.Logger;
import java.util.logging.Level;

@WebServlet("/admin/book/edit")
public class AdminBookEditServlet extends HttpServlet {
    private static final Logger LOGGER = Logger.getLogger(AdminBookEditServlet.class.getName());
    
    // CSRF validation
    private boolean validateCsrfToken(HttpServletRequest req) {
        String sessionToken = (String) req.getSession().getAttribute("csrf_token");
        String paramToken = req.getParameter("csrf_token");
        return sessionToken != null && sessionToken.equals(paramToken);
    }
    
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        int id = Integer.parseInt(req.getParameter("id"));
        Book book = new BookDAO().findById(id);
        req.setAttribute("book", book);
        req.setAttribute("categories", new BookDAO().findAllCategories());
        req.getRequestDispatcher("/admin/book_edit.jsp").forward(req, resp);
    }
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        // CSRF validation
        if (!validateCsrfToken(req)) {
            LOGGER.warning("[AdminBookEditServlet] CSRF validation failed");
            resp.sendRedirect(req.getContextPath() + "/admin/book/list");
            return;
        }
        
        req.setCharacterEncoding("UTF-8");
        Book book = new Book();
        book.setId(Integer.parseInt(req.getParameter("id")));
        book.setTitle(req.getParameter("title"));
        book.setAuthor(req.getParameter("author"));
        book.setPrice(Double.parseDouble(req.getParameter("price")));
        book.setCategory(req.getParameter("category"));
        book.setDescription(req.getParameter("description"));
        
        LOGGER.info("[AdminBookEditServlet] Updating book: id=" + book.getId() + ", title=" + book.getTitle());
        
        if (new BookDAO().update(book)) resp.sendRedirect(req.getContextPath() + "/admin/book/list");
        else { req.setAttribute("error","Update failed"); req.getRequestDispatcher("/admin/book_edit.jsp").forward(req,resp); }
    }
}
