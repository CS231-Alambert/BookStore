package com.bookstore;

import com.bookstore.dao.OrderDAO;
import com.bookstore.entity.Order;
import com.bookstore.entity.User;
import org.apache.poi.hssf.usermodel.HSSFWorkbook;
import org.apache.poi.ss.usermodel.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.io.OutputStream;
import java.util.List;

@WebServlet("/exportMyOrders")
public class ExportMyOrdersServlet extends HttpServlet {
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        User user = (User) req.getSession().getAttribute("user");
        if (user == null) { resp.sendRedirect(req.getContextPath() + "/login.jsp"); return; }
        List<Order> orders = new OrderDAO().findByUserId(user.getId());
        Workbook wb = new HSSFWorkbook();
        Sheet sheet = wb.createSheet("My Orders");
        String[] headers = {"Order No.","Total","Status","Order Time","Address","Phone"};
        String[] statusText = {"Unpaid","Paid","Shipping","Completed"};
        Row headerRow = sheet.createRow(0);
        for (int i=0;i<headers.length;i++) { headerRow.createCell(i).setCellValue(headers[i]); sheet.setColumnWidth(i,4000); }
        int rowNum=1;
        for (Order o : orders) {
            Row row = sheet.createRow(rowNum++);
            row.createCell(0).setCellValue(o.getOrderNo());
            row.createCell(1).setCellValue(o.getTotalAmount());
            row.createCell(2).setCellValue(statusText[o.getStatus()]);
            row.createCell(3).setCellValue(o.getCreateTime().toString());
            row.createCell(4).setCellValue(o.getAddress());
            row.createCell(5).setCellValue(o.getPhone());
        }
        resp.setContentType("application/vnd.ms-excel");
        resp.setHeader("Content-Disposition", "attachment; filename=my_orders.xls");
        try (OutputStream out = resp.getOutputStream()) { wb.write(out); }
        wb.close();
    }
}