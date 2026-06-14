package com.bookstore.util;

import com.zaxxer.hikari.HikariConfig;
import com.zaxxer.hikari.HikariDataSource;
import java.sql.*;
import jakarta.servlet.ServletContext;
import java.util.logging.Level;
import java.util.logging.Logger;

public class DBUtil {
    private static HikariDataSource dataSource;
    private static volatile boolean initialized = false;
    private static final Logger LOGGER = Logger.getLogger(DBUtil.class.getName());

    // Whether to enable seed data initialization (controlled via system property)
    private static final boolean SEED_ENABLED =
        !"false".equalsIgnoreCase(System.getProperty("db.seed.enabled", "true"));

    public static synchronized void init(ServletContext context) {
        if (initialized) {
            LOGGER.info(">>> DBUtil.init() already initialized, skipping <<<");
            return;
        }
        LOGGER.info(">>> DBUtil.init() invoked, starting DB init <<<");
        try {
            String dbPath = context.getRealPath("/") + "WEB-INF/db/bookstore";
            String url = "jdbc:h2:" + dbPath + ";MODE=MySQL;DATABASE_TO_LOWER=TRUE;CASE_INSENSITIVE_IDENTIFIERS=TRUE";

            LOGGER.info(">>> DB URL: " + url);

            // Create DB directory first
            java.io.File dbDir = new java.io.File(context.getRealPath("/") + "WEB-INF/db");
            if (!dbDir.exists()) {
                dbDir.mkdirs();
                LOGGER.info(">>> Creating DB dir: " + dbDir.getAbsolutePath());
            }

            // Configure HikariCP connection pool
            HikariConfig config = new HikariConfig();
            config.setJdbcUrl(url);
            config.setUsername("sa");
            config.setPassword("");
            config.setDriverClassName("org.h2.Driver");
            config.setMaximumPoolSize(10);
            config.setMinimumIdle(2);
            config.setConnectionTimeout(5000);
            config.setIdleTimeout(300000);
            config.setMaxLifetime(600000);
            dataSource = new HikariDataSource(config);
            LOGGER.info(">>> HikariCP connection pool initialized (maxPoolSize=10) <<<");

            createTables();
            initialized = true;
            LOGGER.info(">>> DB init OK, path: " + dbPath);
        } catch (Exception e) {
            LOGGER.severe(">>> DB init failed: " + e.getMessage());
        }
    }

    public static boolean isInitialized() {
        return initialized;
    }

    public static Connection getConnection() throws SQLException {
        if (dataSource == null) {
            throw new SQLException("Connection pool not initialized, call init() first");
        }
        return dataSource.getConnection();
    }

    public static void shutdown() {
        if (dataSource != null && !dataSource.isClosed()) {
            dataSource.close();
            initialized = false;
            LOGGER.info(">>> HikariCP connection pool shut down <<<");
        }
    }

