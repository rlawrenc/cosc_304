
<%@ page import="java.sql.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="auth.jsp" %>
<%@ include file="jdbc.jsp" %>
<%@ include file="escape.jspf" %>
<!DOCTYPE html>
<html>
<head>
<title>Checkout</title>
</head>
<body>

<h1>Checkout</h1>

<%
String sql = "SELECT firstName, lastName, address, city, state, postalCode, country "
           + "FROM customer WHERE userid = ?";

try (Connection con = getConnection();
     PreparedStatement ps = con.prepareStatement(sql))
{
    ps.setString(1, (String) session.getAttribute("authenticatedUser"));

    try (ResultSet rs = ps.executeQuery())
    {
        if (rs.next())
        {
%>

<h2>Shipping Address</h2>
<p>
    <%= escapeHtml(rs.getString("firstName")) %>
    <%= escapeHtml(rs.getString("lastName")) %><br>
    <%= escapeHtml(rs.getString("address")) %><br>
    <%= escapeHtml(rs.getString("city")) %>,
    <%= escapeHtml(rs.getString("state")) %>
    <%= escapeHtml(rs.getString("postalCode")) %><br>
    <%= escapeHtml(rs.getString("country")) %>
</p>

<h2>Credit Card Information</h2>
<form method="post" action="order.jsp">
    <label>Cardholder Name:</label>
    <input type="text" name="cardName" required><br><br>

    <label>Card Number:</label>
    <input type="text" name="cardNumber" maxlength="19" required><br><br>

    <label>Expiry Date:</label>
    <input type="month" name="expiry" required><br><br>

    <label>CVV:</label>
    <input type="password" name="cvv" maxlength="4" required><br><br>

    <input type="submit" value="Place Order">
</form>

<%
        }
        else
        {
            out.println("<p>Customer information could not be found.</p>");
        }
    }
}
catch (SQLException ex)
{
    out.println("<p>Unable to retrieve customer information.</p>");
}
%>

<p><a href="showcart.jsp">Return to Shopping Cart</a></p>
<p><a href="index.jsp">Main Page</a></p>

</body>
</html>
