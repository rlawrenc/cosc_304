<%@ page import="java.sql.*" %>
<%@ include file="auth.jsp" %>
<%@ include file="jdbc.jsp" %>
<%@ include file="escape.jspf" %>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>My Orders</title>
<link rel="stylesheet" href="css/account-orders.css">
</head>
<body>
<main class="page-shell orders-page">
<h1>My Orders</h1>
<%
String username = (String) session.getAttribute("authenticatedUser");
int customerId = -1;

try (Connection con = getConnection()) {
    String getCustomerIdSQL = "SELECT customerId FROM customer WHERE userid = ?";
    try (PreparedStatement pstmt = con.prepareStatement(getCustomerIdSQL)) {
        pstmt.setString(1, username);
        try (ResultSet rs = pstmt.executeQuery()) {
            if (rs.next()) {
                customerId = rs.getInt("customerId");
            }
        }
    } 
}
catch (SQLException e) {
   log("Error retrieving customer ID", e);
}
%>
<div class="orders-list">
<%
if (customerId != -1) {
    String getOrdersSQL = "SELECT orderId, orderDate, totalAmount, shiptoAddress, shiptoCity, shiptoPostalCode, shiptoCountry FROM ordersummary WHERE customerId = ?";
    try (Connection con = getConnection();
         PreparedStatement pstmt = con.prepareStatement(getOrdersSQL)) {
        pstmt.setInt(1, customerId);
        try (ResultSet rs = pstmt.executeQuery()) {
            while (rs.next()) {
                int orderId = rs.getInt("orderId");
                Date orderDate = rs.getDate("orderDate");
                double totalAmount = rs.getDouble("totalAmount");
                %>
                <article class="order-card">
                    <p>Order ID: <%= orderId %></p>
                    <p>Order Date: <%= orderDate %></p>
                    <p>Total Amount: $<%= totalAmount %></p>
                    <details class="order-section">
                        <summary>Order Details</summary>
                        <%
                        String getOrderDetailsSQL = "SELECT p.productName, op.quantity, op.price "
                                                   + "FROM orderproduct op "
                                                   + "JOIN product p ON op.productId = p.productId "
                                                   + "WHERE op.orderId = ?";
                        try (PreparedStatement detailsPstmt = con.prepareStatement(getOrderDetailsSQL)) {
                            detailsPstmt.setInt(1, orderId);
                            try (ResultSet detailsRs = detailsPstmt.executeQuery()) {
                                while (detailsRs.next()) {
                                    String productName = detailsRs.getString("productName");
                                    int quantity = detailsRs.getInt("quantity");
                                    double price = detailsRs.getDouble("price");
                                    %>
                                    <p>Product: <%= productName %>, Quantity: <%= quantity %>, Price: $<%= price %></p>
                                    <%
                                }
                            }
                        } %>
                    </details>
                    <details class="order-section">
                        <summary>Shipping Information</summary>
                        <p>Address: <%= rs.getString("shiptoAddress") %></p>
                        <p>City: <%= rs.getString("shiptoCity") %></p>
                        <p>Postal Code: <%= rs.getString("shiptoPostalCode") %></p>
                        <p>Country: <%= rs.getString("shiptoCountry") %></p>
                    </details>
                </article>
                <%
            }
        }
    }
    catch (SQLException e) {
        log("Error retrieving orders", e);
    }
}
else { %>
    <p class="empty-state">You have no orders. Check out our <a href="products.jsp">products</a> page to place an order.</p>
<% } %>
</div>
</main>
</body>
</html>
