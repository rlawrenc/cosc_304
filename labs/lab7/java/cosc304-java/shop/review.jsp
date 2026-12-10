<%@ include file="auth.jsp" %>
<%@ include file="jdbc.jsp" %>
<%@ include file="escape.jspf" %>
<!DOCTYPE html>
<html>
<head>
    <title>Write a Review</title>
</head>
<body>
<h1>Write a Review</h1>

<%
String productId = request.getParameter("productId");
if (productId == null || productId.isEmpty())
{ %>
    <p>You have not selected a product to review. <a href="listprod.jsp">Click here to select a product</a>.</p>
<% } 

String reviewCreationMessage = (String) session.getAttribute("reviewCreationMessage");
session.removeAttribute("reviewCreationMessage");
if (reviewCreationMessage != null) { %>
    <p><%= escapeHtml(reviewCreationMessage) %></p>
<% } 

String productName = null;
try (Connection con = getConnection()) {
    String getProductNameSQL = "SELECT productName FROM product WHERE productId = ?";
    try (PreparedStatement pstmt = con.prepareStatement(getProductNameSQL)) {
        pstmt.setInt(1, Integer.parseInt(productId));
        try (ResultSet rs = pstmt.executeQuery()) {
            if (rs.next()) {
                productName = rs.getString("name");
            } 
        }
    }
} catch (SQLException e) {
    log("Error fetching product name: " + e.getMessage());
}

if (productName != null) { %>
    <h2>Writing a review for <%= escapeHtml(productName) %></h2>
<% } else { %>
    <p>Product not found. <a href="listprod.jsp">Click here to select a product</a>.</p>
<% } %>
<div>
<h2>Writing a review for <%= escapeHtml(productId) %></h2>
<form method="post" action="createReview.jsp">
    <input type="hidden" name="productId" value="<%= escapeHtml(productId) %>">
    <label for="reviewText">Review:</label><br>
    <textarea id="reviewText" name="reviewText" rows="4" cols="50" required></textarea><br><br>

    <label for="rating">Rating (1-5):</label>
    <input type="number" id="rating" name="rating" min="1" max="5" required><br><br>

    <input type="submit" value="Submit Review">
</form>

</div>
</body>
</html>