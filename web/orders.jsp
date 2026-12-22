<%@page import="java.sql.*"%>
<%@page import="com.db.DBConnection"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    if (session.getAttribute("adminUser") == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    int totalOrders = 0;
    int totalUnitsSold = 0;
    double totalRevenue = 0.0;

    String sumSql = "SELECT COUNT(*) AS total_orders, "
                  + "COALESCE(SUM(QUANTITY), 0) AS total_units, "
                  + "COALESCE(SUM(TOTAL_PRICE), 0) AS total_rev "
                  + "FROM ORDERS";

    try (Connection con = DBConnection.getConnection();
         Statement st = con.createStatement();
         ResultSet rsSum = st.executeQuery(sumSql)) {
        if (rsSum.next()) {
            totalOrders = rsSum.getInt("total_orders");
            totalUnitsSold = rsSum.getInt("total_units");
            totalRevenue = rsSum.getDouble("total_rev");
        }
    } catch (Exception e) {
        // Error shown cleanly in table below
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Order History - Product Inventory</title>
    <style>
        * { box-sizing: border-box; margin: 0; padding: 0; }
        body {
            font-family: 'Segoe UI', system-ui, sans-serif;
            background: #f1f5f9;
            color: #1e293b;
            line-height: 1.5;
        }
        .summary-wrapper {
            max-width: 1100px;
            margin: 28px auto 0;
            padding: 0 20px;
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 20px;
        }
        @media (max-width: 720px) {
            .summary-wrapper { grid-template-columns: 1fr; }
        }
        .stat-card {
            background: #fff;
            border-radius: 12px;
            padding: 18px 22px;
            border: 1px solid #e2e8f0;
            border-left: 4px solid #4f46e5;
            box-shadow: 0 2px 4px rgba(0,0,0,0.03);
        }
        .stat-card.green { border-left-color: #16a34a; }
        .stat-card.amber { border-left-color: #d97706; }
        .stat-label { font-size: 0.78rem; text-transform: uppercase; letter-spacing: 0.05em; color: #64748b; font-weight: 600; }
        .stat-value { font-size: 1.55rem; font-weight: 700; color: #0f172a; margin-top: 4px; }

        .container { max-width: 1100px; margin: 24px auto 40px; padding: 0 20px; }
        .card {
            background: #fff;
            border-radius: 12px;
            padding: 24px;
            border: 1px solid #e2e8f0;
            box-shadow: 0 4px 6px -1px rgba(0,0,0,0.05);
        }
        .card-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 18px;
            padding-bottom: 12px;
            border-bottom: 1px solid #e2e8f0;
            flex-wrap: wrap;
            gap: 10px;
        }
        .btn-group { display: flex; gap: 10px; }
        .btn {
            padding: 8px 14px;
            border-radius: 8px;
            font-size: 0.85rem;
            font-weight: 600;
            text-decoration: none;
            border: none;
            cursor: pointer;
        }
        .btn-print { background: #4f46e5; color: #fff; }
        .btn-print:hover { background: #4338ca; }
        .btn-back { background: #e2e8f0; color: #1e293b; }
        .table-wrap { overflow-x: auto; }
        table { width: 100%; border-collapse: collapse; text-align: left; }
        th {
            background: #f8fafc;
            color: #64748b;
            font-size: 0.78rem;
            text-transform: uppercase;
            letter-spacing: 0.05em;
            padding: 12px 14px;
            border-bottom: 2px solid #e2e8f0;
        }
        td { padding: 13px 14px; border-bottom: 1px solid #e2e8f0; font-size: 0.92rem; }
        tr:hover { background: #f8fafc; }
        .badge-cat {
            background: #e0e7ff;
            color: #3730a3;
            padding: 3px 10px;
            border-radius: 999px;
            font-size: 0.8rem;
            font-weight: 600;
        }

        @media print {
            .top-nav, footer, .btn-group { display: none !important; }
            body { background: #fff; }
            .card, .stat-card { box-shadow: none; border: 1px solid #cbd5e1; }
        }
    </style>
</head>
<body>

    <%@ include file="header.jsp" %>

    <div class="summary-wrapper">
        <div class="stat-card">
            <div class="stat-label">Total Orders</div>
            <div class="stat-value"><%= totalOrders %></div>
        </div>
        <div class="stat-card amber">
            <div class="stat-label">Total Units Sold</div>
            <div class="stat-value"><%= totalUnitsSold %></div>
        </div>
        <div class="stat-card green">
            <div class="stat-label">Total Sales Revenue</div>
            <div class="stat-value">₹<%= String.format("%,.2f", totalRevenue) %></div>
        </div>
    </div>

    <div class="container">
        <div class="card">
            <div class="card-header">
                <h2>Customer Order History (INNER JOIN: ORDERS + PRODUCT)</h2>
                <div class="btn-group">
                    <a href="index.jsp" class="btn btn-back">&larr; Dashboard</a>
                    <button type="button" class="btn btn-print" onclick="window.print()">Print / Save PDF</button>
                </div>
            </div>

            <div class="table-wrap">
                <table>
                    <thead>
                        <tr>
                            <th>Order ID</th>
                            <th>Customer Name</th>
                            <th>Product</th>
                            <th>Category</th>
                            <th>Qty</th>
                            <th>Total Price</th>
                            <th>Order Date</th>
                        </tr>
                    </thead>
                    <tbody>
                    <%
                        String joinSql = "SELECT o.ORDER_ID, o.CUSTOMER_NAME, p.PROD_NAME, p.CATEGORY, "
                                       + "o.QUANTITY, o.TOTAL_PRICE, o.ORDER_DATE "
                                       + "FROM ORDERS o "
                                       + "INNER JOIN PRODUCT p ON o.PROD_ID = p.PROD_ID "
                                       + "ORDER BY o.ORDER_DATE DESC";
                        int rows = 0;
                        try (Connection con = DBConnection.getConnection();
                             PreparedStatement ps = con.prepareStatement(joinSql);
                             ResultSet rs = ps.executeQuery()) {
                            while (rs.next()) {
                                rows++;
                    %>
                        <tr>
                            <td><strong>#<%= rs.getInt("ORDER_ID") %></strong></td>
                            <td><%= rs.getString("CUSTOMER_NAME") %></td>
                            <td><%= rs.getString("PROD_NAME") %></td>
                            <td><span class="badge-cat"><%= rs.getString("CATEGORY") %></span></td>
                            <td><%= rs.getInt("QUANTITY") %></td>
                            <td>₹<%= String.format("%,.2f", rs.getDouble("TOTAL_PRICE")) %></td>
                            <td><%= rs.getTimestamp("ORDER_DATE") %></td>
                        </tr>
                    <%
                            }
                            if (rows == 0) {
                    %>
                        <tr>
                            <td colspan="7" style="text-align:center; color:#64748b; padding:24px;">
                                No orders recorded yet. Place an order from the Storefront (shop.jsp) to see it here!
                            </td>
                        </tr>
                    <%
                            }
                        } catch (Exception e) {
                            out.println("<tr><td colspan='7' style='color:red;'>Error: " + e.getMessage() + "</td></tr>");
                        }
                    %>
                    </tbody>
                </table>
            </div>
        </div>
    </div>

    <%@ include file="footer.jsp" %>

</body>
</html>
