<%@ page import="java.sql.*,java.math.BigDecimal,java.text.DateFormat,java.text.NumberFormat,java.util.*" %>
<%@ page import="java.net.URLEncoder,java.nio.charset.StandardCharsets" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="jdbc.jsp" %>
<%@ include file="escape.jspf" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Product Details</title>
    <link rel="stylesheet" href="css/product-list.css">
    <link rel="stylesheet" href="css/product-details.css">
    <link rel="stylesheet" href="css/review.css">
</head>
<body>
<%@ include file="header.jsp" %>
<main class="page-shell product-page">
<h1>Product Details</h1>
<%
String productIdText = request.getParameter("id");
int productId = -1;
boolean productFound = false;
String productPageMessage = null;
String reviewCreationMessage = (String) session.getAttribute("reviewCreationMessage");
session.removeAttribute("reviewCreationMessage");
String productName = null;
BigDecimal price = null;
String description = null;
String imageURL = null;
boolean hasDatabaseImage = false;
try
{
    productId = Integer.parseInt(productIdText == null ? "" : productIdText.trim());
    if (productId <= 0) throw new NumberFormatException();
}
catch (NumberFormatException ex)
{
    productPageMessage = "Invalid product ID.";
}

if (productId > 0)
{
    String sql = "SELECT productId, productName, productPrice, productDesc, "
               + "productImageURL, productImage FROM product WHERE productId = ?";
    NumberFormat money = NumberFormat.getCurrencyInstance(Locale.CANADA);
    try (Connection con = getConnection();
         PreparedStatement ps = con.prepareStatement(sql))
    {
        ps.setInt(1, productId);
        try (ResultSet rs = ps.executeQuery())
        {
            if (!rs.next())
            {
                productPageMessage = "Product not found.";
            }
            else
            {
                productFound = true;
                productName = rs.getString("productName");
                price = rs.getBigDecimal("productPrice");
                description = rs.getString("productDesc");
                imageURL = rs.getString("productImageURL");
                hasDatabaseImage = rs.getBytes("productImage") != null;
            }
        }
    }
    catch (SQLException ex)
    {
        log("Unable to load product information", ex);
        productPageMessage = "Unable to load product information. Please try again later.";
    }
}
%>
<% if (productPageMessage != null) { %>
    <p class="product-page-notice product-page-error" role="alert"><%= escapeHtml(productPageMessage) %></p>
<% } %>
<% if (reviewCreationMessage != null) { %>
    <p class="product-page-notice" role="status"><%= escapeHtml(reviewCreationMessage) %></p>
<% } %>
<% if (productFound) {
    NumberFormat money = NumberFormat.getCurrencyInstance(Locale.CANADA);
    String addLink = "addcart.jsp?id=" + productId
        + "&name=" + URLEncoder.encode(productName, StandardCharsets.UTF_8)
        + "&price=" + price.toPlainString();
    boolean hasImageURL = imageURL != null && !imageURL.isBlank();
%>
    <section class="product-detail-card" aria-labelledby="product-name">
        <div class="product-overview">
            <h2 id="product-name"><%= escapeHtml(productName) %></h2>
            <dl class="product-attributes">
                <div>
                    <dt>Product ID</dt>
                    <dd><%= productId %></dd>
                </div>
                <div>
                    <dt>Price</dt>
                    <dd class="product-price"><%= money.format(price) %></dd>
                </div>
            </dl>
            <% if (description != null && !description.isEmpty()) { %>
                <p class="product-description"><%= escapeHtml(description) %></p>
            <% } %>
            <a class="add-to-cart" href="<%= escapeHtml(addLink) %>">Add to Cart</a>
        </div>
        <div class="product-images">
            <% if (hasImageURL) { %>
                <figure class="product-image">
                    <img src="<%= escapeHtml(imageURL) %>" alt="<%= escapeHtml(productName) %>" width="220">
                    <figcaption>Image from URL</figcaption>
                </figure>
            <% } %>
            <% if (hasDatabaseImage) { %>
                <figure class="product-image">
                    <img src="displayImage.jsp?id=<%= productId %>"
                        alt="Database image of <%= escapeHtml(productName) %>" width="220">
                    <figcaption>Image from database</figcaption>
                </figure>
            <% } %>
            <% if (!hasImageURL && !hasDatabaseImage) { %>
                <p class="product-image-placeholder">No product image available.</p>
            <% } %>
        </div>
    </section>
<%@ include file="productReviews.jspf" %>
<%@ include file="reviewForm.jspf" %>
<% } %>
<nav class="product-page-footer" aria-label="Product navigation">
    <a href="listprod.jsp">Continue Shopping</a>
    <a href="index.jsp">Main Page</a>
</nav>
</main>
</body>
</html>
