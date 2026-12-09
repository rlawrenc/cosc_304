<%@ page import="java.sql.*" %>
<%@ page import="java.util.HashMap" %>
<%@ page import="java.util.Map" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="escape.jspf" %>
<%@ include file="jdbc.jsp" %>

<%!
private Map<String, String> getAccountInfo(String username) {
    Map<String, String> accountInfo = new HashMap<>();

    try(Connection con = getConnection()){
        String sql = "SELECT * FROM customer WHERE userid = ?";
        try(PreparedStatement pstmt = con.prepareStatement(sql)) {
            pstmt.setString(1, username);
            try(ResultSet rs = pstmt.executeQuery()) {
                if(rs.next()) {
                    accountInfo.put("firstName", rs.getString("firstName"));
                    accountInfo.put("lastName", rs.getString("lastName"));
                    accountInfo.put("address", rs.getString("address"));
                    accountInfo.put("city", rs.getString("city"));
                    accountInfo.put("state", rs.getString("state"));
                    accountInfo.put("postalCode", rs.getString("postalCode"));
                    accountInfo.put("country", rs.getString("country"));
                    accountInfo.put("phonenum", rs.getString("phonenum"));
                    accountInfo.put("email", rs.getString("email"));
                    accountInfo.put("username", rs.getString("userid"));
                    return accountInfo;
                }
            }
        }
    }
    catch(SQLException e) {
        log("Error retrieving account information", e);
    }
    return null;
}
%>
<%!
private boolean updateAccountInfo(String username, Map<String, String> accountInfo) {
    try(Connection con = getConnection()){
        String sql = "UPDATE customer SET firstName = ?, lastName = ?, address = ?, city = ?, state = ?, postalCode = ?, country = ?, phonenum = ?, email = ? WHERE userid = ?";
        try(PreparedStatement pstmt = con.prepareStatement(sql)) {
            pstmt.setString(1, accountInfo.get("firstName"));
            pstmt.setString(2, accountInfo.get("lastName"));
            pstmt.setString(3, accountInfo.get("address"));
            pstmt.setString(4, accountInfo.get("city"));
            pstmt.setString(5, accountInfo.get("state"));
            pstmt.setString(6, accountInfo.get("postalCode"));
            pstmt.setString(7, accountInfo.get("country"));
            pstmt.setString(8, accountInfo.get("phonenum"));
            pstmt.setString(9, accountInfo.get("email"));
            pstmt.setString(10, username);
            int rowsAffected = pstmt.executeUpdate();
            return rowsAffected > 0;
        }
    }
    catch(SQLException e) {
        log("Error updating account information", e);
    }
    return false;
}
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Account Information</title>
    <link rel="stylesheet" href="css/account-orders.css">
</head>
<body>
<main class="page-shell account-page">
<h1>Account Information</h1>
<%
request.setCharacterEncoding("UTF-8");
String username = (String) session.getAttribute("authenticatedUser");
if(username == null) {
    response.sendRedirect("login.jsp");
    return;
}

String message = (String) session.getAttribute("accountMessage");
session.removeAttribute("accountMessage");
boolean editMode = false;
Map<String, String> accountInfo = getAccountInfo(username);

if (accountInfo == null) {
    message = "Unable to load your account information.";
}
else if ("POST".equalsIgnoreCase(request.getMethod())) {
    String[] fields = {"firstName", "lastName", "address", "city", "state",
        "postalCode", "country", "phonenum", "email"};
    Map<String, String> submittedInfo = new HashMap<>();
    boolean valid = true;

    for (String field : fields) {
        String value = request.getParameter(field);
        value = value == null ? "" : value.trim();
        submittedInfo.put(field, value);
        if (value.isEmpty() || ("country".equals(field)
                && !"Canada".equals(value) && !"United States".equals(value))) {
            valid = false;
        }
    }

    submittedInfo.put("username", username);
    if (!valid) {
        message = "Complete all account fields and select Canada or United States.";
        accountInfo = submittedInfo;
        editMode = true;
    }
    else if (updateAccountInfo(username, submittedInfo)) {
        session.setAttribute("accountMessage", "Account information updated.");
        response.sendRedirect("account.jsp");
        return;
    }
    else {
        message = "Unable to update your account information. Please try again.";
        accountInfo = submittedInfo;
        editMode = true;
    }
}
%>
<% if (message != null) { %>
    <p class="status-message" role="status"><%= escapeHtml(message) %></p>
<% } %>

<% if (accountInfo != null) { %>
<form method="post" action="account.jsp" id="account-form" class="account-form" data-editing="<%= editMode %>">
    <div class="account-identity">
        <strong>Username:</strong>
        <span><%= escapeHtml(accountInfo.get("username")) %></span>
    </div>
    <%
    String[][] fields = {
        {"firstName", "First name"},
        {"lastName", "Last name"},
        {"email", "Email"},
        {"phonenum", "Phone number"},
        {"address", "Address"},
        {"city", "City"},
        {"state", "State"},
        {"postalCode", "Postal code"},
        {"country", "Country"}
    };
    for (String[] field : fields) {
        String fieldId = field[0];
        String inputType = "email".equals(fieldId) ? "email"
            : "phonenum".equals(fieldId) ? "tel" : "text";
    %>
    <div class="account-field">
        <label for="<%= fieldId %>"><%= field[1] %>:</label>
        <span class="account-value" id="<%= fieldId %>-display"><%= escapeHtml(accountInfo.get(fieldId)) %></span>
        <% if ("country".equals(fieldId)) { %>
        <select class="account-input" id="country" name="country" disabled hidden required>
            <option value="Canada" <%= "Canada".equals(accountInfo.get("country")) ? "selected" : "" %>>Canada</option>
            <option value="United States" <%= "United States".equals(accountInfo.get("country")) ? "selected" : "" %>>United States</option>
        </select>
        <% } else { %>
        <input class="account-input" type="<%= inputType %>" id="<%= fieldId %>" name="<%= fieldId %>"
               value="<%= escapeHtml(accountInfo.get(fieldId)) %>" disabled hidden required>
        <% } %>
    </div>
    <% } %>
    <button type="button" id="edit-button">Edit</button>
    <div id="save-controls" hidden>
        <button type="submit">Save</button>
        <button type="button" id="cancel-button">Cancel</button>
    </div>
</form>
<% } %>
<p class="page-footer"><a href="index.jsp">Main Page</a></p>
</main>

<script>
(() => {
    const form = document.getElementById("account-form");
    if (!form) return;

    const editButton = document.getElementById("edit-button");
    const saveControls = document.getElementById("save-controls");
    const inputs = form.querySelectorAll(".account-input");

    function setEditing(editing) {
        form.querySelectorAll(".account-value").forEach((value) => {
            value.hidden = editing;
        });
        inputs.forEach((input) => {
            input.hidden = !editing;
            input.disabled = !editing;
        });
        editButton.hidden = editing;
        saveControls.hidden = !editing;
    }

    editButton.addEventListener("click", () => setEditing(true));
    document.getElementById("cancel-button").addEventListener("click", () => {
        form.reset();
        setEditing(false);
    });
    if (form.dataset.editing === "true") setEditing(true);
})();
</script>
</body>
</html>