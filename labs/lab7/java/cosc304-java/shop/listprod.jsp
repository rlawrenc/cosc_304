<%@ page import="java.sql.*,java.math.BigDecimal,java.net.URLEncoder,java.nio.charset.StandardCharsets" %>
<%@ page import="java.text.NumberFormat,java.util.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="jdbc.jsp" %>
<%@ include file="escape.jspf" %>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>BCML - Product Search</title>
<link rel="stylesheet" href="css/product-list.css">
</head>
<body>
<div class="page-shell product-page">
<h1>Search Products</h1>
<p class="page-intro">Search names and descriptions, then combine category, price, and availability filters.</p>
<form method="get" action="listprod.jsp">
<%
String name = request.getParameter("productName");
if (name == null) name = "";
String minPriceText = request.getParameter("minPrice");
String maxPriceText = request.getParameter("maxPrice");
if (minPriceText == null) minPriceText = "";
if (maxPriceText == null) maxPriceText = "";
String[] selectedCategoryParams = request.getParameterValues("category");
Set<Integer> selectedCategories = new LinkedHashSet<>();
String filterError = null;
BigDecimal minPrice = null;
BigDecimal maxPrice = null;

try
{
    if (!minPriceText.trim().isEmpty())
    {
        minPrice = new BigDecimal(minPriceText.trim());
        if (minPrice.signum() < 0) throw new NumberFormatException();
    }
    if (!maxPriceText.trim().isEmpty())
    {
        maxPrice = new BigDecimal(maxPriceText.trim());
        if (maxPrice.signum() < 0) throw new NumberFormatException();
    }
    if (minPrice != null && maxPrice != null && minPrice.compareTo(maxPrice) > 0)
        filterError = "Minimum price cannot be greater than maximum price.";
}
catch (NumberFormatException ex)
{
    filterError = "Enter valid, non-negative amounts for the price range.";
}

if (selectedCategoryParams != null)
{
    for (String categoryParam : selectedCategoryParams)
    {
        try
        {
            int categoryId = Integer.parseInt(categoryParam);
            if (categoryId <= 0) throw new NumberFormatException();
            selectedCategories.add(categoryId);
        }
        catch (NumberFormatException ex)
        {
            filterError = "One or more selected categories are invalid.";
        }
    }
}

String[][] sortableColumns = {
    {"id", "Product ID", "p.productId"},
    {"name", "Product", "p.productName"},
    {"category", "Category", "c.categoryName"},
    {"price", "Price", "p.productPrice"},
    {"unitsSold", "Units Sold", "unitsSold"},
    {"stock", "Stock Quantity", "stockQuantity"}
};
Map<String, String> sortExpressions = new HashMap<>();
for (String[] column : sortableColumns)
    sortExpressions.put(column[0], column[2]);

String requestedSort = request.getParameter("sortBy");
if (requestedSort == null) requestedSort = request.getParameter("sort");
if (requestedSort == null || requestedSort.isEmpty()) requestedSort = "id_asc";
int separator = requestedSort.lastIndexOf('_');
String sortKey = separator > 0 ? requestedSort.substring(0, separator) : "";
String sortDirection = separator > 0 ? requestedSort.substring(separator + 1).toLowerCase(Locale.ROOT) : "";
String sortError = null;
if (!sortExpressions.containsKey(sortKey) ||
    (!"asc".equals(sortDirection) && !"desc".equals(sortDirection)))
{
    sortError = "Unrecognized sort order; showing the default order.";
    sortKey = "id";
    sortDirection = "asc";
}
String sortValue = sortKey + "_" + sortDirection;
String orderBy = sortExpressions.get(sortKey) + " " + sortDirection.toUpperCase(Locale.ROOT);
if (!"id".equals(sortKey))
    orderBy += ", p.productId ASC";

NumberFormat currency = NumberFormat.getCurrencyInstance(Locale.CANADA);
boolean inStockOnly = "on".equals(request.getParameter("inStock"));
%>
<input type="hidden" name="sort" value="<%= escapeHtml(sortValue) %>">
<div class="product-search">
    <aside class="filter-sidebar" aria-label="Product search and filters">
        <h2>Search and filters</h2>
        <div class="filter-group">
            <label for="productName"><strong>Product name or description</strong></label>
            <input id="productName" type="search" name="productName" size="24"
                   value="<%= escapeHtml(name) %>">
        </div>
        <fieldset class="filter-group">
            <legend><strong>Categories</strong></legend>
