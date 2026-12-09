<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="escape.jspf" %>
<!DOCTYPE html>
<html>
<head>
<title>Register</title>
<body>

<h1>Register</h1>
<p>Please fill in this form to create an account.</p>

<form method="post" action="createAccount.jsp">
    <div>
    <!-- Personal Information -->
        <div> 
            <!-- Name -->
            <label for="firstName">First Name:</label>
            <input type="text" id="firstName" name="firstName" required>

            <label for="lastName">Last Name:</label>
            <input type="text" id="lastName" name="lastName" required>
        </div>

        <!-- Contact Information -->
        <div>
            <label for="email">Email:</label>
            <input type="email" id="email" name="email" required>

            <label for="phone">Phone Number:</label>
            <input type="tel" id="phone" name="phone" required>
        </div>

        <!-- Address Information -->
        <div>
            <label for="address">Address:</label>
            <input type="text" id="address" name="address" required>

            <label for="city">City:</label>
            <input type="text" id="city" name="city" required>

            <label for="state">State:</label>
            <input type="text" id="state" name="state" required>

            <label for="postalCode">Postal Code:</label>
            <input type="text" id="postalCode" name="postalCode" required>

            <label for="country">Country:</label>
            <select id="country" name="country" required>
                <option value="">Select a country</option>
                <option value="United States">United States</option>
                <option value="Canada">Canada</option>
                <!-- Add more countries as needed -->
            </select>
        </div>
    </div>
    
    <!-- Account Information -->

    <div>
        <label for="username">Username:</label>
        <input type="text" id="username" name="username" required>

        <label for="password">Password:</label>
        <input type="password" id="password" name="password" required>

        <label for="confirmPassword">Confirm Password:</label>
        <input type="password" id="confirmPassword" name="confirmPassword" required>
    </div>

    <input type="submit" value="Create Account">
</form>

<%
String accountCreationMessage = (String) session.getAttribute("accountCreationMessage");
session.removeAttribute("accountCreationMessage");
if (accountCreationMessage != null) {
    out.println("<p>" + escapeHtml(accountCreationMessage) + "</p>");
}
%>

<p>Already have an account? <a href="login.jsp">Login here</a>.</p>

</body>
</html>
