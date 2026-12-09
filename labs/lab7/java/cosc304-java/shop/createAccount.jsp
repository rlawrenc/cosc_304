<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="jdbc.jsp" %>
<%
request.setCharacterEncoding("UTF-8");

Set<String> requiredFields = Set.of("firstName", "lastName", "email", "phone", "address", "city", "state", "postalCode", "country", "username", "password", "confirmPassword");
HashMap<String, String> formData = new HashMap<>();

for (String field : requiredFields) {
    String value = request.getParameter(field);
    if (value == null || value.trim().isEmpty()) {
        session.setAttribute("accountCreationMessage", "All fields are required.");
        response.sendRedirect("register.jsp");
        return;
    }
    formData.put(field, value.trim());
}

boolean accountCreated = false;

if (!formData.get("password").equals(formData.get("confirmPassword"))) {
    session.setAttribute("accountCreationMessage", "Passwords do not match.");
    response.sendRedirect("register.jsp");
    return;
}

try(Connection con = getConnection()) {
    String checkUserSQL = "SELECT COUNT(*) FROM customer WHERE userid = ?";
    try (PreparedStatement checkStmt = con.prepareStatement(checkUserSQL)) {
        checkStmt.setString(1, formData.get("username"));
        try (ResultSet rs = checkStmt.executeQuery()) {
            if (rs.next() && rs.getInt(1) > 0) {
                session.setAttribute("accountCreationMessage", "User with this username already exists. Please choose a different username.");
                response.sendRedirect("register.jsp");
                return;
            }
        }
    }

    String insertSQL = """
        INSERT INTO customer (firstName, lastName, email, phonenum, address, city, state, postalCode, country, userid, password)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    """;
    try (PreparedStatement pstmt = con.prepareStatement(insertSQL)) {
        pstmt.setString(1, formData.get("firstName"));
        pstmt.setString(2, formData.get("lastName"));
        pstmt.setString(3, formData.get("email"));
        pstmt.setString(4, formData.get("phone"));
        pstmt.setString(5, formData.get("address"));
        pstmt.setString(6, formData.get("city"));
        pstmt.setString(7, formData.get("state"));
        pstmt.setString(8, formData.get("postalCode"));
        pstmt.setString(9, formData.get("country"));
        pstmt.setString(10, formData.get("username"));
        pstmt.setString(11, formData.get("password")); // In a real application, hash the password before storing
        int rowsAffected = pstmt.executeUpdate();
        accountCreated = rowsAffected > 0;
    }
} catch (SQLException e) {
    log("Error creating account", e);
}
if (accountCreated) {
    session.setAttribute("authenticatedUser", formData.get("username"));
    session.removeAttribute("accountCreationMessage");
    response.sendRedirect("index.jsp");
}
else {
    session.removeAttribute("authenticatedUser");
    session.setAttribute("accountCreationMessage", "Account creation failed. Please try again.");
    response.sendRedirect("register.jsp");
}
return;
%>