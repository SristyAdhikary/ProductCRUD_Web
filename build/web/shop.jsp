<%@page import="java.sql.*"%>
<%@page import="com.db.DBConnection"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    String status = request.getParameter("status");
    String alertMsg = request.getParameter("msg");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Product Storefront</title>
    <style>
        body { font-family: 'Segoe UI', sans-serif; background: #f1f5f9; color: #1e293b; margin: 0; }
        .navbar { background: linear-gradient(135deg, #1e1b4b, #4f46e5); color: #fff; padding: 18px 40px; display: flex; justify-content: space-between; align-items: center; }
        .navbar a { color: #fff; text-decoration: none; font-size: 0.85rem; background: rgba(255,255,255,0.15); padding: 6px 14px; border-radius: 20px; }
        .container { max-width: 1100px; margin: 28px auto; padding: 0 20px; }
        .alert { padding: 12px 16px; border-radius: 8px; margin-bottom: 18px; font-weight: 600; }
        .alert.success { background: #dcfce7; color: #166534; }
        .alert.error { background: #fee2e2; color: #991b1b; }
        .grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(260px, 1fr)); gap: 20px; }
        .prod-card { background: #fff; border: 1px solid #e2e8f0; border-radius: 12px; padding: 20px; box-shadow: 0 2px 6px rgba(0,0,0,0.04); }
        .cat { font-size: 0.78rem; font-weight: 700; color: #4f46e5; text-transform: uppercase; }
        .name { font-size: 1.1rem; font-weight: 700; margin: 6px 0; }
        .price { font-size: 1.2rem; font-weight: 700; color: #0f172a; margin-bottom: 6px; }
        .stock { font-size: 0.85rem; color: #64748b; margin-bottom: 14px; }
        input { width: 100%; padding: 8px; border: 1px solid #cbd5e1; border-radius: 6px; margin-bottom: 8px; box-sizing: border-box; }
        button { width: 100%; padding: 9px; background: #4f46e5; color: #fff; border: none; border-radius: 6px; font-weight: 600; cursor: pointer; }
        button:disabled { background: #94a3b8; cursor: not-allowed; }
    </style>
</head>
<body>
    <div class="navbar">
        <h1>Customer Storefront</h1>
        <a href="login.jsp">Admin Panel</a>
    </div>
    <div class="container">
        <% if (alertMsg != null && !alertMsg.isEmpty()) { %>
            <div class="alert <%= "success".equals(status) ? "success" : "error" %>"><%= alertMsg %></div>
        <% } %>

        <div class="grid">
        <%
            try (Connection con = DBConnection.getConnection();
                 Statement st = con.createStatement();
                 ResultSet rs = st.executeQuery("SELECT * FROM PRODUCT ORDER BY PROD_ID ASC")) {
                while (rs.next()) {
                    int id = rs.getInt("PROD_ID");
                    String name = rs.getString("PROD_NAME");
                    String cat = rs.getString("CATEGORY");
                    int stock = rs.getInt("STOCK_COUNT");
                    double price = rs.getDouble("UNIT_PRICE");
        %>
            <div class="prod-card">
                <div class="cat"><%= cat %></div>
                <div class="name"><%= name %></div>
                <div class="price">₹<%= String.format("%.2f", price) %></div>
                <div class="stock">Available: <strong><%= stock %></strong> units</div>
                <form action="placeOrder.jsp" method="post">
                    <input type="hidden" name="prod_id" value="<%= id %>">
                    <input type="text" name="customer_name" placeholder="Your Name" required <%= (stock <= 0) ? "disabled" : "" %>>
                    <input type="number" name="quantity" min="1" max="<%= stock %>" value="1" required <%= (stock <= 0) ? "disabled" : "" %>>
                    <button type="submit" <%= (stock <= 0) ? "disabled" : "" %>>
                        <%= (stock <= 0) ? "Out of Stock" : "Buy Now" %>
                    </button>
                </form>
            </div>
        <%
                }
            } catch (Exception e) {
                out.println("<p style='color:red;'>Error loading storefront: " + e.getMessage() + "</p>");
            }
        %>
        </div>
    </div>
</body>
</html>