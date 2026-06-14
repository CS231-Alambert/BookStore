package com.bookstore.listener;

import com.bookstore.util.DBUtil;
import jakarta.servlet.ServletContextEvent;
import jakarta.servlet.ServletContextListener;
import jakarta.servlet.annotation.WebListener;

@WebListener
public class AppContextListener implements ServletContextListener {
    @Override
    public void contextInitialized(ServletContextEvent sce) {
        System.out.println(">>> Application starting, initializing database <<<");
        try {
            DBUtil.init(sce.getServletContext());
            if (DBUtil.isInitialized()) {
                System.out.println(">>> Database initialized successfully <<<");
            } else {
                System.err.println(">>> Database initialization may have failed <<<");
            }
        } catch (Exception e) {
            System.err.println(">>> Database initialization error: " + e.getMessage());
            e.printStackTrace();
        }
    }
    
    @Override
    public void contextDestroyed(ServletContextEvent sce) {
        System.out.println(">>> Application shutting down <<<");
        DBUtil.shutdown();
    }
}