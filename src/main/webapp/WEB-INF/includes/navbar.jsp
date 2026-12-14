<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.tap.model.User" %>
<%@ page import="com.tap.model.CartItem" %>
<%@ page import="java.util.Map" %>
<%
    String activeNav = request.getParameter("activeNav");
    if (activeNav == null) activeNav = "";
    boolean useCartDrawer = "true".equalsIgnoreCase(request.getParameter("useCartDrawer"));
    String navContext = request.getParameter("navContext");
    if (navContext == null) navContext = "";

    User navUser = (User) session.getAttribute("user");
    Map<Integer, CartItem> navCart = (Map<Integer, CartItem>) session.getAttribute("cart");
    int navCartCount = 0;
    if (navCart != null) {
        for (CartItem item : navCart.values()) {
            navCartCount += item.getQuantity();
        }
    }

    String navRole = (navUser != null && navUser.getRole() != null) ? navUser.getRole() : "";
    boolean navIsAdmin = "ADMIN".equalsIgnoreCase(navRole)
            || "SUPER_ADMIN".equalsIgnoreCase(navRole)
            || "RESTAURANT_ADMIN".equalsIgnoreCase(navRole)
            || "VENDOR".equalsIgnoreCase(navRole)
            || "OWNER".equalsIgnoreCase(navRole);
    boolean navIsSuperAdmin = "ADMIN".equalsIgnoreCase(navRole) || "SUPER_ADMIN".equalsIgnoreCase(navRole);
    boolean navIsDelivery = "DELIVERY".equalsIgnoreCase(navRole);
    String ctx = request.getContextPath();
%>
    <!-- HEADER -->
    <header id="hdr">
        <a href="<%=ctx%>/index.jsp" class="logo">
            <div class="logo-dot"></div>
            BiteSpeed
        </a>
        <nav>
            <a href="<%=ctx%>/index.jsp" class="nav-link <%= "home".equals(activeNav) ? "active" : "" %>">Home</a>
            <a href="<%=ctx%>/restaurants.jsp" class="nav-link <%= "restaurants".equals(activeNav) ? "active" : "" %>">Restaurants</a>
            <a href="<%=ctx%>/menu.jsp" class="nav-link <%= "menu".equals(activeNav) ? "active" : "" %>">Menu</a>
            <% if ("delivery".equals(navContext)) { %>
                <a href="<%=ctx%>/delivery/dashboard.jsp" class="nav-link <%= "delivery".equals(activeNav) ? "active" : "" %>">Delivery Portal</a>
            <% } else { %>
                <a href="<%=ctx%>/cart.jsp" class="nav-link <%= "cart".equals(activeNav) ? "active" : "" %>">Cart</a>
                <a href="<%=ctx%>/orders.jsp" class="nav-link <%= "orders".equals(activeNav) ? "active" : "" %>">Orders</a>
            <% } %>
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
                <% if (navUser != null) { %>
                    <span class="user-greeting" style="color:var(--text-glow); font-weight:500; margin-right:12px;">Hi, <%= navUser.getFullName() %></span>
                    <a href="<%=ctx%>/profile.jsp" class="auth-btn <%= "profile".equals(activeNav) ? "active" : "" %>" style="text-decoration:none; margin-right:8px; display:inline-block; line-height:36px; height:36px; padding:0 14px; border:1px solid var(--border-neon); border-radius:4px; font-family:'Outfit',sans-serif; font-size:14px;">Profile</a>
                    <% if (!"delivery".equals(navContext)) { %>
                        <a href="<%=ctx%>/orders.jsp" class="auth-btn <%= "orders".equals(activeNav) ? "active" : "" %>" style="text-decoration:none; margin-right:8px; display:inline-block; line-height:36px; height:36px; padding:0 14px; border:1px solid var(--border-neon); border-radius:4px; font-family:'Outfit',sans-serif; font-size:14px;">Orders</a>
                    <% } %>
                    <% if (navIsAdmin) { %>
                        <a href="<%=ctx%>/admin/dashboard.jsp" class="auth-btn" style="text-decoration:none; margin-right:8px; display:inline-block; line-height:36px; height:36px; padding:0 14px; border:1px solid var(--border-neon); border-radius:4px; font-family:'Outfit',sans-serif; font-size:14px;"><%= navIsSuperAdmin ? "Admin" : "Restaurant Portal" %></a>
                    <% } else if (navIsDelivery && !"delivery".equals(navContext)) { %>
                        <a href="<%=ctx%>/delivery/dashboard.jsp" class="auth-btn" style="text-decoration:none; margin-right:8px; display:inline-block; line-height:36px; height:36px; padding:0 14px; border:1px solid var(--border-neon); border-radius:4px; font-family:'Outfit',sans-serif; font-size:14px;">Delivery Portal</a>
                    <% } %>
                    <a href="<%=ctx%>/logout" class="auth-btn" style="text-decoration:none; display:inline-block; line-height:36px; height:36px; padding:0 14px; border:1px solid var(--border-neon); border-radius:4px; font-family:'Outfit',sans-serif; font-size:14px;">Logout</a>
                <% } else { %>
                    <a href="<%=ctx%>/login.jsp" class="auth-btn <%= "login".equals(activeNav) ? "active" : "" %>" style="text-decoration:none; margin-right:8px; display:inline-block; line-height:36px; height:36px; padding:0 14px; border:1px solid var(--border-neon); border-radius:4px; font-family:'Outfit',sans-serif; font-size:14px; text-align:center;">Sign In</a>
                    <a href="<%=ctx%>/register.jsp" class="auth-btn <%= "register".equals(activeNav) ? "active" : "" %>" style="text-decoration:none; display:inline-block; line-height:36px; height:36px; padding:0 14px; border:1px solid var(--border-neon); border-radius:4px; font-family:'Outfit',sans-serif; font-size:14px; text-align:center;">Sign Up</a>
                <% } %>
            </div>
            <% if (!"delivery".equals(navContext)) { %>
                <% if (useCartDrawer) { %>
                    <button class="cart-btn" type="button" onclick="toggleCart()">
                        Cart <span class="cbadge" id="cbadge"><%= navCartCount %></span>
                    </button>
                <% } else { %>
                    <a href="<%=ctx%>/cart.jsp" class="cart-btn" style="text-decoration:none; display:inline-flex; align-items:center; gap:6px;">
                        Cart <span class="cbadge" id="cbadge"><%= navCartCount %></span>
                    </a>
                <% } %>
            <% } %>
            <button class="hamburger" id="hbg" type="button" onclick="toggleMnav()" aria-label="Toggle Navigation Menu" aria-expanded="false">
                <span></span><span></span><span></span>
            </button>
        </div>
    </header>
