<%@page import="java.sql.*"%>
<%@page import="com.db.DBConnection"%>
<%
    if (session.getAttribute("adminUser") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<%
    int id = Integer.parseInt(request.getParameter("prod_id"));
    String name = request.getParameter("prod_name");
    String category = request.getParameter("category");
    int stock = Integer.parseInt(request.getParameter("stock_count"));
    double price = Double.parseDouble(request.getParameter("unit_price"));

    String sql = "UPDATE PRODUCT SET PROD_NAME=?, CATEGORY=?, STOCK_COUNT=?, UNIT_PRICE=? WHERE PROD_ID=?";

    try (Connection con = DBConnection.getConnection();
         PreparedStatement ps = con.prepareStatement(sql)) {
         
        ps.setString(1, name);
        ps.setString(2, category);
        ps.setInt(3, stock);
        ps.setDouble(4, price);
        ps.setInt(5, id);
        ps.executeUpdate();
        
        response.sendRedirect("index.jsp");
    } catch (Exception e) {
        out.println("Error updating record: " + e.getMessage());
    }
%>