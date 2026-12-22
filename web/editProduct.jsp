<%@page import="java.sql.*"%>
<%@page import="com.db.DBConnection"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    if (session.getAttribute("adminUser") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Edit Product</title>
    <style>
        * { box-sizing: border-box; margin: 0; padding: 0; }
        body {
            font-family: 'Segoe UI', system-ui, -apple-system, sans-serif;
            background-color: #f1f5f9;
            color: #1e293b;
            display: flex;
            justify-content: center;
            align-items: center;
            min-height: 100vh;
            padding: 20px;
        }
        .card {
            background: #ffffff;
            width: 100%;
            max-width: 440px;
            border-radius: 12px;
            padding: 28px;
            box-shadow: 0 10px 15px -3px rgba(0,0,0,0.08);
            border: 1px solid #e2e8f0;
        }
        h2 {
            font-size: 1.2rem;
            margin-bottom: 20px;
            padding-bottom: 12px;
            border-bottom: 1px solid #e2e8f0;
            color: #0f172a;
        }
        .form-group { margin-bottom: 16px; }
        label {
            display: block;
            font-size: 0.85rem;
            font-weight: 600;
            color: #334155;
            margin-bottom: 6px;
        }
        input[type="text"], input[type="number"] {
            width: 100%;
            padding: 10px 12px;
            border: 1px solid #cbd5e1;
            border-radius: 8px;
            font-size: 0.95rem;
        }
        input:focus {
            outline: none;
            border-color: #4f46e5;
            box-shadow: 0 0 0 3px rgba(79, 70, 229, 0.15);
        }
        .btn-row { display: flex; gap: 10px; margin-top: 20px; }
        .btn-update {
            flex: 1;
            background-color: #4f46e5;
            color: white;
            padding: 11px;
            border: none;
            border-radius: 8px;
            font-size: 0.95rem;
            font-weight: 600;
            cursor: pointer;
        }
        .btn-update:hover { background-color: #4338ca; }
        .btn-cancel {
            padding: 11px 18px;
            background-color: #f1f5f9;
            color: #475569;
            text-decoration: none;
            border-radius: 8px;
            font-size: 0.95rem;
            font-weight: 600;
            text-align: center;
        }
        .btn-cancel:hover { background-color: #e2e8f0; }
    </style>
</head>
<body>
    <div class="card">
        <h2>Edit Product Details</h2>
        <%
            int id = Integer.parseInt(request.getParameter("id"));
            String sql = "SELECT * FROM PRODUCT WHERE PROD_ID = ?";

            try (Connection con = DBConnection.getConnection();
                 PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setInt(1, id);
                ResultSet rs = ps.executeQuery();
                if (rs.next()) {
        %>
        <form action="updateProduct.jsp" method="post">
            <input type="hidden" name="prod_id" value="<%= rs.getInt("PROD_ID") %>">

            <div class="form-group">
                <label>Product Name</label>
                <input type="text" name="prod_name" value="<%= rs.getString("PROD_NAME") %>" required>
            </div>

            <div class="form-group">
                <label>Category</label>
                <input type="text" name="category" value="<%= rs.getString("CATEGORY") %>" required>
            </div>

            <div class="form-group">
                <label>Stock Count</label>
                <input type="number" name="stock_count" value="<%= rs.getInt("STOCK_COUNT") %>" min="0" required>
            </div>

            <div class="form-group">
                <label>Unit Price (₹)</label>
                <input type="number" step="0.01" name="unit_price" value="<%= rs.getDouble("UNIT_PRICE") %>" min="0" required>
            </div>

            <div class="btn-row">
                <button type="submit" class="btn-update">Update Product</button>
                <a href="index.jsp" class="btn-cancel">Cancel</a>
            </div>
        </form>
        <%
                }
            } catch (Exception e) {
                out.println("<p style='color:red;'>Error loading product: " + e.getMessage() + "</p>");
            }
        %>
    </div>
</body>
</html>