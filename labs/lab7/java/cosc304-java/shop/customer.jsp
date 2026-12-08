<%@ page import="java.sql.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="auth.jsp" %>
<%@ include file="jdbc.jsp" %>
<%@ include file="escape.jspf" %>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8"><title>Customer Information</title>
</head>
<body>
<h1>Customer Information</h1>
<%
String userName = (String) session.getAttribute("authenticatedUser");
String sql = "SELECT customerId, firstName, lastName, email, phonenum, "
           + "address, city, state, postalCode, country, userid "
        + "FROM customer WHERE userid = ?";

try (Connection con = getConnection();
     PreparedStatement ps = con.prepareStatement(sql))
{
    ps.setString(1, userName);
    try (ResultSet rs = ps.executeQuery())
    {
        if (rs.next())
        {
            int customerId = rs.getInt("customerId");
            // Cancel an order - lab 9 ai
            if (request.getParameter("cancelOrder") != null)
            {
                int orderId = Integer.parseInt(request.getParameter("orderId"));
                con.setAutoCommit(false);
                try
                {
                    String deleteSql = "DELETE FROM orderproduct "
                                    + "WHERE orderId = ? AND orderId IN "
                                    + "(SELECT orderId FROM ordersummary WHERE customerId = ?)";

                    try (PreparedStatement deletePs = con.prepareStatement(deleteSql))
                    {
                        deletePs.setInt(1, orderId);
                        deletePs.setInt(2, customerId);
                        deletePs.executeUpdate();
                    }

                    deleteSql = "DELETE FROM ordersummary WHERE orderId = ? AND customerId = ?";

                    int deleted;

                    try (PreparedStatement deletePs = con.prepareStatement(deleteSql))
                    {
                        deletePs.setInt(1, orderId);
                        deletePs.setInt(2, customerId);
                        deleted = deletePs.executeUpdate();
                    }

                    con.commit();

                    if (deleted > 0)
                        out.println("<p>Order cancelled successfully.</p>");
                    else
                        out.println("<p>Order could not be cancelled.</p>");
                }
                catch (SQLException ex)
                {
                    con.rollback();
                    throw ex;
                }
                finally
                {
                    con.setAutoCommit(true);
                }
            }
                                


            //customer info - from lab 8, untouched by lab 9
            String[] columns = {"customerId", "firstName", "lastName", "email",
                "phonenum", "address", "city", "state", "postalCode",
                "country", "userid"};
            String[] labels = {"Customer ID", "First Name", "Last Name", "Email",
                "Phone", "Address", "City", "State/Province", "Postal Code",
                "Country", "User ID"};
            out.println("<table border='1' cellpadding='6'>");
            for (int i = 0; i < columns.length; i++)
            {
                out.println("<tr><th>" + labels[i] + "</th><td>"
                    + escapeHtml(rs.getString(columns[i])) + "</td></tr>");
            }
            out.println("</table>");


            // Display customer orders - lab 9 ai
            out.println("<h2>Your Orders</h2>");
            String orderSql = "SELECT orderId, orderDate, totalAmount "
                            + "FROM ordersummary WHERE customerId = ?";

            try (PreparedStatement orderPs = con.prepareStatement(orderSql))
            {
                orderPs.setInt(1, customerId);

                try (ResultSet orderRs = orderPs.executeQuery())
                {
                    out.println("<table border='1' cellpadding='6'>");
                    out.println("<tr><th>Order ID</th><th>Date</th>"
                              + "<th>Total</th><th>Action</th></tr>");

                    while (orderRs.next())
                    {
                        int orderId = orderRs.getInt("orderId");

                        out.println("<tr>");
                        out.println("<td>" + orderId + "</td>");
                        out.println("<td>" + escapeHtml(orderRs.getString("orderDate")) + "</td>");
                        out.println("<td>" + orderRs.getDouble("totalAmount") + "</td>");
                        out.println("<td>");
                        
                        //spent an hour trying to make this smaller, kept runnning into stupid error
                        // when i did leave as is
                        out.println("<form method='post'>");
                        out.println("<input type='hidden' name='orderId' value='"
                                  + orderId + "'>");
                        out.println("<button type='submit' name='cancelOrder' value='true'");
                        out.println("onclick=\"return confirm('Are you sure you want to cancel this order?')\">");
                        out.println("Cancel Order");
                        out.println("</button>");
                        out.println("</form>");

                        out.println("</td>");
                        out.println("</tr>");
                    }

                    out.println("</table>");
                }
            }
        }
        else
        {
            out.println("<p>No customer record found for this login.</p>");
        }
    }
}
catch (SQLException ex)
{
    log("Unable to load customer information", ex);
    out.println("<p>Unable to load customer information. Check the Tomcat logs.</p>");
}
%>
<p><a href="index.jsp">Main Page</a></p>
</body>
</html>
