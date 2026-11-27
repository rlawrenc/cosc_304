<%@ page import="java.sql.*,java.math.BigDecimal,java.text.NumberFormat,java.util.Locale" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="auth.jsp" %>
<%@ include file="jdbc.jsp" %>
<%@ include file="escape.jspf" %>
<!DOCTYPE html>
<html lang="en">
<head><meta charset="UTF-8"><title>Administrator Sales Report</title></head>
<body>
<h1>Administrator Sales Report by Day</h1>
<p>Signed in as <strong><%= escapeHtml(session.getAttribute("authenticatedUser")) %></strong></p>
<%
String sql = "SELECT CAST(orderDate AS date) AS salesDate, "
           + "SUM(totalAmount) AS dailyTotal "
           + "FROM ordersummary "
           + "GROUP BY CAST(orderDate AS date) "
           + "ORDER BY salesDate";
NumberFormat money = NumberFormat.getCurrencyInstance(Locale.CANADA);
try (Connection con = getConnection();
     PreparedStatement ps = con.prepareStatement(sql);
     ResultSet rs = ps.executeQuery())
{
    out.println("<table border='1' cellpadding='6'>");
    out.println("<tr><th>Order Date</th><th>Total Sales</th></tr>");
    while (rs.next())
    {
        java.sql.Date date = rs.getDate("salesDate");
        BigDecimal total = rs.getBigDecimal("dailyTotal");
        out.println("<tr><td>" + date + "</td><td>" + money.format(total) + "</td></tr>");
    }
    out.println("</table>");
}
catch (SQLException ex)
{
    log("Unable to load administrator sales report", ex);
    out.println("<p>Unable to load the sales report. Check the Tomcat logs.</p>");
}
%>
<p><a href="index.jsp">Main Page</a></p>
</body>
</html>
