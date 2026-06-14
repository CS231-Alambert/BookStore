# BookStore — Java Web 在线书店系统

> 基于 Jakarta Servlet/JSP + H2 Database + HikariCP 的企业级 Java Web 应用

[![Java](https://img.shields.io/badge/Java-8+-orange)](pom.xml)
[![Maven](https://img.shields.io/badge/Maven-WAR-blue)](pom.xml)
[![License](https://img.shields.io/badge/license-MIT-blue)](LICENSE)

---

## 项目概述

一个功能完整的在线图书商城系统，基于 MVC 架构设计，采用 Jakarta Servlet 6.0 + JSP + JSTL 技术栈。

### 核心特性

- **用户端**：图书浏览、搜索、购物车、订单管理
- **管理端**：图书 CRUD、分类管理、订单处理、用户管理
- **安全**：BCrypt 密码加密、CSRF 防护、Session 会话管理
- **数据**：H2 嵌入式数据库 + HikariCP 连接池
- **导出**：Apache POI 实现 Excel 订单导出

---

## 技术栈 / Tech Stack

| 层级 | 技术 | 说明 |
|------|------|------|
| **前端** | JSP + JSTL + EL + Bootstrap | 响应式界面，EL 表达式 |
| **Web 层** | Jakarta Servlet 6.0 | MVC 控制器 |
| **业务层** | Java Service Classes | DAO 模式封装 |
| **数据层** | H2 Database + HikariCP | 嵌入式数据库，高性能连接池 |
| **安全** | BCrypt + CSRF Filter | 密码哈希 + 跨站请求伪造防护 |
| **工具** | Apache POI | Excel 文件生成 |
| **构建** | Maven (WAR) | 标准 Web 应用打包 |

---

## 系统架构 / Architecture

```
┌─────────────────────────────────────────────────┐
│                  Browser (Client)                │
└────────────────────┬────────────────────────────┘
                     │ HTTP
                     ▼
┌─────────────────────────────────────────────────┐
│              Web Layer (JSP + Servlet)           │
│  ┌───────────┐  ┌──────────┐  ┌──────────────┐ │
│  │  index.jsp│  │ cart.jsp │  │ admin/*.jsp  │ │
│  └─────┬─────┘  └────┬─────┘  └──────┬───────┘ │
│        │              │               │         │
│  ┌─────┴──────────────┴───────────────┴───────┐ │
│  │         Servlet Controllers (20+)          │ │
│  └─────────────────┬─────────────────────────┘ │
└────────────────────┼───────────────────────────┘
                     │
┌────────────────────┼───────────────────────────┐
│              Business Layer (DAO)               │
│  ┌────────┐ ┌───────┐ ┌──────────┐ ┌────────┐ │
│  │BookDAO │ │UserDAO│ │OrderDAO  │ │CartDAO │ │
│  └───┬────┘ └───┬───┘ └────┬─────┘ └───┬────┘ │
│      │          │           │            │      │
│  ┌───┴──────────┴───────────┴────────────┴───┐ │
│  │           HikariCP Connection Pool         │ │
│  └──────────────────┬────────────────────────┘ │
└─────────────────────┼──────────────────────────┘
                      │
┌─────────────────────┼──────────────────────────┐
│              Data Layer                         │
│  ┌──────────────────┴────────────────────────┐ │
│  │            H2 Database (Embedded)          │ │
│  └───────────────────────────────────────────┘ │
└─────────────────────────────────────────────────┘
```

---

## 项目结构 / Project Structure

```
BookStore/
├── pom.xml                              # Maven 构建配置
├── README.md
├── plantuml/                            # UML 设计图
│   └── *.puml
└── src/
    └── main/
        ├── java/com/bookstore/
        │   ├── dao/                     # 数据访问层 (5 个 DAO)
        │   │   ├── BookDAO.java
        │   │   ├── CartDAO.java
        │   │   ├── CategoryDAO.java
        │   │   ├── OrderDAO.java
        │   │   └── UserDAO.java
        │   ├── entity/                  # 实体类 (6 个 Entity)
        │   │   ├── Book.java
        │   │   ├── Category.java
        │   │   ├── Order.java
        │   │   ├── OrderDetail.java
        │   │   ├── OrderItem.java
        │   │   └── User.java
        │   ├── filter/                  # 过滤器 (2 个)
        │   │   ├── AdminFilter.java     # 管理员权限
        │   │   └── CsrfFilter.java      # CSRF 防护
        │   ├── listener/
        │   │   └── AppContextListener.java
        │   ├── servlet/                 # 控制器 (20+ 个 Servlet)
        │   │   ├── admin/               # 后台管理
        │   │   └── *.java               # 前台业务
        │   └── util/                    # 工具类
        │       ├── DBUtil.java          # 数据库工具
        │       └── PageUtil.java        # 分页工具
        └── webapp/                      # Web 资源
            ├── *.jsp                    # 前台页面 (8 个)
            ├── admin/*.jsp              # 后台页面 (5 个)
            ├── css/                     # 样式
            ├── js/                      # 脚本
            └── WEB-INF/
                └── web.xml              # 部署描述
```

---

## 核心设计 / Design Highlights

### MVC 分层

```
Model (Entity + DAO) → View (JSP) → Controller (Servlet)
```

### DAO 模式

```java
// 数据访问接口
public interface BookDAO {
    List<Book> findAll();
    List<Book> findByCategory(int categoryId);
    Book findById(int id);
    List<Book> search(String keyword);
    void insert(Book book);
    void update(Book book);
    void delete(int id);
}
```

### 安全设计

- **BCrypt** 密码哈希存储
- **CSRF Token** 表单提交防护
- **AdminFilter** 后台权限拦截
- **Session** 会话管理

### 数据库

- H2 嵌入式数据库（零外部依赖）
- HikariCP 高性能连接池
- JDBC 参数化查询（防 SQL 注入）

---

## 快速开始 / Quick Start

### 环境要求

- JDK 8+
- Maven 3.6+
- Tomcat 10+ (或任何 Jakarta Servlet 6.0 兼容容器)

### 构建与运行

```bash
# 克隆
git clone git@github.com:CS231-Alambert/BookStore.git
cd BookStore

# 构建
mvn clean package

# 部署到 Tomcat
cp target/BookStore-1.0-SNAPSHOT.war $TOMCAT_HOME/webapps/

# 启动 Tomcat
$TOMCAT_HOME/bin/startup.sh

# 访问
# 前端: http://localhost:8080/BookStore/
# 后台: http://localhost:8080/BookStore/admin/ (需管理员权限)
```

### H2 数据库

系统启动后自动创建 H2 数据库。数据库文件位于用户目录下的 `~/.bookstore_db`。

---

## 功能清单 / Features

### 用户功能
- [x] 用户注册与登录
- [x] 图书分类浏览
- [x] 图书搜索
- [x] 分页展示
- [x] 购物车（添加/修改/删除）
- [x] 订单提交
- [x] 历史订单查看
- [x] 订单导出 (Excel)

### 管理员功能
- [x] 图书管理（增删改查）
- [x] 分类管理
- [x] 订单管理（状态更新）
- [x] 用户管理

---

## 📄 License

MIT

---

## 👤 作者 / Author

**Lambert Liu** (CS231-Alambert)
- GitHub: [@CS231-Alambert](https://github.com/CS231-Alambert)
- 计算机科学与技术（中外合作办学）
