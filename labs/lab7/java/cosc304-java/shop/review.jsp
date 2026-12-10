<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="auth.jsp" %>
<%@ include file="jdbc.jsp" %>
<%@ include file="escape.jspf" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Write a Review</title>
    <link rel="stylesheet" href="css/account-orders.css">
    <link rel="stylesheet" href="css/review.css">
</head>
<body>
<main class="page-shell review-page">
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
    <p class="status-message" role="status"><%= escapeHtml(reviewCreationMessage) %></p>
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
    <p class="empty-state">You have not selected a valid product to review. <a href="listprod.jsp">Select a product</a>.</p>
<% } else if (productLookupFailed) { %>
    <p class="status-message review-error" role="alert">Unable to load product information. Please try again later.</p>
<% } else if (productName == null) { %>
    <p class="empty-state">Product not found. <a href="listprod.jsp">Select a product</a>.</p>
<% } else { %>
    <h2 class="review-product-title">Reviewing <%= escapeHtml(productName) %></h2>
    <form method="post" action="createReview.jsp" class="account-form review-form">
        <input type="hidden" name="productId" value="<%= validProductId %>">
        <div class="account-field review-text-field">
            <label for="reviewText">Your review</label>
            <div class="review-input">
                <textarea id="reviewText" name="reviewText" maxlength="1000"
                    aria-describedby="review-character-count" required></textarea>
                <p class="character-count" id="review-character-count" aria-live="polite" aria-atomic="true">
                    0 / 1000 characters
                </p>
            </div>
        </div>
        <fieldset class="account-field rating-field">
            <legend>Rating</legend>
            <div class="rating-control">
                <div class="star-rating">
                    <input type="radio" id="rating5" name="rating" value="5" required>
                    <label for="rating5"><span class="visually-hidden">5 stars</span><span aria-hidden="true">&#9733;</span></label>
                    <input type="radio" id="rating4" name="rating" value="4" required>
                    <label for="rating4"><span class="visually-hidden">4 stars</span><span aria-hidden="true">&#9733;</span></label>
                    <input type="radio" id="rating3" name="rating" value="3" required>
                    <label for="rating3"><span class="visually-hidden">3 stars</span><span aria-hidden="true">&#9733;</span></label>
                    <input type="radio" id="rating2" name="rating" value="2" required>
                    <label for="rating2"><span class="visually-hidden">2 stars</span><span aria-hidden="true">&#9733;</span></label>
                    <input type="radio" id="rating1" name="rating" value="1" required>
                    <label for="rating1"><span class="visually-hidden">1 star</span><span aria-hidden="true">&#9733;</span></label>
                </div>
                <p class="field-hint">Choose 1 to 5 stars.</p>
            </div>
        </fieldset>
        <button type="submit">Submit Review</button>
    </form>
    <script>
        const reviewText = document.getElementById("reviewText");
        const reviewCharacterCount = document.getElementById("review-character-count");
        const updateReviewCharacterCount = function () {
            reviewCharacterCount.textContent = reviewText.value.length + " / "
                + reviewText.maxLength + " characters";
        };
        reviewText.addEventListener("input", updateReviewCharacterCount);
        updateReviewCharacterCount();
    </script>
<% } %>
</main>
</body>
</html>