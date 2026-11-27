<%@ page import="java.sql.*,java.util.ArrayList,java.util.List" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="jdbc.jsp" %>
<%@ include file="escape.jspf" %>
<!DOCTYPE html>
<html lang="en">
<head><meta charset="UTF-8"><title>Shipment Processing</title></head>
<body>
<%@ include file="header.jsp" %>
<h2>Process Shipment</h2>
<%
String orderIdText = request.getParameter("orderId");
int orderId = -1;
try
{
    orderId = Integer.parseInt(orderIdText == null ? "" : orderIdText.trim());
    if (orderId <= 0) throw new NumberFormatException();
}
catch (NumberFormatException ex)
{
    out.println("<p>Invalid order ID.</p>");
}

if (orderId > 0)
{
    boolean success = false;
    String error = null;
    List<String> itemMessages = new ArrayList<>();

    try (Connection con = getConnection())
    {
        con.setAutoCommit(false);
        try
        {
            // Read every line item before creating/updating anything.
            List<int[]> items = new ArrayList<>();
            String orderSql = "SELECT productId, quantity FROM orderproduct "
                            + "WHERE orderId = ? ORDER BY productId";
            try (PreparedStatement ps = con.prepareStatement(orderSql))
            {
                ps.setInt(1, orderId);
                try (ResultSet rs = ps.executeQuery())
                {
                    while (rs.next())
                        items.add(new int[] {rs.getInt("productId"), rs.getInt("quantity")});
                }
            }
            if (items.isEmpty())
                throw new IllegalArgumentException("Order not found or contains no products.");

            // This shipment record and ALL inventory changes commit together.
            try (PreparedStatement ps = con.prepareStatement(
                    "INSERT INTO shipment (shipmentDate, warehouseId) VALUES (GETDATE(), 1)"))
            {
                ps.executeUpdate();
            }

            String inventorySql = "SELECT quantity FROM productinventory WITH (UPDLOCK, HOLDLOCK) "
                                + "WHERE warehouseId = 1 AND productId = ?";
            String updateSql = "UPDATE productinventory SET quantity = quantity - ? "
                             + "WHERE warehouseId = 1 AND productId = ? AND quantity >= ?";
            try (PreparedStatement stock = con.prepareStatement(inventorySql);
                 PreparedStatement update = con.prepareStatement(updateSql))
            {
                for (int[] item : items)
                {
                    int productId = item[0];
                    int quantity = item[1];
                    if (quantity <= 0)
                        throw new IllegalArgumentException("Invalid quantity for product " + productId);

                    stock.setInt(1, productId);
                    int available = -1;
                    try (ResultSet rs = stock.executeQuery())
                    {
                        if (rs.next()) available = rs.getInt("quantity");
                    }
                    if (available < quantity)
                        throw new IllegalStateException("Insufficient inventory for product "
                            + productId + ": requested " + quantity + ", available "
                            + Math.max(available, 0) + ".");

                    // Guard the UPDATE as well, so inventory can never go negative.
                    update.setInt(1, quantity);
                    update.setInt(2, productId);
                    update.setInt(3, quantity);
                    if (update.executeUpdate() != 1)
                        throw new SQLException("Inventory update failed for product " + productId);

                    itemMessages.add("<li>Product " + productId + ": shipped "
                        + quantity + ", inventory " + available + " &rarr; "
                        + (available - quantity) + "</li>");
                }
            }
            con.commit();
            success = true;
        }
        catch (Exception ex)
        {
            try { con.rollback(); }
            catch (SQLException rollbackEx) { log("Shipment rollback failed", rollbackEx); }

            if (ex instanceof IllegalArgumentException || ex instanceof IllegalStateException)
                error = ex.getMessage();
            else
            {
                log("Shipment transaction failed", ex);
                error = "Unable to process shipment. Check the Tomcat logs.";
            }
        }
    }
    catch (SQLException ex)
    {
        log("Unable to connect for shipment processing", ex);
        error = "Unable to process shipment. Check the Tomcat logs.";
    }

    if (success)
    {
        out.println("<p><strong>Shipment successfully processed for order "
            + orderId + ".</strong></p>");
        out.println("<ul>");
        for (String itemMessage : itemMessages) out.println(itemMessage);
        out.println("</ul>");
    }
    else
    {
        out.println("<p><strong>Shipment not completed.</strong> "
            + escapeHtml(error == null ? "An unexpected error occurred." : error) + "</p>");
        out.println("<p>No shipment or inventory changes were committed.</p>");
    }
}
%>
<p><a href="index.jsp">Main Page</a></p>
</body>
</html>
