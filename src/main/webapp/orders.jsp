<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.tap.model.User" %>
<%@ page import="com.tap.model.Order" %>
<%@ page import="com.tap.daoimplementation.OrderDAOImpl" %>
<%@ page import="com.tap.daoimplementation.RestaurantDAOImpl" %>
<%@ page import="java.util.List" %>
<%
    User loggedInUser = (User) session.getAttribute("user");
    if (loggedInUser == null) {
        response.sendRedirect("login?error=please_login");
        return;
    }
    List<Order> orders = new OrderDAOImpl().getOrdersByUser(loggedInUser.getUserId());
    RestaurantDAOImpl restaurantDAO = new RestaurantDAOImpl();

    java.util.Map<Integer, com.tap.model.CartItem> cart = (java.util.Map<Integer, com.tap.model.CartItem>) session.getAttribute("cart");
    int cartCount = 0;
    if (cart != null) {
        for (com.tap.model.CartItem item : cart.values()) {
            cartCount += item.getQuantity();
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <script src="<%=request.getContextPath()%>/js/theme.js?v=20261214e"></script>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link rel="icon" type="image/png" href="<%=request.getContextPath()%>/images/favicon.png?v=20261214e">
    <link rel="shortcut icon" href="<%=request.getContextPath()%>/favicon.ico?v=20261214e">
    <link rel="apple-touch-icon" href="<%=request.getContextPath()%>/images/favicon.png?v=20261214e">
    <title>Your Orders — BiteSpeed</title>
    <link href="https://fonts.googleapis.com/css2?family=Cormorant+Garamond:wght@300;400;600;700&family=Outfit:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="<%=request.getContextPath()%>/css/variables.css">
    <link rel="stylesheet" href="<%=request.getContextPath()%>/css/base.css">
    <link rel="stylesheet" href="<%=request.getContextPath()%>/css/components.css">
    <link rel="stylesheet" href="<%=request.getContextPath()%>/css/layout.css?v=20261214e">
    <link rel="stylesheet" href="<%=request.getContextPath()%>/css/order.css?v=20261214c">
    <link rel="stylesheet" href="<%=request.getContextPath()%>/css/style.css?v=20261214e">
</head>
<body>
    <div class="noise"></div>

    <jsp:include page="/WEB-INF/includes/navbar.jsp">
        <jsp:param name="activeNav" value="orders" />
    </jsp:include>

    <main class="orders-main">
        <h1>Your Dispatch History</h1>
        
        <% if (orders != null && !orders.isEmpty()) { %>
            <div class="orders-table-wrapper">
                <table class="orders-table">
                    <thead>
                        <tr>
                            <th>Order ID</th>
                            <th>Restaurant</th>
                            <th>Date & Time</th>
                            <th>Total Amount</th>
                            <th>Status</th>
                            <th>Action</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for (Order o : orders) { 
                            String restName = "Unknown Hub";
                            try {
                                restName = restaurantDAO.getRestaurant(o.getRestaurantId()).getRestaurantName();
                            } catch (Exception e) {}
                        %>
                            <tr>
                                <td>#BS<%= o.getOrderId() %></td>
                                <td><%= restName %></td>
                                <td><%= o.getOrderDate() %></td>
                                <td>₹<%= o.getTotalAmount() %></td>
                                <td><span class="status-badge <%= o.getOrderStatus().toLowerCase() %>"><%= o.getOrderStatus().toUpperCase() %></span></td>
                                <td><a href="orderDetails.jsp?orderId=<%= o.getOrderId() %>" class="btn-inspect">Inspect Details</a></td>
                            </tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        <% } else { %>
            <div class="empty-orders-view">
                <span>🛸</span>
                <p>No orders registered for this user coordinate.</p>
                <a href="restaurants" class="btn-primary">Browse Resto-Decks</a>
            </div>
        <% } %>
    </main>
</body>
</html>
