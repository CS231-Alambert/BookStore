package com.bookstore.servlet.front;

import com.bookstore.dao.BookDAO;
import com.bookstore.entity.Book;
import com.bookstore.util.DBUtil;
import com.bookstore.util.PageUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;

@WebServlet("/books")
public class BookListServlet extends HttpServlet {
    private static final Logger LOGGER = Logger.getLogger(BookListServlet.class.getName());
    private static final int DEFAULT_PAGE_SIZE = 5;

    @Override
    public void init() throws ServletException {
        System.out.println(">>> BookListServlet.init() called <<<");
        // Ensure DB initialized (fallback if listener didn't fire)
        try {
            if (!DBUtil.isInitialized()) {
                DBUtil.init(getServletContext());
            }
            System.out.println(">>> DB initialized <<<");
        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "DB init failed", e);
            e.printStackTrace();
        }
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        resp.setCharacterEncoding("UTF-8");
        
        String category = req.getParameter("category");
        String pageStr = req.getParameter("page");
        int currentPage = 1;
        int pageSize = DEFAULT_PAGE_SIZE;
        
        try {
            if (pageStr != null && !pageStr.isEmpty()) {
                currentPage = Integer.parseInt(pageStr);
                if (currentPage < 1) currentPage = 1;
            }
        } catch (NumberFormatException e) {
            LOGGER.log(Level.WARNING, "Invalid page number, using default: " + pageStr);
            currentPage = 1;
        }

        System.out.println(">>> BookListServlet handling request: category=" + category + ", page=" + currentPage);

        try {
            BookDAO dao = new BookDAO();
            List<Book> books;
            int totalCount;
            String currentCategory;

            // Get all categories
            List<String> categories = dao.findAllCategories();
            if (categories == null) {
                categories = new ArrayList<>();
            }
            req.setAttribute("categories", categories);

            // Query by category
            if (category != null && !category.isEmpty() && !"全部".equals(category)) {
                currentCategory = category;
                totalCount = dao.getTotalCountByCategory(category);
                books = dao.findWithPageByCategory(category, currentPage, pageSize);
            } else {
                currentCategory = "全部";
                category = null;
                totalCount = dao.getTotalCount();
                books = dao.findWithPage(currentPage, pageSize);
            }

            // Ensure books not null
            if (books == null) {
                books = new ArrayList<>();
            }

            System.out.println(">>> Query result: totalCount=" + totalCount + ", currentPage=" + currentPage + ", books.size=" + books.size());

            PageUtil<Book> pageUtil = new PageUtil<>(pageSize, currentPage, totalCount, books);
            req.setAttribute("pageUtil", pageUtil);
            req.setAttribute("currentCategory", currentCategory);
            req.setAttribute("categoryParam", category == null ? "" : category);

            req.getRequestDispatcher("/books.jsp").forward(req, resp);
            
        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "Unexpected error processing request", e);
            e.printStackTrace();
            
            // Fallback: return empty data
            req.setAttribute("categories", new ArrayList<>());
            req.setAttribute("currentCategory", "全部");
            req.setAttribute("categoryParam", "");
            req.setAttribute("pageUtil", new PageUtil<>(pageSize, 1, 0, new ArrayList<>()));
            req.setAttribute("errorMessage", "System busy, please try again later");
            
            req.getRequestDispatcher("/books.jsp").forward(req, resp);
        }
    }
}