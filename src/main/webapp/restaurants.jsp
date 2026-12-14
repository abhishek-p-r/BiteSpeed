<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>

<%@ page import="com.tap.model.Restaurant"%>
<%@ page import="com.tap.daoimplementation.RestaurantDAOImpl"%>
<%@ page import="java.util.List"%>

<%@ page import="com.tap.model.Restaurant"%>
<%@ page import="java.util.List"%>

<%-- 
List<Restaurant> restaurants = restaurantDAO.getAllRestaurants(); 
--%>
<%
RestaurantDAOImpl restaurantDAO = new RestaurantDAOImpl();
List<Restaurant> restaurants = restaurantDAO.getAllRestaurants(); 

java.util.Map<Integer, com.tap.model.CartItem> restCart = (java.util.Map<Integer, com.tap.model.CartItem>) session.getAttribute("cart");
int restCartCount = 0;
if (restCart != null) {
    for (com.tap.model.CartItem item : restCart.values()) {
        restCartCount += item.getQuantity();
    }
}
%>


<!DOCTYPE html>
<html lang="en">

<head>
    <script src="<%=request.getContextPath()%>/js/theme.js?v=20261214f"></script>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link rel="icon" type="image/png" href="<%=request.getContextPath()%>/images/favicon.png?v=20261214f">
    <link rel="shortcut icon" href="<%=request.getContextPath()%>/favicon.ico?v=20261214f">
    <link rel="apple-touch-icon" href="<%=request.getContextPath()%>/images/favicon.png?v=20261214f">
    <title>BiteSpeed Restaurants — Browse Top Hubs</title>
    
    <link href="https://fonts.googleapis.com/css2?family=Cormorant+Garamond:wght@300;400;600;700&family=Outfit:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="<%=request.getContextPath()%>/css/variables.css">
    <link rel="stylesheet" href="<%=request.getContextPath()%>/css/base.css">
    <link rel="stylesheet" href="<%=request.getContextPath()%>/css/components.css">
    <link rel="stylesheet" href="<%=request.getContextPath()%>/css/layout.css?v=20261214f">
    <link rel="stylesheet" href="<%=request.getContextPath()%>/css/auth.css">
    <link rel="stylesheet" href="<%=request.getContextPath()%>/css/restaurant.css?v=20261214c">
    <link rel="stylesheet" href="<%=request.getContextPath()%>/css/style.css?v=20261214f">
</head>
<body>
    <div class="noise"></div>

    <jsp:include page="/WEB-INF/includes/navbar.jsp">
        <jsp:param name="activeNav" value="restaurants" />
    </jsp:include>

    
        <!-- Restaurants -->
    

	<section class="section-pad" style="padding-top: 120px;">


		<div class="container">


			<h1 class="section-title">Best Restaurants</h1>


			<p class="section-sub">Explore delicious food from top
				restaurants.</p>



			<div class="rcards">



				<%
				if (restaurants != null && !restaurants.isEmpty()) {

					for (Restaurant restaurant : restaurants) {
				%>



				<article class="rcard">


					<div class="rcard-img">
						<%
							String rImgUrl = com.tap.utility.ImageResolver.resolveRestaurantImageUrl(
									request.getContextPath(),
									restaurant.getRestaurantName(),
									restaurant.getImage()
							);
						%>
						<img
							src="<%= rImgUrl %>"
							alt="<%=restaurant.getRestaurantName()%>"
							onerror="this.src='<%=request.getContextPath()%>/images/empire.png';" />



						<span class="rcard-badge" style="<%= restaurant.isActive() ? "background:rgba(34,197,94,0.2); color:#22c55e; border:1px solid #22c55e;" : "background:rgba(239,68,68,0.2); color:#ef4444; border:1px solid #ef4444;" %>">
							<%= restaurant.isActive() ? "🟢 OPEN FOR ORDERS" : "🔴 CLOSED / INACTIVE" %>
						</span>

					</div>

					<div class="rcard-body">

						<div class="rcard-top">

							<h3>
								<%=restaurant.getRestaurantName()%>
							</h3>

							<span class="rrating"> ⭐ <%=restaurant.getRating()%>
							</span>

						</div>

						<p>
							<%=restaurant.getDescription()%>
						</p>

						<div class="rmeta">
							<span> 📍 <%=restaurant.getCity()%> </span> 
							<span> <%= restaurant.getCuisineType() != null ? restaurant.getCuisineType() : "Gourmet" %> </span>
						</div>
						
						<div class="rcard-action">
						<% if (restaurant.isActive()) { %>
							<button type="button" class="btn-view-menu" onclick="location.href='<%=request.getContextPath()%>/menu?restaurantId=<%=restaurant.getRestaurantId()%>'">
								View Menu &amp; Order →
							</button>
						<% } else { %>
							<button type="button" class="btn-view-menu is-closed" onclick="location.href='<%=request.getContextPath()%>/menu?restaurantId=<%=restaurant.getRestaurantId()%>'">
								View Menu (Closed)
							</button>
						<% } %>
						</div>
					</div>
				</article>




				<%

    }

}
else{

%>


				<h3>No Restaurants Available</h3>


				<%

}

%>



			</div>


		</div>


	</section>


</body>

</html>