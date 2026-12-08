<%@ page import="java.sql.*" %>
<%@ page import="java.text.NumberFormat" %>
<%@ include file="jdbc.jsp" %>
<%!
private String escapeHtml(Object value)
{
    if (value == null)
        return "";

    return value.toString()
        .replace("&", "&amp;")
        .replace("<", "&lt;")
        .replace(">", "&gt;")
        .replace("\"", "&quot;")
        .replace("'", "&#39;");
}
%>
<!DOCTYPE html>
<html>
<head>
<title>Your Shopping Cart</title>
</head>
<body>

<%
Integer customerId = (Integer) session.getAttribute("customerId");

if (customerId == null)
{
    response.sendRedirect("login.jsp");
    return;
}

NumberFormat currFormat = NumberFormat.getCurrencyInstance();

double total = 0;
boolean hasProducts = false;

try (Connection con = getConnection())
{
    PreparedStatement ps = con.prepareStatement(
        "SELECT i.productId, p.productName, i.price, i.quantity " +
        "FROM ordersummary o " +
        "JOIN incart i ON o.orderId = i.orderId " +
        "JOIN product p ON i.productId = p.productId " +
        "WHERE o.customerId = ? AND o.totalAmount IS NULL"
    );

    ps.setInt(1, customerId);

    try (ResultSet rs = ps.executeQuery())
    {
        if (!rs.isBeforeFirst())
        {
            out.println("<h1>Your shopping cart is empty!</h1>");
        }
        else
        {
            hasProducts = true;

            out.println("<h1>Your Shopping Cart</h1>");
            out.print("<form method='post' action='updateshoppingcart.jsp'>");
            out.print("<table><tr><th>Product Id</th><th>Product Name</th><th>Quantity</th>");
            out.println("<th>Price</th><th>Subtotal</th><th>Update Quantity</th><th>Update</th></tr>");

            while (rs.next())
            {
                int id = rs.getInt("productId");
                String name = rs.getString("productName");
                double price = rs.getDouble("price");
                int quantity = rs.getInt("quantity");

                out.print("<tr><td>" + id + "</td>");
                out.print("<td>" + escapeHtml(name) + "</td>");
                out.print("<td align=\"center\">" + quantity + "</td>");
                out.print("<td align=\"right\">" + currFormat.format(price) + "</td>");
                out.print("<td align=\"right\">" + currFormat.format(price * quantity) + "</td>");
                out.print("<td><input type='number' name='quantity_" + id + "' value='" + quantity + "' min='0'></td>");
                out.print("<td><input type='submit' value='Update'></td></tr>");

                total += price * quantity;
            }

            out.println("<tr><td colspan=\"4\" align=\"right\"><b>Order Total</b></td>"
                + "<td align=\"right\">" + currFormat.format(total) + "</td></tr>");

            out.println("</table>");
            out.println("</form>");
        }
    }
}

if (hasProducts)
{
    out.println("<h2><a href=\"checkout.jsp\">Check Out</a></h2>");
}
%>

<h2><a href="listprod.jsp">Continue Shopping</a></h2>
</body>
</html>
