// ========== AdminOrderExportServlet.java ==========
package com.bookstore.servlet.admin;

import com.bookstore.dao.OrderDAO;
import com.bookstore.entity.Order;
import org.apache.poi.hssf.usermodel.HSSFWorkbook;
import org.apache.poi.ss.usermodel.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.io.OutputStream;
import java.util.List;

@WebServlet("/admin/order/export")
public class AdminOrderExportServlet extends HttpServlet {
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String status = req.getParameter("status");
        String orderNo = req.getParameter("orderNo");
        OrderDAO dao = new OrderDAO();
        List<Order> orders;
        if (orderNo != null && !orderNo.isEmpty()) orders = dao.findByOrderNoWithPage(orderNo, 1, Integer.MAX_VALUE);
        else if (status != null && !status.isEmpty() && !"all".equals(status)) orders = dao.findByStatusWithPage(Integer.parseInt(status), 1, Integer.MAX_VALUE);
        else orders = dao.findAllWithPage(1, Integer.MAX_VALUE);
        Workbook wb = new HSSFWorkbook();
        Sheet sheet = wb.createSheet("Orders");
        String[] headers = {"Order No","User ID","Total","Status","Order Time","Address","Phone"};
        String[] statusText = {"Unpaid","Paid","Shipping","Completed"};
        Row header = sheet.createRow(0);
        for (int i=0;i<headers.length;i++) { header.createCell(i).setCellValue(headers[i]); sheet.setColumnWidth(i,4000); }
        int rowNum=1;
        for (Order o : orders) {
            Row row = sheet.createRow(rowNum++);
            row.createCell(0).setCellValue(o.getOrderNo());
            row.createCell(1).setCellValue(o.getUserId());
            row.createCell(2).setCellValue(o.getTotalAmount());
            row.createCell(3).setCellValue(statusText[o.getStatus()]);
            row.createCell(4).setCellValue(o.getCreateTime().toString());
            row.createCell(5).setCellValue(o.getAddress());
            row.createCell(6).setCellValue(o.getPhone());
        }
        resp.setContentType("application/vnd.ms-excel");
        resp.setHeader("Content-Disposition", "attachment; filename=orders.xls");
        try (OutputStream out = resp.getOutputStream()) { wb.write(out); }
        wb.close();
    }
}
