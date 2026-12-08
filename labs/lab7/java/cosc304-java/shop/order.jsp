
<%@ page import="java.sql.*" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.HashMap" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="jdbc.jsp" %>
<!DOCTYPE html>
<html>
<head>
<title>BCML - Order Processing</title>
</head>
<body>

<%
Integer customerId = (Integer) session.getAttribute("customerId");

HashMap<String, Object> customer = new HashMap<>();

try (Connection con = getConnection()) {

    boolean invalidCart = true;
    boolean invalidCustomer = customerId == null;

    int orderId = -1;

    // Get customer information
    if (!invalidCustomer) {
        String getCustomerSQL = """
            SELECT *
            FROM customer
            WHERE customerId = ?
        """;

        try (PreparedStatement pstmt = con.prepareStatement(getCustomerSQL)) {
            pstmt.setInt(1, customerId);

            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    customer.put("customerId", rs.getInt("customerId"));
                    customer.put("firstName", rs.getString("firstName"));
                    customer.put("lastName", rs.getString("lastName"));
                    customer.put("address", rs.getString("address"));
                    customer.put("city", rs.getString("city"));
                    customer.put("state", rs.getString("state"));
                    customer.put("postalCode", rs.getString("postalCode"));
                    customer.put("country", rs.getString("country"));
                }
                else {
                    invalidCustomer = true;
                }
            }
        }
    }

    //ai start

    // Get existing shopping cart
    if (!invalidCustomer) {
        String getOrderSQL = """
            SELECT orderId
            FROM ordersummary
            WHERE customerId = ? AND totalAmount IS NULL
        """;

        try (PreparedStatement pstmt = con.prepareStatement(getOrderSQL)) {
            pstmt.setInt(1, customerId);

            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next())
                    orderId = rs.getInt("orderId");
            }
        }
    }

    // Get products from database cart
    ArrayList<Integer> productIds = new ArrayList<>();
    ArrayList<Double> prices = new ArrayList<>();
    ArrayList<Integer> quantities = new ArrayList<>();

    if (orderId != -1) {
        String getCartSQL = """
            SELECT productId, price, quantity
            FROM incart
            WHERE orderId = ?
        """;

        try (PreparedStatement pstmt = con.prepareStatement(getCartSQL)) {
            pstmt.setInt(1, orderId);

            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    productIds.add(rs.getInt("productId"));
                    prices.add(rs.getDouble("price"));
                    quantities.add(rs.getInt("quantity"));
                }
            }
        }
    }

    invalidCart = productIds.isEmpty();

    if (invalidCart) {
        out.println("<h2>Something went wrong..</h2>");
        out.println("<p>Your shopping cart is empty. Please add items to your cart before placing an order.</p>");
    }
    else if (invalidCustomer || customer.isEmpty()) {
        out.println("<h2>Something went wrong..</h2>");
        out.println("<p>Invalid customer ID. Please log in again.</p>");
    }
    else {
        con.setAutoCommit(false);

        // Save products to order
        String insertProductSQL = """
            INSERT INTO orderproduct
            (orderId, productId, price, quantity)
            VALUES (?, ?, ?, ?)
        """;

        int totalQuantity = 0;
        double totalAmount = 0.0;

        try (PreparedStatement pstmt = con.prepareStatement(insertProductSQL)) {

            for (int i = 0; i < productIds.size(); i++) {
                int productId = productIds.get(i);
                double price = prices.get(i);
                int qty = quantities.get(i);

                pstmt.setInt(1, orderId);
                pstmt.setInt(2, productId);
                pstmt.setDouble(3, price);
                pstmt.setInt(4, qty);
                pstmt.addBatch();

                totalQuantity += qty;
                totalAmount += price * qty;
            }

            pstmt.executeBatch();
        }

        // Update order summary
        String updateOrderSQL = """
            UPDATE ordersummary
            SET shiptoAddress = ?,
                shiptoCity = ?,
                shiptoState = ?,
                shiptoPostalCode = ?,
                shiptoCountry = ?,
                totalAmount = ?
            WHERE orderId = ?
        """;

        try (PreparedStatement pstmt = con.prepareStatement(updateOrderSQL)) {
            pstmt.setString(1, (String) customer.get("address"));
            pstmt.setString(2, (String) customer.get("city"));
            pstmt.setString(3, (String) customer.get("state"));
            pstmt.setString(4, (String) customer.get("postalCode"));
            pstmt.setString(5, (String) customer.get("country"));
            pstmt.setDouble(6, totalAmount);
            pstmt.setInt(7, orderId);

            pstmt.executeUpdate();
        }

        // Clear database shopping cart
        String deleteCartSQL = """
            DELETE FROM incart
            WHERE orderId = ?
        """;

        try (PreparedStatement pstmt = con.prepareStatement(deleteCartSQL)) {
            pstmt.setInt(1, orderId);
            pstmt.executeUpdate();
        }

        con.commit();

        //ai end
		//simple code and sql. output makes sense. 

        // Print order summary
        out.println("<h2>Thanks for ordering!</h2>");

        out.println("<div>");

        out.println("<div>");
        out.println("<p>");
        out.println("<strong>Order Confirmation</strong>: " + orderId + "<br />");
        out.println("Your order &#35;" + orderId + " has been successfully placed.");
        out.println("</p>");
        out.println("</div>");

        out.println("<div>");
        out.println("<p>");
        out.println(customer.get("firstName") + " " + customer.get("lastName") + "<br />");
        out.println(customer.get("address") + "<br />");
        out.println(customer.get("city") + ", " + customer.get("state") + " " + customer.get("postalCode"));
        out.println("</p>");
        out.println("</div>");

        out.println("<div>");
        out.println("<p><strong>Total</strong>: " + NumberFormat.getCurrencyInstance().format(totalAmount) + "</p>");
        out.println("</div>");

        out.println("</div>");

        out.println("<div>");
        out.println("<h3>Your Order (" + totalQuantity + " items)</h3>");

        String selectProductSQL = """
            SELECT P.productId, P.productName, O.quantity, O.price,
                   (O.quantity * O.price) AS total
            FROM orderproduct O
            JOIN product P ON O.productId = P.productId
            WHERE O.orderId = ?
        """;

        try (PreparedStatement pstmt = con.prepareStatement(selectProductSQL)) {
            pstmt.setInt(1, orderId);

            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    out.println("<div>");
                    out.println("<p>");
                    out.println("<strong>" + rs.getString("productName") + "</strong><br />");
                    out.println("Quantity: " + rs.getInt("quantity") + "<br />");
                    out.println("Price: " + NumberFormat.getCurrencyInstance().format(rs.getDouble("price")) + "<br />");
                    out.println("Total: " + NumberFormat.getCurrencyInstance().format(rs.getDouble("total")));
                    out.println("</p>");
                    out.println("</div>");
                }
            }
        }

        out.println("</div>");

        out.println("<p><a href='listprod.jsp'>Continue Shopping</a></p>");
        out.println("<p><a href='index.jsp'>Home</a></p>");
    }
}
catch (SQLException e) {
    out.println(e);
}
%>
</body>
</html>
