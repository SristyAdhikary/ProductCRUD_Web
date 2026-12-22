<%@page import="java.sql.*"%>
<%@page import="com.db.DBConnection"%>
<%@page pageEncoding="UTF-8" trimDirectiveWhitespaces="true"%>
<%
    if (session.getAttribute("adminUser") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<%
    response.setContentType("text/csv; charset=UTF-8");
    response.setHeader("Content-Disposition", "attachment; filename=\"inventory_report.csv\"");

    // UTF-8 BOM ensures Excel opens special characters cleanly
    out.write('\ufeff');
    out.println("Product ID,Product Name,Category,Stock Count,Unit Price (INR),Total Valuation (INR),Status");

    String sql = "SELECT PROD_ID, PROD_NAME, CATEGORY, STOCK_COUNT, UNIT_PRICE FROM PRODUCT ORDER BY PROD_ID ASC";

    try (Connection con = DBConnection.getConnection();
         Statement st = con.createStatement();
         ResultSet rs = st.executeQuery(sql)) {

        while (rs.next()) {
            int id = rs.getInt("PROD_ID");
            String name = rs.getString("PROD_NAME").replace("\"", "\"\"");
            String category = rs.getString("CATEGORY").replace("\"", "\"\"");
            int stock = rs.getInt("STOCK_COUNT");
            double price = rs.getDouble("UNIT_PRICE");
            double valuation = stock * price;
            String status = (stock < 10) ? "Low Stock" : "In Stock";

            out.println(
                id + ",\"" + name + "\",\"" + category + "\"," +
                stock + "," + String.format("%.2f", price) + "," +
                String.format("%.2f", valuation) + "," + status
            );
        }
    } catch (Exception e) {
        out.println("Error generating CSV: " + e.getMessage());
    }
%>