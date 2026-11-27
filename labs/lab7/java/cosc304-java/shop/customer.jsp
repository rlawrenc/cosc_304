<%@ page import="java.sql.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="auth.jsp" %>
<%@ include file="jdbc.jsp" %>
<%@ include file="escape.jspf" %>
<!DOCTYPE html>
<html lang="en">
<head><meta charset="UTF-8"><title>Customer Information</title></head>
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
