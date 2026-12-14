<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.tap.model.User" %>
<%
    String activeNav = request.getParameter("activeNav");
    if (activeNav == null) activeNav = "";

    User adminNavUser = (User) session.getAttribute("user");
    String adminNavRole = (String) session.getAttribute("adminRole");
    Integer adminNavRestId = (Integer) session.getAttribute("assignedRestaurantId");
    boolean adminNavIsSuper = "SUPER_ADMIN".equalsIgnoreCase(adminNavRole)
            || (adminNavUser != null && "ADMIN".equalsIgnoreCase(adminNavUser.getRole()) && (adminNavRestId == null || adminNavRestId == 0));
    String ctx = request.getContextPath();
%>
    <!-- ADMIN HEADER -->
    <header id="hdr" class="admin-hdr">
        <a href="<%=ctx%>/admin/dashboard.jsp" class="logo">
            <div class="logo-dot"></div>
            BiteSpeed Admin
        </a>
        <nav>
            <a href="<%=ctx%>/admin/dashboard.jsp" class="nav-link <%= "dashboard".equals(activeNav) ? "active" : "" %>">Dashboard</a>
            <% if (adminNavIsSuper) { %>
                <a href="<%=ctx%>/admin/users.jsp" class="nav-link <%= "users".equals(activeNav) ? "active" : "" %>">Users</a>
            <% } %>
            <a href="<%=ctx%>/admin/restaurants.jsp" class="nav-link <%= "restaurants".equals(activeNav) ? "active" : "" %>">Restaurants</a>
            <a href="<%=ctx%>/admin/menus.jsp" class="nav-link <%= "menus".equals(activeNav) ? "active" : "" %>">Menus</a>
            <a href="<%=ctx%>/admin/orders.jsp" class="nav-link <%= "orders".equals(activeNav) ? "active" : "" %>">Orders</a>
            <% if (adminNavIsSuper) { %>
                <a href="<%=ctx%>/admin/payments.jsp" class="nav-link <%= "payments".equals(activeNav) ? "active" : "" %>">Payments</a>
            <% } %>
            <a href="<%=ctx%>/admin/reports.jsp" class="nav-link <%= "reports".equals(activeNav) ? "active" : "" %>">Reports</a>
            <a href="<%=ctx%>/index.jsp" class="nav-link">Storefront</a>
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
                <span class="user-greeting" style="color:var(--gold); font-weight:500; margin-right:12px;"><%= adminNavIsSuper ? "Admin: " : "Partner: " %><%= adminNavUser != null ? adminNavUser.getFullName() : "Operator" %></span>
                <a href="<%=ctx%>/admin/loginHistory.jsp" class="auth-btn <%= "loginHistory".equals(activeNav) ? "active" : "" %>" style="text-decoration:none; margin-right:8px; display:inline-block; line-height:36px; height:36px; padding:0 12px; border:1px solid var(--border-neon); border-radius:4px; font-family:'Outfit',sans-serif; font-size:13px;">Logs</a>
                <a href="<%=ctx%>/profile.jsp" class="auth-btn" style="text-decoration:none; margin-right:8px; display:inline-block; line-height:36px; height:36px; padding:0 12px; border:1px solid var(--border-neon); border-radius:4px; font-family:'Outfit',sans-serif; font-size:13px;">Profile</a>
                <a href="<%=ctx%>/logout" class="auth-btn" style="text-decoration:none; display:inline-block; line-height:36px; height:36px; padding:0 12px; border:1px solid var(--border-neon); border-radius:4px; font-family:'Outfit',sans-serif; font-size:13px;">Logout</a>
            </div>
            <button class="hamburger" id="hbg" type="button" onclick="toggleMnav()" aria-label="Toggle Navigation Menu" aria-expanded="false">
                <span></span><span></span><span></span>
            </button>
        </div>
    </header>
