<%@page import="java.sql.*"%>
<%@page import="com.db.DBConnection"%>
<%
    if (session.getAttribute("adminUser") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<%
    String idParam = request.getParameter("id");
    String deltaParam = request.getParameter("delta");

    if (idParam != null && deltaParam != null) {
        try {
            int id = Integer.parseInt(idParam);
            int delta = Integer.parseInt(deltaParam);

            // GREATEST(0, ...) ensures stock never goes below 0
            String sql = "UPDATE PRODUCT SET STOCK_COUNT = GREATEST(0, STOCK_COUNT + ?) WHERE PROD_ID = ?";

            try (Connection con = DBConnection.getConnection();
                 PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, delta);
                ps.setInt(2, id);
                ps.executeUpdate();
            }
        } catch (Exception e) {
            out.println("Error updating stock: " + e.getMessage());
            return;
        }
    }
    response.sendRedirect("index.jsp");
%>