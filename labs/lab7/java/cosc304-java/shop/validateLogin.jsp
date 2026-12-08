<%@ page import="java.sql.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" trimDirectiveWhitespaces="true" %>
<%@ include file="jdbc.jsp" %>
<%
request.setCharacterEncoding("UTF-8");
String username = request.getParameter("username");
String password = request.getParameter("password");
boolean validLogin = false;

if (username != null && !username.trim().isEmpty() &&
    password != null && !password.isEmpty())
{
    username = username.trim();
    String sql = "SELECT customerId FROM customer WHERE userid = ? AND password = ?";
    try (Connection con = getConnection();
         PreparedStatement ps = con.prepareStatement(sql))
    {
        ps.setString(1, username);
        ps.setString(2, password);
        try (ResultSet rs = ps.executeQuery())
        {
            if (rs.next())
            {
                validLogin = true;
                session.setAttribute("customerId", rs.getInt("customerId"));
            }
        }
    }
    catch (SQLException ex)
    {
        log("Unable to validate login", ex);
    }
}

// The demonstration dataset stores plaintext passwords. Real applications
// should verify securely hashed passwords instead.
if (validLogin)
{
    session.setAttribute("authenticatedUser", username);
    session.removeAttribute("loginMessage");
    response.sendRedirect("index.jsp");
}
else
{
    session.removeAttribute("authenticatedUser");
    session.setAttribute("loginMessage", "Invalid user ID or password.");
    response.sendRedirect("login.jsp");
}
return;
%>
