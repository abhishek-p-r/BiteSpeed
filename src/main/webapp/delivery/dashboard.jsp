<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.tap.model.User" %>
<%@ page import="com.tap.model.Order" %>
<%@ page import="com.tap.model.Restaurant" %>
<%@ page import="com.tap.model.UserAddress" %>
<%@ page import="com.tap.model.DeliveryTracking" %>
<%@ page import="com.tap.daoimplementation.OrderDAOImpl" %>
<%@ page import="com.tap.daoimplementation.RestaurantDAOImpl" %>
<%@ page import="com.tap.daoimplementation.UserDAOImpl" %>
<%@ page import="com.tap.daoimplementation.UserAddressDAOImpl" %>
<%@ page import="com.tap.daoimplementation.DeliveryTrackingDAOImpl" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.Map" %>
<%@ page import="java.util.HashMap" %>
<%@ page import="java.sql.Timestamp" %>
<%
    User loggedInUser = (User) session.getAttribute("user");
    if (loggedInUser == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp?error=please_login");
        return;
    }

    String uRole = loggedInUser.getRole();
    String adminRole = (String) session.getAttribute("adminRole");
    boolean isAdminUser = "ADMIN".equalsIgnoreCase(uRole)
            || "SUPER_ADMIN".equalsIgnoreCase(uRole)
            || "SUPER_ADMIN".equalsIgnoreCase(adminRole);

    if (!"DELIVERY".equalsIgnoreCase(uRole) && !isAdminUser) {
        response.sendRedirect(request.getContextPath() + "/login.jsp?error=unauthorized");
        return;
    }

    OrderDAOImpl orderDAO = new OrderDAOImpl();
    RestaurantDAOImpl restaurantDAO = new RestaurantDAOImpl();
    UserDAOImpl userDAO = new UserDAOImpl();
    UserAddressDAOImpl userAddressDAO = new UserAddressDAOImpl();
    DeliveryTrackingDAOImpl trackingDAO = new DeliveryTrackingDAOImpl();

    String flashMsg = null;
    String updatedParam = request.getParameter("updated");

    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String action = request.getParameter("action");
        String orderIdParam = request.getParameter("orderId");
        if (orderIdParam != null && !orderIdParam.trim().isEmpty()) {
            try {
                int oId = Integer.parseInt(orderIdParam.trim());
                Order targetOrder = orderDAO.getOrder(oId);
                if (targetOrder != null) {
                    String location = request.getParameter("location");
                    if ("accept".equalsIgnoreCase(action)) {
                        targetOrder.setOrderStatus("OUT_FOR_DELIVERY");
                        orderDAO.updateOrder(targetOrder);

                        DeliveryTracking dt = new DeliveryTracking();
                        dt.setOrderId(oId);
                        dt.setCurrentLocation((location != null && !location.trim().isEmpty())
                                ? location.trim()
                                : "Picked up by " + loggedInUser.getFullName() + " — En Route");
                        dt.setDeliveryStatus("OUT_FOR_DELIVERY");
                        dt.setUpdatedAt(new Timestamp(System.currentTimeMillis()));
                        trackingDAO.addTracking(dt);

                        response.sendRedirect(request.getContextPath() + "/delivery/dashboard.jsp?updated=" + oId + "&mode=picked_up");
                        return;
                    } else if ("update_location".equalsIgnoreCase(action)) {
                        String locText = (location != null && !location.trim().isEmpty())
                                ? location.trim()
                                : "Approaching Customer Drop-off";
                        DeliveryTracking dt = new DeliveryTracking();
                        dt.setOrderId(oId);
                        dt.setCurrentLocation(locText);
                        dt.setDeliveryStatus(targetOrder.getOrderStatus() != null ? targetOrder.getOrderStatus() : "OUT_FOR_DELIVERY");
                        dt.setUpdatedAt(new Timestamp(System.currentTimeMillis()));
                        trackingDAO.addTracking(dt);

                        response.sendRedirect(request.getContextPath() + "/delivery/dashboard.jsp?updated=" + oId + "&mode=location");
                        return;
                    } else if ("deliver".equalsIgnoreCase(action)) {
                        targetOrder.setOrderStatus("DELIVERED");
                        targetOrder.setPaymentStatus("SUCCESS");
                        orderDAO.updateOrder(targetOrder);

                        DeliveryTracking dt = new DeliveryTracking();
                        dt.setOrderId(oId);
                        dt.setCurrentLocation((location != null && !location.trim().isEmpty())
                                ? location.trim()
                                : "Delivered safely to customer by " + loggedInUser.getFullName());
                        dt.setDeliveryStatus("DELIVERED");
                        dt.setUpdatedAt(new Timestamp(System.currentTimeMillis()));
                        trackingDAO.addTracking(dt);

                        response.sendRedirect(request.getContextPath() + "/delivery/dashboard.jsp?updated=" + oId + "&mode=delivered");
                        return;
                    }
                }
            } catch (Exception ex) {
                ex.printStackTrace();
                flashMsg = "Unable to update delivery status: " + ex.getMessage();
            }
        }
    }

    String statusFilter = request.getParameter("filter");
    if (statusFilter == null || statusFilter.trim().isEmpty()) {
        statusFilter = "ACTIVE";
    }

    List<Order> allOrders = orderDAO.getAllOrders();
    if (allOrders == null) {
        allOrders = new ArrayList<>();
    }

    int pendingPickupCount = 0;
    int outForDeliveryCount = 0;
    int deliveredCount = 0;
    double totalDeliveredValue = 0.0;

    List<Order> filteredOrders = new ArrayList<>();
    for (Order o : allOrders) {
        String st = o.getOrderStatus() != null ? o.getOrderStatus().trim().toUpperCase() : "PLACED";
        if ("CANCELLED".equals(st)) {
            continue;
        }
        if ("DELIVERED".equals(st)) {
            deliveredCount++;
            totalDeliveredValue += o.getTotalAmount();
        } else if ("OUT_FOR_DELIVERY".equals(st)) {
            outForDeliveryCount++;
        } else {
            pendingPickupCount++;
        }

        if ("ALL".equalsIgnoreCase(statusFilter)) {
            filteredOrders.add(o);
        } else if ("PICKUP".equalsIgnoreCase(statusFilter) && !"OUT_FOR_DELIVERY".equals(st) && !"DELIVERED".equals(st)) {
            filteredOrders.add(o);
        } else if ("OUT_FOR_DELIVERY".equalsIgnoreCase(statusFilter) && "OUT_FOR_DELIVERY".equals(st)) {
            filteredOrders.add(o);
        } else if ("DELIVERED".equalsIgnoreCase(statusFilter) && "DELIVERED".equals(st)) {
            filteredOrders.add(o);
        } else if ("ACTIVE".equalsIgnoreCase(statusFilter) && !"DELIVERED".equals(st)) {
            filteredOrders.add(o);
        }
    }

    Map<Integer, Restaurant> restCache = new HashMap<>();
    List<Restaurant> allRest = restaurantDAO.getAllRestaurants();
    if (allRest != null) {
        for (Restaurant r : allRest) {
            restCache.put(r.getRestaurantId(), r);
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <script src="<%=request.getContextPath()%>/js/theme.js?v=20261214c"></script>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Delivery Partner Portal — BiteSpeed</title>
    <link href="https://fonts.googleapis.com/css2?family=Cormorant+Garamond:wght@400;600;700&family=Outfit:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="<%=request.getContextPath()%>/css/variables.css">
    <link rel="stylesheet" href="<%=request.getContextPath()%>/css/base.css">
    <link rel="stylesheet" href="<%=request.getContextPath()%>/css/components.css">
    <link rel="stylesheet" href="<%=request.getContextPath()%>/css/layout.css?v=20261214c">
    <link rel="stylesheet" href="<%=request.getContextPath()%>/css/style.css?v=20261214c">
    <style>
        body {
            background-color: #0b0f17;
            color: #ecf0f1;
            font-family: 'Outfit', sans-serif;
            margin: 0;
            padding: 110px 24px 60px;
            min-height: 100vh;
            background-image: radial-gradient(circle at top right, rgba(0, 240, 255, 0.08), transparent 45%),
                              radial-gradient(circle at bottom left, rgba(212, 168, 83, 0.08), transparent 45%);
        }
        .dp-shell {
            max-width: 1220px;
            margin: 0 auto;
        }
        .dp-hero {
            background: rgba(16, 24, 40, 0.85);
            border: 1px solid rgba(0, 240, 255, 0.25);
            border-radius: 18px;
            padding: 28px 32px;
            margin-bottom: 24px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 18px;
            box-shadow: 0 12px 35px rgba(0, 0, 0, 0.5);
        }
        .dp-badge {
            display: inline-block;
            padding: 5px 12px;
            border-radius: 999px;
            background: rgba(34, 197, 94, 0.16);
            border: 1px solid rgba(34, 197, 94, 0.45);
            color: #22c55e;
            font-size: 0.78rem;
            font-weight: 700;
            letter-spacing: 0.08em;
            text-transform: uppercase;
            margin-bottom: 8px;
        }
        .dp-hero h1 {
            margin: 0 0 6px 0;
            font-family: var(--font-serif, 'Cormorant Garamond', serif);
            font-size: 2.1rem;
            color: #fff;
        }
        .dp-hero p {
            margin: 0;
            color: #94a3b8;
            font-size: 0.95rem;
        }
        .dp-actions {
            display: flex;
            gap: 10px;
            flex-wrap: wrap;
        }
        .dp-btn {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            padding: 9px 16px;
            border-radius: 8px;
            text-decoration: none;
            font-weight: 600;
            font-size: 0.88rem;
            border: 1px solid rgba(0, 240, 255, 0.35);
            color: #00f0ff;
            background: rgba(0, 240, 255, 0.08);
            transition: all 0.2s ease;
            cursor: pointer;
        }
        .dp-btn:hover {
            background: rgba(0, 240, 255, 0.2);
            transform: translateY(-1px);
        }
        .dp-btn.gold {
            border-color: rgba(212, 168, 83, 0.45);
            color: #d4a853;
            background: rgba(212, 168, 83, 0.08);
        }
        .dp-stats {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(210px, 1fr));
            gap: 16px;
            margin-bottom: 24px;
        }
        .dp-stat-card {
            background: rgba(16, 24, 40, 0.82);
            border: 1px solid rgba(255, 255, 255, 0.08);
            border-radius: 14px;
            padding: 20px;
        }
        .dp-stat-label {
            color: #94a3b8;
            font-size: 0.8rem;
            text-transform: uppercase;
            letter-spacing: 0.08em;
            margin-bottom: 6px;
        }
        .dp-stat-val {
            font-size: 1.9rem;
            font-weight: 700;
            color: #fff;
        }
        .dp-filters {
            display: flex;
            gap: 10px;
            flex-wrap: wrap;
            margin-bottom: 20px;
        }
        .dp-tab {
            padding: 8px 16px;
            border-radius: 999px;
            text-decoration: none;
            font-size: 0.86rem;
            font-weight: 600;
            color: #94a3b8;
            border: 1px solid rgba(255, 255, 255, 0.12);
            background: rgba(255, 255, 255, 0.03);
        }
        .dp-tab.active {
            color: #0b0f17;
            background: #00f0ff;
            border-color: #00f0ff;
        }
        .dp-alert {
            padding: 13px 18px;
            border-radius: 10px;
            margin-bottom: 20px;
            background: rgba(34, 197, 94, 0.14);
            border: 1px solid rgba(34, 197, 94, 0.45);
            color: #22c55e;
            font-weight: 500;
        }
        .dp-alert.error {
            background: rgba(239, 68, 68, 0.14);
            border-color: rgba(239, 68, 68, 0.45);
            color: #f87171;
        }
        .dp-orders-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(340px, 1fr));
            gap: 18px;
        }
        .dp-order-card {
            background: rgba(16, 24, 40, 0.88);
            border: 1px solid rgba(0, 240, 255, 0.18);
            border-radius: 16px;
            padding: 22px;
            display: flex;
            flex-direction: column;
            gap: 14px;
        }
        .dp-order-top {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            gap: 10px;
            border-bottom: 1px solid rgba(255, 255, 255, 0.08);
            padding-bottom: 12px;
        }
        .dp-order-id {
            font-size: 1.15rem;
            font-weight: 700;
            color: #00f0ff;
        }
        .dp-status-pill {
            padding: 4px 10px;
            border-radius: 999px;
            font-size: 0.74rem;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.05em;
        }
        .dp-status-placed, .dp-status-confirmed, .dp-status-preparing {
            background: rgba(245, 158, 11, 0.16);
            color: #fbbf24;
            border: 1px solid rgba(245, 158, 11, 0.4);
        }
        .dp-status-out_for_delivery {
            background: rgba(0, 240, 255, 0.16);
            color: #00f0ff;
            border: 1px solid rgba(0, 240, 255, 0.4);
        }
        .dp-status-delivered {
            background: rgba(34, 197, 94, 0.16);
            color: #22c55e;
            border: 1px solid rgba(34, 197, 94, 0.4);
        }
        .dp-meta-list {
            display: grid;
            gap: 8px;
            font-size: 0.9rem;
            color: #cbd5e1;
        }
        .dp-meta-row {
            display: flex;
            justify-content: space-between;
            gap: 12px;
        }
        .dp-meta-row span:first-child {
            color: #94a3b8;
        }
        .dp-track-box {
            background: rgba(255, 255, 255, 0.03);
            border: 1px solid rgba(255, 255, 255, 0.08);
            border-radius: 10px;
            padding: 10px 12px;
            font-size: 0.84rem;
            color: #cbd5e1;
        }
        .dp-form-row {
            display: flex;
            gap: 8px;
            flex-wrap: wrap;
        }
        .dp-input {
            flex: 1 1 180px;
            background: rgba(255, 255, 255, 0.06);
            border: 1px solid rgba(255, 255, 255, 0.15);
            border-radius: 8px;
            padding: 9px 12px;
            color: #fff;
            font-family: 'Outfit', sans-serif;
            font-size: 0.88rem;
        }
        .dp-action-btn {
            border: none;
            border-radius: 8px;
            padding: 9px 14px;
            font-weight: 700;
            font-size: 0.84rem;
            cursor: pointer;
            font-family: 'Outfit', sans-serif;
        }
        .dp-action-accept {
            background: linear-gradient(135deg, #00f0ff, #0284c7);
            color: #06101b;
        }
        .dp-action-track {
            background: rgba(212, 168, 83, 0.22);
            color: #f3c669;
            border: 1px solid rgba(212, 168, 83, 0.5);
        }
        .dp-action-deliver {
            background: linear-gradient(135deg, #22c55e, #16a34a);
            color: #052e16;
        }
        .dp-empty {
            background: rgba(16, 24, 40, 0.78);
            border: 1px dashed rgba(255, 255, 255, 0.18);
            border-radius: 16px;
            padding: 40px 24px;
            text-align: center;
            color: #94a3b8;
        }
    </style>
</head>
<body>
    <header id="hdr" style="z-index: 100;">
        <a href="<%=request.getContextPath()%>/index.jsp" class="logo">
            <div class="logo-dot"></div>
            BiteSpeed
        </a>
        <nav>
            <a href="<%=request.getContextPath()%>/index.jsp" class="nav-link">Home</a>
            <a href="<%=request.getContextPath()%>/restaurants.jsp" class="nav-link">Restaurants</a>
            <a href="<%=request.getContextPath()%>/menu.jsp" class="nav-link">Menu</a>
            <a href="<%=request.getContextPath()%>/delivery/dashboard.jsp" class="nav-link active">Delivery Portal</a>
        </nav>
        <div class="hactions">
            <button class="theme-btn" id="theme-toggle" onclick="toggleTheme()" aria-label="Toggle Light/Dark Theme">
                <svg class="theme-icon sun" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                    <circle cx="12" cy="12" r="5"></circle>
                    <line x1="12" y1="1" x2="12" y2="3"></line>
                    <line x1="12" y1="21" x2="12" y2="23"></line>
                    <line x1="4.22" y1="4.22" x2="5.64" y2="5.64"></line>
                    <line x1="18.36" y1="18.36" x2="19.78" y2="19.78"></line>
                    <line x1="1" y1="12" x2="3" y2="12"></line>
                    <line x1="21" y1="12" x2="23" y2="12"></line>
                    <line x1="4.22" y1="19.78" x2="5.64" y2="18.36"></line>
                    <line x1="18.36" y1="5.64" x2="19.78" y2="4.22"></line>
                </svg>
                <svg class="theme-icon moon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                    <path d="M21 12.79A9 9 0 1 1 11.21 3 7 7 0 0 0 21 12.79z"></path>
                </svg>
            </button>
            <div id="auth-header-container" class="auth-header-container">
                <span class="user-greeting" style="color:var(--text-glow); font-weight:500; margin-right:12px;">Hi, <%= loggedInUser.getFullName() %></span>
                <a href="<%=request.getContextPath()%>/profile.jsp" class="auth-btn" style="text-decoration:none; margin-right:8px; display:inline-block; line-height:36px; height:36px; padding:0 15px; border:1px solid var(--border-neon); border-radius:4px; font-family:'Outfit',sans-serif; font-size:14px;">Profile</a>
                <% if (isAdminUser) { %>
                <a href="<%=request.getContextPath()%>/admin/dashboard.jsp" class="auth-btn" style="text-decoration:none; margin-right:8px; display:inline-block; line-height:36px; height:36px; padding:0 15px; border:1px solid var(--border-neon); border-radius:4px; font-family:'Outfit',sans-serif; font-size:14px;">Admin Deck</a>
                <% } %>
                <a href="<%=request.getContextPath()%>/logout" class="auth-btn" style="text-decoration:none; display:inline-block; line-height:36px; height:36px; padding:0 15px; border:1px solid var(--border-neon); border-radius:4px; font-family:'Outfit',sans-serif; font-size:14px;">Logout</a>
            </div>
        </div>
    </header>

    <main class="dp-shell">
        <section class="dp-hero">
            <div>
                <span class="dp-badge">🛵 Delivery Partner Dispatch Console</span>
                <h1>Welcome, <%= loggedInUser.getFullName() %></h1>
                <p>Accept kitchen dispatches, broadcast live GPS checkpoints, and complete doorstep deliveries.</p>
            </div>
            <div class="dp-actions">
                <a href="<%=request.getContextPath()%>/delivery/dashboard.jsp?filter=<%= statusFilter %>" class="dp-btn">🔄 Refresh Queue</a>
                <a href="<%=request.getContextPath()%>/index.jsp" class="dp-btn gold">🏠 Main Website</a>
            </div>
        </section>

        <% if (updatedParam != null) { %>
            <div class="dp-alert">✅ Order #BS<%= updatedParam %> delivery dispatch updated successfully.</div>
        <% } %>
        <% if (flashMsg != null) { %>
            <div class="dp-alert error">❌ <%= flashMsg %></div>
        <% } %>

        <section class="dp-stats">
            <div class="dp-stat-card">
                <div class="dp-stat-label">Ready for Pickup</div>
                <div class="dp-stat-val" style="color:#fbbf24;"><%= pendingPickupCount %></div>
            </div>
            <div class="dp-stat-card">
                <div class="dp-stat-label">Out for Delivery</div>
                <div class="dp-stat-val" style="color:#00f0ff;"><%= outForDeliveryCount %></div>
            </div>
            <div class="dp-stat-card">
                <div class="dp-stat-label">Completed Deliveries</div>
                <div class="dp-stat-val" style="color:#22c55e;"><%= deliveredCount %></div>
            </div>
            <div class="dp-stat-card">
                <div class="dp-stat-label">Delivered Order Volume</div>
                <div class="dp-stat-val" style="color:#d4a853;">₹<%= String.format("%.0f", totalDeliveredValue) %></div>
            </div>
        </section>

        <nav class="dp-filters">
            <a class="dp-tab <%= "ACTIVE".equalsIgnoreCase(statusFilter) ? "active" : "" %>" href="dashboard.jsp?filter=ACTIVE">Active Queue (<%= pendingPickupCount + outForDeliveryCount %>)</a>
            <a class="dp-tab <%= "PICKUP".equalsIgnoreCase(statusFilter) ? "active" : "" %>" href="dashboard.jsp?filter=PICKUP">Ready for Pickup (<%= pendingPickupCount %>)</a>
            <a class="dp-tab <%= "OUT_FOR_DELIVERY".equalsIgnoreCase(statusFilter) ? "active" : "" %>" href="dashboard.jsp?filter=OUT_FOR_DELIVERY">Out for Delivery (<%= outForDeliveryCount %>)</a>
            <a class="dp-tab <%= "DELIVERED".equalsIgnoreCase(statusFilter) ? "active" : "" %>" href="dashboard.jsp?filter=DELIVERED">Completed (<%= deliveredCount %>)</a>
            <a class="dp-tab <%= "ALL".equalsIgnoreCase(statusFilter) ? "active" : "" %>" href="dashboard.jsp?filter=ALL">All Orders (<%= allOrders.size() %>)</a>
        </nav>

        <% if (filteredOrders.isEmpty()) { %>
            <div class="dp-empty">
                <h3>No orders in this queue yet</h3>
                <p>New customer orders placed on BiteSpeed will appear here automatically for pickup and live tracking.</p>
                <a href="<%=request.getContextPath()%>/restaurants.jsp" class="dp-btn" style="margin-top:10px;">Browse Restaurants</a>
            </div>
        <% } else { %>
            <section class="dp-orders-grid">
                <%
                    for (Order o : filteredOrders) {
                        String st = o.getOrderStatus() != null ? o.getOrderStatus().trim().toUpperCase() : "PLACED";
                        Restaurant r = restCache.get(o.getRestaurantId());
                        String restName = (r != null && r.getRestaurantName() != null) ? r.getRestaurantName() : "Restaurant #" + o.getRestaurantId();
                        String restLoc = (r != null && r.getAddress() != null && !r.getAddress().isEmpty())
                                ? r.getAddress() + (r.getCity() != null ? ", " + r.getCity() : "")
                                : (r != null && r.getCity() != null ? r.getCity() : "Kitchen Hub");

                        User cust = null;
                        try { cust = userDAO.getUser(o.getUserId()); } catch (Exception ignored) {}
                        String custName = (cust != null && cust.getFullName() != null) ? cust.getFullName() : "Customer #" + o.getUserId();
                        String custPhone = (cust != null && cust.getPhone() != null && !cust.getPhone().isEmpty()) ? cust.getPhone() : "Not provided";

                        String dropAddress = "Customer Address on File";
                        try {
                            List<UserAddress> addrs = userAddressDAO.getAddressesByUser(o.getUserId());
                            if (addrs != null && !addrs.isEmpty()) {
                                UserAddress ua = addrs.get(addrs.size() - 1);
                                dropAddress = ua.getAddressLine()
                                        + (ua.getCity() != null ? ", " + ua.getCity() : "")
                                        + (ua.getPincode() != null ? " - " + ua.getPincode() : "");
                            }
                        } catch (Exception ignored) {}

                        String latestLocation = "Awaiting pickup scan";
                        try {
                            List<DeliveryTracking> tracks = trackingDAO.getTrackingByOrder(o.getOrderId());
                            if (tracks != null && !tracks.isEmpty()) {
                                latestLocation = tracks.get(0).getCurrentLocation();
                            }
                        } catch (Exception ignored) {}

                        String badgeClass = "dp-status-placed";
                        if ("OUT_FOR_DELIVERY".equals(st)) badgeClass = "dp-status-out_for_delivery";
                        else if ("DELIVERED".equals(st)) badgeClass = "dp-status-delivered";
                %>
                <article class="dp-order-card">
                    <div class="dp-order-top">
                        <div>
                            <div class="dp-order-id">Order #BS<%= o.getOrderId() %></div>
                            <div style="font-size:0.8rem; color:#94a3b8; margin-top:2px;"><%= o.getOrderDate() != null ? o.getOrderDate() : "" %></div>
                        </div>
                        <span class="dp-status-pill <%= badgeClass %>"><%= st.replace("_", " ") %></span>
                    </div>

                    <div class="dp-meta-list">
                        <div class="dp-meta-row">
                            <span>Pickup Kitchen</span>
                            <strong><%= restName %></strong>
                        </div>
                        <div class="dp-meta-row">
                            <span>Kitchen Address</span>
                            <span style="text-align:right;"><%= restLoc %></span>
                        </div>
                        <div class="dp-meta-row">
                            <span>Customer</span>
                            <strong><%= custName %> (<%= custPhone %>)</strong>
                        </div>
                        <div class="dp-meta-row">
                            <span>Drop-off Address</span>
                            <span style="text-align:right;"><%= dropAddress %></span>
                        </div>
                        <div class="dp-meta-row">
                            <span>Total / Payment</span>
                            <strong style="color:#d4a853;">₹<%= String.format("%.2f", o.getTotalAmount()) %> • <%= o.getPaymentMode() != null ? o.getPaymentMode() : "COD" %> (<%= o.getPaymentStatus() != null ? o.getPaymentStatus() : "PENDING" %>)</strong>
                        </div>
                    </div>

                    <div class="dp-track-box">
                        📍 <strong>Last Checkpoint:</strong> <%= latestLocation %>
                    </div>

                    <% if (!"DELIVERED".equals(st)) { %>
                        <form method="POST" action="<%=request.getContextPath()%>/delivery/dashboard.jsp" class="dp-form-row">
                            <input type="hidden" name="orderId" value="<%= o.getOrderId() %>" />
                            <input type="text" name="location" class="dp-input" placeholder="Checkpoint note (e.g. MG Road Signal)" />
                            <% if (!"OUT_FOR_DELIVERY".equals(st)) { %>
                                <button type="submit" name="action" value="accept" class="dp-action-btn dp-action-accept">🛵 Accept & Pick Up</button>
                            <% } else { %>
                                <button type="submit" name="action" value="update_location" class="dp-action-btn dp-action-track">📍 Update Location</button>
                                <button type="submit" name="action" value="deliver" class="dp-action-btn dp-action-deliver">✅ Mark Delivered</button>
                            <% } %>
                        </form>
                    <% } %>
                </article>
                <% } %>
            </section>
        <% } %>
    </main>
</body>
</html>
