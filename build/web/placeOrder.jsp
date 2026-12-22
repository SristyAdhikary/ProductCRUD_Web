<%@page import="java.sql.*"%>
<%@page import="com.db.DBConnection"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    String msg = "error";
    String detail = "Invalid order request.";

    try {
        int prodId = Integer.parseInt(request.getParameter("prod_id"));
        String customerName = request.getParameter("customer_name").trim();
        int qty = Integer.parseInt(request.getParameter("quantity"));

        if (customerName.isEmpty() || qty <= 0) {
            detail = "Please enter your name and a quantity of at least 1.";
        } else {
            try (Connection con = DBConnection.getConnection()) {
                con.setAutoCommit(false);
                try {
                    double unitPrice = 0.0;
                    int currentStock = 0;

                    String selectSql = "SELECT UNIT_PRICE, STOCK_COUNT FROM PRODUCT WHERE PROD_ID = ? FOR UPDATE";
                    try (PreparedStatement psSel = con.prepareStatement(selectSql)) {
                        psSel.setInt(1, prodId);
                        try (ResultSet rs = psSel.executeQuery()) {
                            if (rs.next()) {
                                unitPrice = rs.getDouble("UNIT_PRICE");
                                currentStock = rs.getInt("STOCK_COUNT");
                            } else {
                                throw new Exception("Product not found.");
                            }
                        }
                    }

                    if (currentStock < qty) {
                        throw new Exception("Insufficient stock. Only " + currentStock + " units left.");
                    }

                    double totalPrice = unitPrice * qty;

                    String updateSql = "UPDATE PRODUCT SET STOCK_COUNT = STOCK_COUNT - ? WHERE PROD_ID = ?";
                    try (PreparedStatement psUpd = con.prepareStatement(updateSql)) {
                        psUpd.setInt(1, qty);
                        psUpd.setInt(2, prodId);
                        psUpd.executeUpdate();
                    }

                    String insertOrderSql = "INSERT INTO ORDERS (PROD_ID, CUSTOMER_NAME, QUANTITY, TOTAL_PRICE) VALUES (?, ?, ?, ?)";
                    try (PreparedStatement psOrd = con.prepareStatement(insertOrderSql)) {
                        psOrd.setInt(1, prodId);
                        psOrd.setString(2, customerName);
                        psOrd.setInt(3, qty);
                        psOrd.setDouble(4, totalPrice);
                        psOrd.executeUpdate();
                    }

                    con.commit();
                    msg = "success";
                    detail = "Order placed for " + qty + " unit(s)! Total: ₹" + String.format("%.2f", totalPrice);
                } catch (Exception txEx) {
                    con.rollback();
                    detail = txEx.getMessage();
                } finally {
                    con.setAutoCommit(true);
                }
            }
        }
    } catch (Exception e) {
        detail = "Order failed: " + e.getMessage();
    }

    String encodedDetail = java.net.URLEncoder.encode(detail, "UTF-8");
    response.sendRedirect("shop.jsp?status=" + msg + "&msg=" + encodedDetail);
%>