<%
try (Connection con = getConnection())
{
    Map<Integer, String> categories = new LinkedHashMap<>();
    try (PreparedStatement categoryStatement = con.prepareStatement(
             "SELECT categoryId, categoryName FROM category ORDER BY categoryName");
         ResultSet categoryResults = categoryStatement.executeQuery())
    {
        while (categoryResults.next())
            categories.put(categoryResults.getInt("categoryId"), categoryResults.getString("categoryName"));
    }

    boolean unknownCategory = false;
    for (Integer categoryId : selectedCategories)
        if (!categories.containsKey(categoryId)) unknownCategory = true;
    if (unknownCategory)
    {
        filterError = "One or more selected categories no longer exist.";
        selectedCategories.retainAll(categories.keySet());
    }

    for (Map.Entry<Integer, String> category : categories.entrySet())
    {
%>
            <label>
                <input type="checkbox" name="category" value="<%= category.getKey() %>"
                       <%= selectedCategories.contains(category.getKey()) ? "checked" : "" %>>
                <%= escapeHtml(category.getValue()) %>
            </label>
<%
    }
%>
        </fieldset>
        <fieldset class="filter-group">
            <legend><strong>Price range</strong></legend>
            <label for="minPrice">Minimum</label>
            <input class="price-input" id="minPrice" type="number" name="minPrice"
                   min="0" step="0.01" value="<%= escapeHtml(minPriceText) %>">
            <label for="maxPrice">Maximum</label>
            <input class="price-input" id="maxPrice" type="number" name="maxPrice"
                   min="0" step="0.01" value="<%= escapeHtml(maxPriceText) %>">
        </fieldset>
        <div class="filter-group">
            <label>
                <input type="checkbox" name="inStock" <%= inStockOnly ? "checked" : "" %>>
                In stock only
            </label>
        </div>
        <button type="submit">Apply filters</button>
        <a href="listprod.jsp">Clear all</a>
        <p><a href="showcart.jsp">View Cart</a></p>
    </aside>
    <main class="results">
<%
    if (filterError != null)
        out.println("<p class=\"filter-error\" role=\"alert\">" + escapeHtml(filterError) + "</p>");
    if (sortError != null)
        out.println("<p class=\"filter-error\" role=\"alert\">" + escapeHtml(sortError) + "</p>");

    if (filterError == null)
    {
        StringBuilder sql = new StringBuilder(
            "SELECT p.productId, p.productName, p.productPrice, c.categoryName, " +
            "COALESCE((SELECT SUM(pi.quantity) FROM productinventory pi " +
            "WHERE pi.productId = p.productId), 0) AS stockQuantity, " +
            "COALESCE((SELECT SUM(op.quantity) FROM orderproduct op " +
            "WHERE op.productId = p.productId), 0) AS unitsSold " +
            "FROM product p LEFT JOIN category c ON p.categoryId = c.categoryId " +
            "WHERE (p.productName LIKE ? OR p.productDesc LIKE ?)");
        if (minPrice != null) sql.append(" AND p.productPrice >= ?");
        if (maxPrice != null) sql.append(" AND p.productPrice <= ?");
        if (!selectedCategories.isEmpty())
        {
            sql.append(" AND p.categoryId IN (");
            for (int i = 0; i < selectedCategories.size(); i++)
            {
                if (i > 0) sql.append(", ");
                sql.append("?");
            }
            sql.append(")");
        }
        if (inStockOnly)
            sql.append(" AND COALESCE((SELECT SUM(pi.quantity) FROM productinventory pi " +
                       "WHERE pi.productId = p.productId), 0) > 0");
        sql.append(" ORDER BY ").append(orderBy);

        try (PreparedStatement productsStatement = con.prepareStatement(sql.toString()))
        {
            String searchPattern = "%" + name.trim() + "%";
            int parameterIndex = 1;
            productsStatement.setString(parameterIndex++, searchPattern);
            productsStatement.setString(parameterIndex++, searchPattern);
            if (minPrice != null) productsStatement.setBigDecimal(parameterIndex++, minPrice);
            if (maxPrice != null) productsStatement.setBigDecimal(parameterIndex++, maxPrice);
            for (Integer categoryId : selectedCategories)
                productsStatement.setInt(parameterIndex++, categoryId);

            try (ResultSet products = productsStatement.executeQuery())
            {
                out.println("<p>Choose ascending or descending order for any column.</p>");
                out.println("<table><thead><tr>");
                for (String[] column : sortableColumns)
                {
                    out.println("<th scope=\"col\">" + column[1] + "<div class=\"sort-controls\">"
                        + "<button type=\"submit\" name=\"sortBy\" value=\"" + column[0] + "_asc\""
                        + " aria-label=\"Sort " + column[1] + " ascending\">&#8593;</button>"
                        + "<button type=\"submit\" name=\"sortBy\" value=\"" + column[0] + "_desc\""
                        + " aria-label=\"Sort " + column[1] + " descending\">&#8595;</button>"
                        + "</div></th>");
                }
                out.println("<th scope=\"col\">Action</th></tr></thead><tbody>");

                int resultCount = 0;
                while (products.next())
                {
                    resultCount++;
                    int id = products.getInt("productId");
                    String productName = products.getString("productName");
                    BigDecimal price = products.getBigDecimal("productPrice");
                    String categoryName = products.getString("categoryName");
                    int stockQuantity = products.getInt("stockQuantity");
                    int unitsSold = products.getInt("unitsSold");
                    String addCartUrl = "addcart.jsp?id=" + id
                        + "&amp;name=" + URLEncoder.encode(productName, StandardCharsets.UTF_8)
                        + "&amp;price=" + price.toPlainString();

                    out.println("<tr><td>" + id + "</td>"
                        + "<td><a href=\"product.jsp?id=" + id + "\">" + escapeHtml(productName) + "</a></td>"
                        + "<td>" + escapeHtml(categoryName == null ? "Uncategorized" : categoryName) + "</td>"
                        + "<td>" + currency.format(price) + "</td>"
                        + "<td>" + unitsSold + "</td>"
                        + "<td>" + stockQuantity + "</td>"
                        + "<td><a href=\"" + addCartUrl + "\">Add to Cart</a></td></tr>");
                }

                if (resultCount == 0)
                    out.println("<tr><td colspan=\"7\">No products match your search and filters.</td></tr>");
                out.println("</tbody></table>");
            }
        }
    }
%>
    </main>
</div>
<%
}
catch (SQLException ex)
{
    log("Unable to search products", ex);
    out.println("<p class=\"filter-error\" role=\"alert\">Unable to load products. Check the Tomcat logs.</p>");
}
%>
</form>
</div>
</body>
</html>
