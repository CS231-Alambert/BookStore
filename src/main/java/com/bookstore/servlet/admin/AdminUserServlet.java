// ========== AdminUserServlet.java ==========
package com.bookstore.servlet.admin;

import com.bookstore.dao.UserDAO;
import com.bookstore.entity.User;
import com.bookstore.util.PageUtil;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.List;
import java.util.logging.Logger;
import java.util.logging.Level;

@WebServlet("/admin/user/*")
public class AdminUserServlet extends HttpServlet {
    private static final Logger LOGGER = Logger.getLogger(AdminUserServlet.class.getName());
    private int pageSize = 10;

    // CSRF validation
    private boolean validateCsrfToken(HttpServletRequest req) {
        String sessionToken = (String) req.getSession().getAttribute("csrf_token");
        String paramToken = req.getParameter("csrf_token");
        return sessionToken != null && sessionToken.equals(paramToken);
    }

    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String path = req.getPathInfo();
        if (path == null) path = "/list";
        switch (path) {
            case "/list": list(req,resp); break;
            case "/add": showAddForm(req,resp); break;
            case "/resetPwd":
                if (!validateCsrfToken(req)) {
                    LOGGER.warning("[AdminUserServlet] CSRF validation failed: resetPwd");
                    resp.sendRedirect(req.getContextPath() + "/admin/user/list");
                    return;
                }
                resetPwd(req,resp); break;
            case "/delete":
                if (!validateCsrfToken(req)) {
                    LOGGER.warning("[AdminUserServlet] CSRF validation failed: delete");
                    resp.sendRedirect(req.getContextPath() + "/admin/user/list");
                    return;
                }
                delete(req,resp); break;
            default: resp.sendError(404);
        }
    }

    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String path = req.getPathInfo();
        if (path == null) path = "/add";
        switch (path) {
            case "/add": addUser(req,resp); break;
            default: resp.sendError(404);
        }
    }

    private void showAddForm(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        // Load user list and show add form
        int cur = 1;
        String pageStr = req.getParameter("page");
        if (pageStr != null) cur = Integer.parseInt(pageStr);
        UserDAO dao = new UserDAO();
        List<User> list = dao.findAllWithPage(cur, pageSize);
        int total = dao.getUserCount();
        PageUtil<User> pu = new PageUtil<>(pageSize, cur, total, list);
        req.setAttribute("pageUtil", pu);
        req.setAttribute("showAddForm", true);
        req.getRequestDispatcher("/admin/users.jsp").forward(req, resp);
    }

    private void addUser(HttpServletRequest req, HttpServletResponse resp) throws IOException, ServletException {
        // CSRF validation
        if (!validateCsrfToken(req)) {
            LOGGER.warning("[AdminUserServlet] CSRF validation failed: addUser");
            resp.sendRedirect(req.getContextPath() + "/admin/user/list");
            return;
        }

        req.setCharacterEncoding("UTF-8");
        String username = req.getParameter("username");
        String password = req.getParameter("password");
        String role = req.getParameter("role");

        // Param validation
        if (username == null || username.trim().isEmpty()) {
            req.setAttribute("error", "Username is required");
            showAddForm(req, resp);
            return;
        }
        if (password == null || password.isEmpty()) {
            req.setAttribute("error", "Password is required");
            showAddForm(req, resp);
            return;
        }

        // Check if username exists
        UserDAO dao = new UserDAO();
        if (dao.existsByUsername(username.trim())) {
            req.setAttribute("error", "Username already exists");
            showAddForm(req, resp);
            return;
        }

        User user = new User();
        user.setUsername(username.trim());
        user.setPassword(password);
        user.setRole(role != null ? role : "user");

        LOGGER.info("[AdminUserServlet] Admin adding user: username=" + user.getUsername() + ", role=" + user.getRole());

        if (dao.adminAddUser(user)) {
            resp.sendRedirect(req.getContextPath() + "/admin/user/list");
        } else {
            req.setAttribute("error", "Add user failed");
            showAddForm(req, resp);
        }
    }

    private void list(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        int cur = 1;
        String pageStr = req.getParameter("page");
        if (pageStr != null) cur = Integer.parseInt(pageStr);
        UserDAO dao = new UserDAO();
        List<User> list = dao.findAllWithPage(cur, pageSize);
        int total = dao.getUserCount();
        PageUtil<User> pu = new PageUtil<>(pageSize, cur, total, list);
        req.setAttribute("pageUtil", pu);
        req.getRequestDispatcher("/admin/users.jsp").forward(req, resp);
    }
    private void resetPwd(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        int id = Integer.parseInt(req.getParameter("id"));
        LOGGER.info("[AdminUserServlet] Resetting password: userId=" + id);
        new UserDAO().resetPassword(id);
        resp.sendRedirect(req.getContextPath() + "/admin/user/list");
    }
    private void delete(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        int id = Integer.parseInt(req.getParameter("id"));
        LOGGER.info("[AdminUserServlet] Deleting user: userId=" + id);
        if (id != 1) new UserDAO().deleteById(id);
        resp.sendRedirect(req.getContextPath() + "/admin/user/list");
    }
}
