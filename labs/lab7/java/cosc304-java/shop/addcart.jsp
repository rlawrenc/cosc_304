
<%@ page import="java.util.HashMap, java.util.ArrayList, java.sql.*" %>
<%@ include file="jdbc.jsp" %>
<%
    String id = request.getParameter("id");
    String name = request.getParameter("name");
    String price = request.getParameter("price");

    if (id == null || id.isBlank() || name == null || price == null)
    {
        response.sendError(400, "Missing product information.");
        return;
    }

    Integer customerId = (Integer) session.getAttribute("customerId");

    if (customerId == null)
    {
        response.sendRedirect("login.jsp");
        return;
    }

    try (Connection con = getConnection())
    {
        // Get existing cart
        PreparedStatement ps = con.prepareStatement(
            "SELECT orderId FROM ordersummary WHERE customerId = ? AND totalAmount IS NULL"
        );
        ps.setInt(1, customerId);

        int orderId = -1;

        try (ResultSet rs = ps.executeQuery())
        {
            if (rs.next())
                orderId = rs.getInt("orderId");
        }

        // Create cart if needed
        if (orderId == -1)
        {
            ps = con.prepareStatement(
                "INSERT INTO ordersummary (customerId, orderDate) VALUES (?, GETDATE())",
                Statement.RETURN_GENERATED_KEYS// learned from online resources, lost page 
            );
            ps.setInt(1, customerId);
            ps.executeUpdate();

            try (ResultSet rs = ps.getGeneratedKeys())
            {
                if (rs.next())
                    orderId = rs.getInt(1);
            }
        }

        // Add product or increase quantity
        ps = con.prepareStatement(
            "IF EXISTS (SELECT * FROM incart WHERE orderId = ? AND productId = ?) " +
            "UPDATE incart SET quantity = quantity + 1 WHERE orderId = ? AND productId = ? " +
            "ELSE INSERT INTO incart (orderId, customerId, productId, quantity, price) " +
            "VALUES (?, ?, ?, 1, ?)"//if not already in cart, add to cart with quantity 1
        );

        ps.setInt(1, orderId);
        ps.setInt(2, Integer.parseInt(id));
        ps.setInt(3, orderId);
        ps.setInt(4, Integer.parseInt(id));
        ps.setInt(5, orderId);
        ps.setInt(6, customerId);
        ps.setInt(7, Integer.parseInt(id));
        ps.setBigDecimal(8, new java.math.BigDecimal(price));

        ps.executeUpdate();
    }

    response.sendRedirect("showcart.jsp");
%>
