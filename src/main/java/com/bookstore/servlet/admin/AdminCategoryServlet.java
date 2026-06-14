// ========== AdminCategoryServlet.java ==========
package com.bookstore.servlet.admin;

import com.bookstore.dao.CategoryDAO;
import com.bookstore.entity.Category;
import com.bookstore.util.PageUtil;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.List;
import java.util.logging.Logger;
import java.util.logging.Level;

@WebServlet("/admin/category/*")
public class AdminCategoryServlet extends HttpServlet {
    private static final Logger LOGGER = Logger.getLogger(AdminCategoryServlet.class.getName());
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
            case "/add": req.getRequestDispatcher("/admin/category_add.jsp").forward(req,resp); break;
            case "/edit": showEdit(req,resp); break;
            case "/delete": 
                if (!validateCsrfToken(req)) {
                    LOGGER.warning("[AdminCategoryServlet] CSRF validation failed: delete");
                    resp.sendRedirect(req.getContextPath() + "/admin/category/list");
                    return;
                }
                delete(req,resp); break;
            default: resp.sendError(404);
        }
    }
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        // CSRF validation
        if (!validateCsrfToken(req)) {
            LOGGER.warning("[AdminCategoryServlet] CSRF validation failed: POST");
            resp.sendRedirect(req.getContextPath() + "/admin/category/list");
            return;
        }
        
        String path = req.getPathInfo();
        if ("/add".equals(path)) add(req,resp);
        else if ("/edit".equals(path)) update(req,resp);
        else doGet(req,resp);
    }
    private void list(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        int cur = 1;
        String pageStr = req.getParameter("page");
        if (pageStr != null) cur = Integer.parseInt(pageStr);
        CategoryDAO dao = new CategoryDAO();
        List<Category> list = dao.findWithPage(cur, pageSize);
        int total = dao.getTotalCount();
        PageUtil<Category> pu = new PageUtil<>(pageSize, cur, total, list);
        req.setAttribute("pageUtil", pu);
        
        // Edit category
        String editId = req.getParameter("id");
        if (editId != null) {
            Category c = dao.findById(Integer.parseInt(editId));
            req.setAttribute("editCategory", c);
        }
        
        req.getRequestDispatcher("/admin/categories.jsp").forward(req, resp);
    }
    private void showEdit(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        int id = Integer.parseInt(req.getParameter("id"));
        Category c = new CategoryDAO().findById(id);
        req.setAttribute("category", c);
        req.getRequestDispatcher("/admin/category_edit.jsp").forward(req, resp);
    }
    private void add(HttpServletRequest req, HttpServletResponse resp) throws IOException, ServletException {
        req.setCharacterEncoding("UTF-8");
        String name = req.getParameter("name");
        int sort = Integer.parseInt(req.getParameter("sortOrder"));
        Category c = new Category(0,name,sort);
        LOGGER.info("[AdminCategoryServlet] Adding category: " + name);
        if (new CategoryDAO().add(c)) resp.sendRedirect(req.getContextPath() + "/admin/category/list");
        else { req.setAttribute("error","Add failed"); req.getRequestDispatcher("/admin/category_add.jsp").forward(req,resp); }
    }
    private void update(HttpServletRequest req, HttpServletResponse resp) throws IOException, ServletException {
        req.setCharacterEncoding("UTF-8");
        int id = Integer.parseInt(req.getParameter("id"));
        String name = req.getParameter("name");
        int sort = Integer.parseInt(req.getParameter("sortOrder"));
        Category c = new Category(id,name,sort);
        LOGGER.info("[AdminCategoryServlet] Updating category: id=" + id + ", name=" + name);
        if (new CategoryDAO().update(c)) resp.sendRedirect(req.getContextPath() + "/admin/category/list");
        else { req.setAttribute("error","Update failed"); req.setAttribute("category",c); req.getRequestDispatcher("/admin/category_edit.jsp").forward(req,resp); }
    }
    private void delete(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        int id = Integer.parseInt(req.getParameter("id"));
        LOGGER.info("[AdminCategoryServlet] Deleting category: id=" + id);
        new CategoryDAO().delete(id);
        resp.sendRedirect(req.getContextPath() + "/admin/category/list");
    }
}