    private static void createTables() throws SQLException {
        LOGGER.info(">>> Executing createTables() <<<");
        
        // CREATE TABLE statements (try-with-resources for auto-close)
        String createUsersTable = 
            "CREATE TABLE IF NOT EXISTS users (" +
            "id INT AUTO_INCREMENT PRIMARY KEY, " +
            "username VARCHAR(50) UNIQUE NOT NULL, " +
            "password VARCHAR(100) NOT NULL, " +  // Increased length for BCrypt hash
            "role VARCHAR(20) DEFAULT 'user')";
        
        String createBooksTable = 
            "CREATE TABLE IF NOT EXISTS books (" +
            "id INT AUTO_INCREMENT PRIMARY KEY, " +
            "title VARCHAR(100) NOT NULL, " +
            "author VARCHAR(50), " +
            "price DOUBLE, " +
            "category VARCHAR(50), " +
            "description VARCHAR(500))";
        
        String createCategoryTable = 
            "CREATE TABLE IF NOT EXISTS category (" +
            "id INT AUTO_INCREMENT PRIMARY KEY, " +
            "name VARCHAR(50) UNIQUE NOT NULL, " +
            "sort_order INT DEFAULT 0)";
        
        String createOrdersTable = 
            "CREATE TABLE IF NOT EXISTS orders (" +
            "id INT AUTO_INCREMENT PRIMARY KEY, " +
            "order_no VARCHAR(50) NOT NULL UNIQUE, " +
            "user_id INT NOT NULL, " +
            "total_amount DOUBLE NOT NULL, " +
            "status INT DEFAULT 0, " +
            "create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP, " +
            "address VARCHAR(200), " +
            "phone VARCHAR(20))";
        
        String createOrderItemsTable =
            "CREATE TABLE IF NOT EXISTS order_items (" +
            "id INT AUTO_INCREMENT PRIMARY KEY, " +
            "order_id INT NOT NULL, " +
            "book_id INT NOT NULL, " +
            "quantity INT NOT NULL, " +
            "price DOUBLE NOT NULL)";

        String createCartItemsTable =
            "CREATE TABLE IF NOT EXISTS cart_items (" +
            "id INT AUTO_INCREMENT PRIMARY KEY, " +
            "user_id INT NOT NULL, " +
            "book_id INT NOT NULL, " +
            "quantity INT NOT NULL DEFAULT 1, " +
            "UNIQUE (user_id, book_id))";

        // Seed data
        String[] seedCategories = {
            "INSERT INTO category (name, sort_order) VALUES ('Programming',1)",
            "INSERT INTO category (name, sort_order) VALUES ('Science Fiction & Fantasy',2)",
            "INSERT INTO category (name, sort_order) VALUES ('History',3)",
            "INSERT INTO category (name, sort_order) VALUES ('Literary Fiction',4)",
            "INSERT INTO category (name, sort_order) VALUES ('Popular Science',5)"
        };
        
        String[] seedBooks = {
            "INSERT INTO books (title, author, price, category, description) VALUES ('Thinking in Java', 'Bruce Eckel', 108.0, 'Programming', 'Definitive guide to Java programming fundamentals and best practices')",
            "INSERT INTO books (title, author, price, category, description) VALUES ('Understanding the JVM', 'Zhou Zhiming', 89.0, 'Programming', 'In-depth exploration of JVM internals and performance tuning')",
            "INSERT INTO books (title, author, price, category, description) VALUES ('The Three-Body Problem', 'Liu Cixin', 68.0, 'Science Fiction & Fantasy', 'A landmark work of Chinese science fiction exploring first contact')",
            "INSERT INTO books (title, author, price, category, description) VALUES ('Sapiens: A Brief History of Humankind', 'Yuval Noah Harari', 98.0, 'History', 'A sweeping narrative of humanity''s evolution and cultural development')",
            "INSERT INTO books (title, author, price, category, description) VALUES ('To Live', 'Yu Hua', 45.0, 'Literary Fiction', 'A powerful story of resilience and survival through turbulent times')",
            "INSERT INTO books (title, author, price, category, description) VALUES ('Python Crash Course', 'Eric Matthes', 79.0, 'Programming', 'A hands-on introduction to Python programming for beginners')",
            "INSERT INTO books (title, author, price, category, description) VALUES ('Introduction to Algorithms', 'Thomas H. Cormen', 128.0, 'Programming', 'Comprehensive textbook on algorithm design and analysis')",
            "INSERT INTO books (title, author, price, category, description) VALUES ('The Foundation Series', 'Isaac Asimov', 98.0, 'Science Fiction & Fantasy', 'Epic sci-fi saga of psychohistory and the fall of galactic empires')",
            "INSERT INTO books (title, author, price, category, description) VALUES ('Ming: Days of Glory', 'Dangnian Mingyue', 89.0, 'History', 'An engaging and accessible history of the Ming dynasty')",
            "INSERT INTO books (title, author, price, category, description) VALUES ('One Hundred Years of Solitude', 'Gabriel García Márquez', 56.0, 'Literary Fiction', 'A landmark of magical realism chronicling the Buendía family')",
            "INSERT INTO books (title, author, price, category, description) VALUES ('Dream of the Red Chamber', 'Cao Xueqin', 78.0, 'Literary Fiction', 'One of China''s Four Great Classical Novels, a masterpiece of literary fiction')",
            "INSERT INTO books (title, author, price, category, description) VALUES ('The Miracles of the Namiya General Store', 'Keigo Higashino', 42.0, 'Literary Fiction', 'A heartwarming and magical tale of connections across time')",
            "INSERT INTO books (title, author, price, category, description) VALUES ('A Brief History of Time', 'Stephen Hawking', 68.0, 'Popular Science', 'A landmark exploration of cosmology, black holes, and the nature of the universe')",
            "INSERT INTO books (title, author, price, category, description) VALUES ('Design Patterns', 'Gang of Four', 85.0, 'Programming', 'The seminal catalog of reusable object-oriented design patterns')",
            "INSERT INTO books (title, author, price, category, description) VALUES ('The Kite Runner', 'Khaled Hosseini', 36.0, 'Literary Fiction', 'A deeply moving story of redemption, friendship, and betrayal')",
            "INSERT INTO books (title, author, price, category, description) VALUES ('Journey to the West', 'Wu Cheng''en', 65.0, 'Literary Fiction', 'One of China''s Four Great Classical Novels, an epic adventure of pilgrimage')",
            "INSERT INTO books (title, author, price, category, description) VALUES ('Data Structures and Algorithms', 'Yan Weimin', 52.0, 'Programming', 'Foundational textbook on data structures and algorithmic problem-solving')",
            "INSERT INTO books (title, author, price, category, description) VALUES ('The Decline and Fall of the Roman Empire', 'Edward Gibbon', 148.0, 'History', 'The monumental historical work tracing the fall of ancient Rome')",
            "INSERT INTO books (title, author, price, category, description) VALUES ('The Science of Interstellar', 'Kip Thorne', 78.0, 'Popular Science', 'A journey through the astrophysics behind the film Interstellar')",
            "INSERT INTO books (title, author, price, category, description) VALUES ('The Little Prince', 'Antoine de Saint-Exupéry', 28.0, 'Literary Fiction', 'A timeless philosophical tale of innocence, love, and human nature')"
        };
        
        try (Connection conn = getConnection()) {
            conn.setAutoCommit(false);

            try (Statement stmt = conn.createStatement()) {
                // 1. Create tables
                LOGGER.info("Creating/checking users table...");
                stmt.execute(createUsersTable);

                LOGGER.info("Creating/checking books table...");
                stmt.execute(createBooksTable);

                LOGGER.info("Creating/checking category table...");
                stmt.execute(createCategoryTable);

                LOGGER.info("Creating/checking orders table...");
                stmt.execute(createOrdersTable);

                LOGGER.info("Creating/checking order_items table...");
                stmt.execute(createOrderItemsTable);

                LOGGER.info("Creating/checking cart_items table...");
                stmt.execute(createCartItemsTable);

                // 2. Insert initial categories (only if empty)
                ResultSet rs = stmt.executeQuery("SELECT COUNT(*) FROM category");
                rs.next();
                if (rs.getInt(1) == 0) {
                    LOGGER.info("Inserting initial categories...");
                    for (String sql : seedCategories) {
                        stmt.execute(sql);
                    }
                } else {
                    LOGGER.info("Category table has data, skipping");
                }

                // 3. Insert initial books (only if empty)
                rs = stmt.executeQuery("SELECT COUNT(*) FROM books");
                rs.next();
                int bookCount = rs.getInt(1);
                LOGGER.info("Books table record count: " + bookCount);

                if (bookCount == 0 && SEED_ENABLED) {
                    LOGGER.info("Preparing to insert 20 books...");
                    for (String sql : seedBooks) {
                        stmt.execute(sql);
                    }
                    LOGGER.info("Inserted 20 books");
                } else if (bookCount > 0) {
                    LOGGER.info("Books table has data, skipping");
                } else {
                    LOGGER.info("seed.enabled=false, skipping seed data");
                }

                // 4. Ensure admin account exists (BCrypt)
                rs = stmt.executeQuery("SELECT COUNT(*) FROM users WHERE username='admin'");
                rs.next();
                if (rs.getInt(1) == 0) {
                    LOGGER.info("Creating admin account...");
                    // Hash admin password with BCrypt
                    String adminHash = org.mindrot.jbcrypt.BCrypt.hashpw("admin123", org.mindrot.jbcrypt.BCrypt.gensalt());
                    stmt.execute("INSERT INTO users (username, password, role) VALUES ('admin', '" + adminHash + "', 'admin')");
                } else {
                    LOGGER.info("Admin account exists");
                }

                conn.commit();
                LOGGER.info(">>> createTables() done <<<");
            } catch (SQLException e) {
                conn.rollback();
                throw e;
            }
        }
    }
}
