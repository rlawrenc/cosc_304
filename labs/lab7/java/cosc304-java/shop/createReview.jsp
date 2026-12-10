<%@ include file="auth.jsp" %>
<%@ include file="jdbc.jsp" %>
<%@ page import="java.util.*" %> 
<%
request.setCharacterEncoding("UTF-8");

Set<String> requiredFields = Set.of("productId", "reviewText", "rating");
HashMap<String, String> formData = new HashMap<>();

for (String field : requiredFields) {
    String value = request.getParameter(field);
    if (value == null || value.trim().isEmpty()) {
        session.setAttribute("reviewCreationMessage", "All fields are required.");
        response.sendRedirect("review.jsp");
        return;
    }
    formData.put(field, value.trim());
}

boolean reviewCreated = false;

if (!formData.get("rating").matches("[1-5]")) {
    session.setAttribute("reviewCreationMessage", "Rating must be a number between 1 and 5.");
    response.sendRedirect("review.jsp");
    return;
}

if (formData.get("reviewText").length() > 1000) {
    session.setAttribute("reviewCreationMessage", "Review text must not exceed 1000 characters.");
    response.sendRedirect("review.jsp");
    return;
}

try(Connection con = getConnection()) {
    String username = (String) session.getAttribute("username");
    Integer customerId = -1;
    String getCustomerIdSQL = "SELECT customerId FROM customer WHERE userid = ?";
    try (PreparedStatement getCustomerIdStmt = con.prepareStatement(getCustomerIdSQL)) {
        getCustomerIdStmt.setString(1, username);
        try (ResultSet rs = getCustomerIdStmt.executeQuery()) {
            if (rs.next()) {
                customerId = rs.getInt("customerId");
            } else {
                session.setAttribute("reviewCreationMessage", "User not found.");
                response.sendRedirect("review.jsp");
                return;
            }
        }
    }

    boolean verifiedPurchase = false;
    String checkPurchaseSQL = """
        SELECT COUNT(*)
        FROM ordersummary os
        JOIN orderproduct op ON os.orderId = op.orderId
        WHERE os.customerId = ? AND op.productId = ?
    """;
    try (PreparedStatement checkPurchaseStmt = con.prepareStatement(checkPurchaseSQL)) {
        checkPurchaseStmt.setInt(1, customerId);
        checkPurchaseStmt.setInt(2, Integer.parseInt(formData.get("productId")));
        try (ResultSet rs = checkPurchaseStmt.executeQuery()) {
            if (rs.next() && rs.getInt(1) > 0) {
                verifiedPurchase = true;
            }
        }
    }

    String insertSQL = """
        INSERT INTO review (productId, customerId, reviewComment, reviewRating, verified)
        VALUES (?, ?, ?, ?, ?)
    """;

    try (PreparedStatement pstmt = con.prepareStatement(insertSQL)) {
        pstmt.setInt(1, Integer.parseInt(formData.get("productId")));
        pstmt.setInt(2, customerId);
        pstmt.setString(3, formData.get("reviewText"));
        pstmt.setInt(4, Integer.parseInt(formData.get("rating")));
        pstmt.setBoolean(5, verifiedPurchase);
        int rowsAffected = pstmt.executeUpdate();
        reviewCreated = rowsAffected > 0;
    }
} catch (SQLException e) {
    log("Error creating review", e);
}
if (reviewCreated) {
    session.setAttribute("reviewCreationMessage", "Review created successfully.");
    response.sendRedirect("productDetails.jsp?productId=" + formData.get("productId"));
} else {
    session.setAttribute("reviewCreationMessage", "Failed to create review. Please try again.");
    response.sendRedirect("review.jsp");
}
return;
%>