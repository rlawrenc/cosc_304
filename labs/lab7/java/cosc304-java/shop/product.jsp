<%@ page import="java.sql.*,java.math.BigDecimal,java.text.NumberFormat,java.util.Locale" %>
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
    <link rel="stylesheet" href="css/review.css">
</head>
<body>
<%@ include file="header.jsp" %>
<main>
<h2>Product Details</h2>
<%
String productIdText = request.getParameter("id");
int productId = -1;
boolean productFound = false;
String reviewCreationMessage = (String) session.getAttribute("reviewCreationMessage");
session.removeAttribute("reviewCreationMessage");
try
{
    productId = Integer.parseInt(productIdText == null ? "" : productIdText.trim());
    if (productId <= 0) throw new NumberFormatException();
}
catch (NumberFormatException ex)
{
    out.println("<p>Invalid product ID.</p>");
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
                out.println("<p>Product not found.</p>");
            }
            else
            {
                productFound = true;
                String productName = rs.getString("productName");
                BigDecimal price = rs.getBigDecimal("productPrice");
                String description = rs.getString("productDesc");
                String imageURL = rs.getString("productImageURL");
                boolean hasDatabaseImage = rs.getBytes("productImage") != null;

                out.println("<h3>" + escapeHtml(productName) + "</h3>");
                out.println("<p><strong>Product ID:</strong> " + productId + "</p>");
                out.println("<p><strong>Price:</strong> " + money.format(price) + "</p>");
                if (description != null && !description.isEmpty())
                    out.println("<p><strong>Description:</strong> " + escapeHtml(description) + "</p>");

                if (imageURL != null && !imageURL.isBlank())
                    out.println("<p>Image from URL:<br><img src=\"" + escapeHtml(imageURL)
                        + "\" alt=\"" + escapeHtml(productName) + "\" width=\"220\"></p>");
                if (hasDatabaseImage)
                    out.println("<p>Image from database:<br><img src=\"displayImage.jsp?id="
                        + productId + "\" alt=\"Database image of " + escapeHtml(productName)
                        + "\" width=\"220\"></p>");

                String addLink = "addcart.jsp?id=" + productId
                    + "&amp;name=" + URLEncoder.encode(productName, StandardCharsets.UTF_8)
                    + "&amp;price=" + price.toPlainString();
                out.println("<p><a href=\"" + addLink + "\">Add to Cart</a></p>");
            }
        }
    }
    catch (SQLException ex)
    {
        log("Unable to load product information", ex);
        out.println("<p>Unable to load product information. Check the Tomcat logs.</p>");
    }
}
%>
<% if (reviewCreationMessage != null) { %>
    <p class="review-message" role="status"><%= escapeHtml(reviewCreationMessage) %></p>
<% } %>
<%@ include file="reviewForm.jspf" %>
</main>
<p><a href="listprod.jsp">Continue Shopping</a> |
   <a href="index.jsp">Main Page</a></p>
</body>
</html>
