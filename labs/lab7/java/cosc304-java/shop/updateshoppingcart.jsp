<%@ page import="java.util.HashMap, java.util.ArrayList" %>
<%
    // get the cart
    @SuppressWarnings("unchecked")
    HashMap<String, ArrayList<Object>> productList =
        (HashMap<String, ArrayList<Object>>) session.getAttribute("productList");

    if (productList != null){
        // Update product quantities
        ArrayList<String> ids = new ArrayList<>(productList.keySet());

        for (String id : ids){
            String value = request.getParameter("quantity_" + id);

            if (value != null){
                int quantity = Integer.parseInt(value);

                if (quantity == 0)
                    productList.remove(id);
                else
                    productList.get(id).set(3, quantity);
            }
        }
    }

    response.sendRedirect("showcart.jsp");
%>