
<%@ page import="java.sql.*" %>
<%@ include file="jdbc.jsp" %>
<%
    // Get the current shopping cart
    Integer customerId = (Integer) session.getAttribute("customerId");

    if (customerId == null)
    {
        response.sendRedirect("login.jsp");
        return;
    }

    try (Connection con = getConnection())
    {
        // Get the current shopping cart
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

        if (orderId != -1)
        {
            // Update product quantities
            ps = con.prepareStatement(
                "SELECT productId FROM incart WHERE orderId = ?"
            );
            ps.setInt(1, orderId);

            java.util.ArrayList<Integer> ids = new java.util.ArrayList<>();

            try (ResultSet rs = ps.executeQuery())
            {
                while (rs.next())
                    ids.add(rs.getInt("productId"));
            }

            for (Integer id : ids)
            {
                String value = request.getParameter("quantity_" + id);

                if (value != null)
                {
                    int quantity = Integer.parseInt(value);

                    if (quantity == 0)
                    {
                        ps = con.prepareStatement(
                            "DELETE FROM incart WHERE orderId = ? AND productId = ?"
                        );
                        ps.setInt(1, orderId);
                        ps.setInt(2, id);
                    }
                    else
                    {
                        ps = con.prepareStatement(
                            "UPDATE incart SET quantity = ? WHERE orderId = ? AND productId = ?"
                        );
                        ps.setInt(1, quantity);
                        ps.setInt(2, orderId);
                        ps.setInt(3, id);
                    }

                    ps.executeUpdate();
                }
            }
        }
    }

    response.sendRedirect("showcart.jsp");
%>
