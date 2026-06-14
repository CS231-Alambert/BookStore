package com.bookstore.servlet;

import com.bookstore.util.DBUtil;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.Statement;

@WebServlet("/testdb")
public class TestDBServlet extends HttpServlet {
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        resp.setContentType("text/plain");
        try (Connection conn = DBUtil.getConnection()) {
            Statement stmt = conn.createStatement();
            // Check if table exists
            ResultSet rs = stmt.executeQuery("SELECT COUNT(*) FROM users");
            rs.next();
            resp.getWriter().println("Database connected successfully. User count: " + rs.getInt(1));
        } catch (Exception e) {
            resp.getWriter().println("Database error: " + e.getMessage());
            e.printStackTrace();
        }
    }
}