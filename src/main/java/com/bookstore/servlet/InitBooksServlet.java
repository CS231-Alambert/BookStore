package com.bookstore.servlet;

import com.bookstore.util.DBUtil;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.Statement;
import java.sql.ResultSet;

@WebServlet("/initBooks")
public class InitBooksServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        resp.setContentType("text/plain;charset=UTF-8");
        PrintWriter out = resp.getWriter();
        
        try {
            // Ensure DB initialized
            if (!DBUtil.isInitialized()) {
                DBUtil.init(getServletContext());
            }
            
            try (Connection conn = DBUtil.getConnection(); Statement stmt = conn.createStatement()) {
                // Clear table first
                stmt.execute("DELETE FROM books");
                out.println("Cleared books table");
                
                // Insert one by one (H2 2.x compat)
                String[][] books = {
                    {"Thinking in Java", "Bruce Eckel", "108.0", "Programming", "Definitive guide to Java programming fundamentals and best practices"},
                    {"Understanding the JVM", "Zhou Zhiming", "89.0", "Programming", "In-depth exploration of JVM internals and performance tuning"},
                    {"The Three-Body Problem", "Liu Cixin", "68.0", "Science Fiction & Fantasy", "A landmark work of Chinese science fiction exploring first contact"},
                    {"Sapiens: A Brief History of Humankind", "Yuval Noah Harari", "98.0", "History", "A sweeping narrative of humanity''s evolution and cultural development"},
                    {"To Live", "Yu Hua", "45.0", "Literary Fiction", "A powerful story of resilience and survival through turbulent times"},
                    {"Python Crash Course", "Eric Matthes", "79.0", "Programming", "A hands-on introduction to Python programming for beginners"},
                    {"Introduction to Algorithms", "Thomas H. Cormen", "128.0", "Programming", "Comprehensive textbook on algorithm design and analysis"},
                    {"The Foundation Series", "Isaac Asimov", "98.0", "Science Fiction & Fantasy", "Epic sci-fi saga of psychohistory and the fall of galactic empires"},
                    {"Ming: Days of Glory", "Dangnian Mingyue", "89.0", "History", "An engaging and accessible history of the Ming dynasty"},
                    {"One Hundred Years of Solitude", "Gabriel García Márquez", "56.0", "Literary Fiction", "A landmark of magical realism chronicling the Buendía family"},
                    {"Dream of the Red Chamber", "Cao Xueqin", "78.0", "Literary Fiction", "One of China''s Four Great Classical Novels, a masterpiece of literary fiction"},
                    {"The Miracles of the Namiya General Store", "Keigo Higashino", "42.0", "Literary Fiction", "A heartwarming and magical tale of connections across time"},
                    {"A Brief History of Time", "Stephen Hawking", "68.0", "Popular Science", "A landmark exploration of cosmology, black holes, and the nature of the universe"},
                    {"Design Patterns", "Gang of Four", "85.0", "Programming", "The seminal catalog of reusable object-oriented design patterns"},
                    {"The Kite Runner", "Khaled Hosseini", "36.0", "Literary Fiction", "A deeply moving story of redemption, friendship, and betrayal"},
                    {"Journey to the West", "Wu Cheng''en", "65.0", "Literary Fiction", "One of China''s Four Great Classical Novels, an epic adventure of pilgrimage"},
                    {"Data Structures and Algorithms", "Yan Weimin", "52.0", "Programming", "Foundational textbook on data structures and algorithmic problem-solving"},
                    {"The Decline and Fall of the Roman Empire", "Edward Gibbon", "148.0", "History", "The monumental historical work tracing the fall of ancient Rome"},
                    {"The Science of Interstellar", "Kip Thorne", "78.0", "Popular Science", "A journey through the astrophysics behind the film Interstellar"},
                    {"The Little Prince", "Antoine de Saint-Exupéry", "28.0", "Literary Fiction", "A timeless philosophical tale of innocence, love, and human nature"}
                };
                
                int inserted = 0;
                for (String[] book : books) {
                    String sql = String.format(
                        "INSERT INTO books (title, author, price, category, description) VALUES ('%s', '%s', %s, '%s', '%s')",
                        book[0], book[1], book[2], book[3], book[4]
                    );
                    stmt.execute(sql);
                    inserted++;
                    out.println("Inserted: " + book[0]);
                }
                
                // Verify insert result
                ResultSet rs = stmt.executeQuery("SELECT COUNT(*) FROM books");
                rs.next();
                int count = rs.getInt(1);
                
                out.println("\nSuccessfully inserted " + inserted + " book records");
                out.println("Books table count: " + count);
            }
        } catch (Exception e) {
            out.println("Error: " + e.getMessage());
            e.printStackTrace();
        }
    }
}