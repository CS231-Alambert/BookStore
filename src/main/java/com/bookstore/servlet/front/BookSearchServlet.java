package com.bookstore.servlet.front;

import com.bookstore.dao.BookDAO;
import com.bookstore.entity.Book;
import com.google.gson.Gson;
import com.google.gson.GsonBuilder;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.logging.Level;
import java.util.logging.Logger;

@WebServlet("/api/book/search")
public class BookSearchServlet extends HttpServlet {
    private static final Logger LOGGER = Logger.getLogger(BookSearchServlet.class.getName());
    private static final Gson gson = new GsonBuilder().create();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        resp.setCharacterEncoding("UTF-8");
        resp.setContentType("application/json;charset=UTF-8");
        
        PrintWriter out = resp.getWriter();
        Map<String, Object> result = new HashMap<>();
        
        try {
            // Get search params
            String title = req.getParameter("title");
            String author = req.getParameter("author");
            String description = req.getParameter("description");
            String category = req.getParameter("category");
            
            // Param validation
            if (title != null) title = title.trim();
            if (author != null) author = author.trim();
            if (description != null) description = description.trim();
            if (category != null) category = category.trim();
            
            LOGGER.info("[BookSearchServlet] Search request: title=" + title +
                       ", author=" + author + ", description=" + description + ", category=" + category);
            
            // Check at least one search condition
            boolean hasCondition = (title != null && !title.isEmpty()) ||
                                  (author != null && !author.isEmpty()) ||
                                  (description != null && !description.isEmpty()) ||
                                  (category != null && !category.isEmpty() && !"全部".equals(category));
            
            if (!hasCondition) {
                result.put("success", true);
                result.put("data", new ArrayList<>());
                result.put("total", 0);
                result.put("message", "Please enter search criteria");
                out.print(gson.toJson(result));
                return;
            }
            
            // Execute search
            BookDAO dao = new BookDAO();
            List<Book> books = dao.advancedSearch(title, author, description, category);
            
            if (books == null) {
                books = new ArrayList<>();
            }
            
            // Build response data
            List<Map<String, Object>> dataList = new ArrayList<>();
            for (Book book : books) {
                Map<String, Object> item = new HashMap<>();
                item.put("id", book.getId());
                item.put("title", book.getTitle() != null ? book.getTitle() : "");
                item.put("author", book.getAuthor() != null ? book.getAuthor() : "");
                item.put("price", book.getPrice());
                item.put("category", book.getCategory() != null ? book.getCategory() : "");
                item.put("description", book.getDescription() != null ? book.getDescription() : "");
                dataList.add(item);
            }
            
            result.put("success", true);
            result.put("data", dataList);
            result.put("total", books.size());
            result.put("message", books.isEmpty() ? "No matching books found" : "Found " + books.size() + " book(s)");
            
            LOGGER.info("[BookSearchServlet] Returning " + books.size() + " results");
            out.print(gson.toJson(result));
            
        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "Search processing failed", e);
            result.put("success", false);
            result.put("data", new ArrayList<>());
            result.put("total", 0);
            result.put("message", "Search failed: " + e.getMessage());
            out.print(gson.toJson(result));
        }
    }
}
