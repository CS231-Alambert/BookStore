// ========== AdminBookListServlet.java ==========
package com.bookstore.servlet.admin;

import com.bookstore.dao.BookDAO;
import com.bookstore.entity.Book;
import com.bookstore.util.PageUtil;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.List;
import java.util.logging.Logger;
import java.util.logging.Level;

@WebServlet("/admin/book/list")
public class AdminBookListServlet extends HttpServlet {
    private static final Logger LOGGER = Logger.getLogger(AdminBookListServlet.class.getName());
    private int pageSize = 10;
    
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String category = req.getParameter("category");
        String pageStr = req.getParameter("page");
        String action = req.getParameter("action");
        int cur = 1;
        if (pageStr != null) cur = Integer.parseInt(pageStr);
        
        BookDAO dao = new BookDAO();
        List<Book> books;
        int total;
        String currentCat = category;
        
        // Handle edit
        Book editBook = null;
        if ("edit".equals(action)) {
            String idStr = req.getParameter("id");
            if (idStr != null) {
                editBook = dao.findById(Integer.parseInt(idStr));
                req.setAttribute("editBook", editBook);
            }
        }
        
        if (category != null && !category.isEmpty() && !"全部".equals(category)) {
            total = dao.getTotalCountByCategory(category);
            books = dao.findWithPageByCategory(category, cur, pageSize);
        } else {
            total = dao.getTotalCount();
            books = dao.findWithPage(cur, pageSize);
            currentCat = "全部";
            category = null;
        }
        
        PageUtil<Book> pu = new PageUtil<>(pageSize, cur, total, books);
        req.setAttribute("pageUtil", pu);
        req.setAttribute("currentCategory", currentCat);
        req.setAttribute("categories", dao.findAllCategories());
        req.setAttribute("categoryParam", category == null ? "" : category);
        
        LOGGER.info("[AdminBookListServlet] Listing books: category=" + currentCat + ", page=" + cur);
        
        req.getRequestDispatcher("/admin/books.jsp").forward(req, resp);
    }
}
