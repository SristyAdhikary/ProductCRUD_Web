<%@page import="java.sql.*"%>
<%@page import="com.db.DBConnection"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    String errorMsg = "";
    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String username = request.getParameter("username");
        String password = request.getParameter("password");

        String sql = "SELECT ADMIN_ID, USERNAME, FULL_NAME FROM ADMIN WHERE USERNAME = ? AND PASSWORD = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, username);
            ps.setString(2, password);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    session.setAttribute("adminUser", rs.getString("USERNAME"));
                    session.setAttribute("adminName", rs.getString("FULL_NAME"));
                    response.sendRedirect("index.jsp");
                    return;
                } else {
                    errorMsg = "Invalid username or password.";
                }
            }
        } catch (Exception e) {
            errorMsg = "Login error: " + e.getMessage();
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Admin Login - Product Inventory</title>
    <style>
        body { font-family: 'Segoe UI', sans-serif; background: #f1f5f9; display: flex; justify-content: center; align-items: center; height: 100vh; margin: 0; }
        .login-box { background: #fff; padding: 28px; border-radius: 12px; width: 360px; box-shadow: 0 4px 12px rgba(0,0,0,0.08); border: 1px solid #e2e8f0; }
        h2 { margin-bottom: 16px; color: #1e1b4b; }
        .form-group { margin-bottom: 14px; }
        label { display: block; font-size: 0.85rem; font-weight: 600; margin-bottom: 6px; color: #334155; }
        input { width: 100%; padding: 10px; border: 1px solid #cbd5e1; border-radius: 8px; box-sizing: border-box; }
        button { width: 100%; padding: 11px; background: #4f46e5; color: #fff; border: none; border-radius: 8px; font-weight: 600; cursor: pointer; }
        button:hover { background: #4338ca; }
        .err { color: #dc2626; font-size: 0.85rem; margin-bottom: 12px; }
        .links { margin-top: 14px; text-align: center; font-size: 0.85rem; }
        .links a { color: #4f46e5; text-decoration: none; }
    </style>
</head>
<body>
    <div class="login-box">
        <h2>Admin Sign In</h2>
        <% if (!errorMsg.isEmpty()) { %>
            <div class="err"><%= errorMsg %></div>
        <% } %>
        <form method="post">
            <div class="form-group">
                <label>Username</label>
                <input type="text" name="username" required>
            </div>
            <div class="form-group">
                <label>Password</label>
                <input type="password" name="password" required>
            </div>
            <button type="submit">Login</button>
        </form>
        <div class="links">
            <a href="shop.jsp">Go to Customer Storefront</a>
        </div>
    </div>
</body>
</html>
