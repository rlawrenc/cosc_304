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
Integer validProductId = null;
String productName = null;
boolean productLookupFailed = false;
if (productId != null) {
    try {
        int parsedProductId = Integer.parseInt(productId.trim());
        if (parsedProductId > 0) {
            validProductId = parsedProductId;
        }
    } catch (NumberFormatException ignored) { }
}

String reviewCreationMessage = (String) session.getAttribute("reviewCreationMessage");
session.removeAttribute("reviewCreationMessage");
if (reviewCreationMessage != null) { %>
    <p><%= escapeHtml(reviewCreationMessage) %></p>
<% } 

if (validProductId != null) {
    try (Connection con = getConnection()) {
        String getProductNameSQL = "SELECT productName FROM product WHERE productId = ?";
        try (PreparedStatement pstmt = con.prepareStatement(getProductNameSQL)) {
            pstmt.setInt(1, validProductId);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    productName = rs.getString("productName");
                }
            }
        }
    } catch (SQLException e) {
        log("Error fetching product name: " + e.getMessage());
        productLookupFailed = true;
    }
}

if (validProductId == null) { %>
    <p>You have not selected a valid product to review. <a href="listprod.jsp">Click here to select a product</a>.</p>
<% } else if (productLookupFailed) { %>
    <p>Unable to load product information. Please try again later.</p>
<% } else if (productName == null) { %>
    <p>Product not found. <a href="listprod.jsp">Click here to select a product</a>.</p>
<% } else { %>
    <h2>Writing a review for <%= escapeHtml(productName) %></h2>
    <form method="post" action="createReview.jsp">
        <input type="hidden" name="productId" value="<%= validProductId %>">
        <label for="reviewText">Review:</label><br>
        <textarea id="reviewText" name="reviewText" rows="4" cols="50" required></textarea><br><br>

        <label for="rating">Rating (1-5):</label>
        <input type="number" id="rating" name="rating" min="1" max="5" required><br><br>

        <input type="submit" value="Submit Review">
    </form>
<% } %>
</body>
</html>