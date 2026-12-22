<%@page import="java.sql.*"%>
<%@page import="com.db.DBConnection"%>
<%
    if (session.getAttribute("adminUser") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<%
    int id = Integer.parseInt(request.getParameter("id"));
    String sql = "DELETE FROM PRODUCT WHERE PROD_ID = ?";

    try (Connection con = DBConnection.getConnection();
         PreparedStatement ps = con.prepareStatement(sql)) {
         
        ps.setInt(1, id);
        ps.executeUpdate();
        
        response.sendRedirect("index.jsp");
    } catch (Exception e) {
        out.println("Error deleting record: " + e.getMessage());
    }
%>