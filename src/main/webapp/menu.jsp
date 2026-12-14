<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>

	<%@ page import="com.tap.model.Restaurant" %>
		<%@ page import="com.tap.model.Menu" %>
			<%@ page import="com.tap.model.User" %>
				<%@ page import="com.tap.daoimplementation.RestaurantDAOImpl" %>
					<%@ page import="com.tap.daoimplementation.MenuDAOImpl" %>
						<%@ page import="java.util.List" %>




							<% User loggedInUser=(User) session.getAttribute("user"); Restaurant restaurant=(Restaurant)
								request.getAttribute("restaurant"); List<Menu> menuList =
								(List<Menu>) request.getAttribute("menuList");
								if (menuList == null || menuList.isEmpty()) {
									try {
										menuList = new MenuDAOImpl().getAllMenus();
									} catch (Exception e) {}
								}

									java.util.Map<Integer, com.tap.model.CartItem> cart =
										(java.util.Map<Integer, com.tap.model.CartItem>) session.getAttribute("cart");
									int cartCount = 0;
									if (cart != null) {
										for (com.tap.model.CartItem ci : cart.values()) {
											cartCount += ci.getQuantity();
										}
									}

									java.util.Set<Integer> topSellingMenuIds = new java.util.HashSet<>();
									try (java.sql.Connection con = com.tap.utility.DBConnection.getConnection()) {
										if (con != null) {
											String tSql = "SELECT menu_id FROM order_items GROUP BY menu_id ORDER BY SUM(quantity) DESC LIMIT 5";
											try (java.sql.Statement st = con.createStatement(); java.sql.ResultSet rs = st.executeQuery(tSql)) {
												while (rs.next()) {
													topSellingMenuIds.add(rs.getInt("menu_id"));
												}
											} catch (Exception ignored) {}
										}
									} catch (Exception ignored) {}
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

												<title>
													<%=restaurant !=null ? restaurant.getRestaurantName() : "Menu" %>
														- BiteSpeed
												</title>

												<link
													href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600;700&display=swap"
													rel="stylesheet">
												<link rel="stylesheet"
													href="<%=request.getContextPath()%>/css/variables.css">
												<link rel="stylesheet"
													href="<%=request.getContextPath()%>/css/base.css">
												<link rel="stylesheet"
													href="<%=request.getContextPath()%>/css/components.css">
												<link rel="stylesheet"
													href="<%=request.getContextPath()%>/css/layout.css?v=20261214f">
												<link rel="stylesheet"
													href="<%=request.getContextPath()%>/css/menu.css?v=20261214c">
												<link rel="stylesheet"
													href="<%=request.getContextPath()%>/css/style.css?v=20261214f">

												<style>
													.menu-main {
														margin-top: 120px !important;
													}

													.qty-selector {
														display: flex;
														align-items: center;
														gap: 10px;
														margin-bottom: 15px;
														background: rgba(255, 255, 255, 0.05);
														border: 1px solid var(--border);
														border-radius: 6px;
														padding: 5px 10px;
														width: fit-content;
													}

													.qty-btn {
														background: transparent;
														border: none;
														color: var(--gold);
														font-size: 1.2rem;
														cursor: pointer;
														width: 25px;
														height: 25px;
														display: flex;
														align-items: center;
														justify-content: center;
														transition: opacity 0.2s;
													}

													.qty-btn:hover {
														opacity: 0.8;
													}

													.qty-val {
														background: transparent;
														border: none;
														color: var(--text);
														width: 30px;
														text-align: center;
														font-size: 1rem;
														font-weight: 600;
													}

													.qty-val::-webkit-outer-spin-button,
													.qty-val::-webkit-inner-spin-button {
														-webkit-appearance: none;
														margin: 0;
													}

													.qty-val {
														-moz-appearance: textfield;
													}
												</style>

											</head>

											<body>


												<div class="noise"></div>
												<jsp:include page="/WEB-INF/includes/navbar.jsp">
													<jsp:param name="activeNav" value="menu" />
												</jsp:include>

												<main class="menu-main">

													<% boolean isAllMenusView = (restaurant == null);
													   String headerTitle = isAllMenusView ? "All Gourmet Dishes" : restaurant.getRestaurantName();
													   String headerCuisine = isAllMenusView ? "Curated Bites From All Partner Kitchens" : restaurant.getCuisineType();
													   String headerMeta = isAllMenusView ? "⭐ 4.7+ Avg Rating | Nationwide Delivery" : ("⭐ " + restaurant.getRating() + " | " + restaurant.getAddress());
													   boolean canOrderMenu = isAllMenusView || restaurant.isActive();
													%>
														<section class="menu-header">

															<div class="menu-header-content">

																<h1>
																	<%=headerTitle%>
																	<% if (!isAllMenusView) { %>
																	<span style="font-size:0.85rem; padding:4px 12px; border-radius:20px; vertical-align:middle; margin-left:10px; font-weight:700; <%= restaurant.isActive() ? "background:rgba(34,197,94,0.2); color:#22c55e; border:1px solid #22c55e;" : "background:rgba(239,68,68,0.2); color:#ef4444; border:1px solid #ef4444;" %>">
																		<%= restaurant.isActive() ? "🟢 OPEN FOR ORDERS" : "🔴 INACTIVE / CLOSED" %>
																	</span>
																	<% } %>
																</h1>
																<p class="cuisine-type">
																	<%=headerCuisine%>
																</p>

																<p class="meta">
																	<%=headerMeta%>
																</p>

															</div>

														</section>

														<% if (!canOrderMenu) { %>
															<div style="background: rgba(239, 68, 68, 0.15); border: 1px solid #ef4444; color: #ef4444; padding: 16px 22px; border-radius: 12px; margin: 20px auto; max-width:1200px; display: flex; align-items: center; gap: 14px; font-weight: 600; box-shadow: 0 4px 20px rgba(239, 68, 68, 0.2);">
																<span style="font-size:1.6rem;">🔴</span>
																<div>
																	<strong style="display:block; color:#fff; font-size:1.05rem; margin-bottom:2px;">RESTAURANT INACTIVE — ORDERS DISABLED</strong>
																	This restaurant is currently set to Inactive. Menu dishes are displayed for browsing only. Placing orders and selecting items is disabled.
																</div>
															</div>
														<% } %>

														<section class="menu-grid">

															<% if(menuList != null && !menuList.isEmpty()){
																for(Menu menu : menuList){ 
																	String cImgUrl = com.tap.utility.ImageResolver.resolveFoodImageUrl(
																			request.getContextPath(),
																			menu.getItemName(),
																			menu.getImage()
																	);
																	int itemRestId = isAllMenusView ? menu.getRestaurantId() : restaurant.getRestaurantId();
															%>

																<% boolean isBestSeller = topSellingMenuIds != null && topSellingMenuIds.contains(menu.getMenuId()); %>
																<div class="menu-card" style="position:relative;">
																	<% if (isBestSeller) { %>
																		<span style="position:absolute; top:12px; right:12px; background:linear-gradient(135deg,#ff4e50,#f9d423); color:#000; font-weight:800; font-size:0.7rem; padding:4px 10px; border-radius:20px; box-shadow:0 4px 12px rgba(255,78,80,0.5); z-index:5; letter-spacing:0.5px;">🔥 MOST ORDERED</span>
																	<% } %>

																	<div class="menu-img-wrap">

																		<img src="<%= cImgUrl %>"
																			alt="<%=menu.getItemName()%>"
																			onerror="this.src='<%=request.getContextPath()%>/images/indian_thali.png';">

																	</div>

																	<div class="menu-info">

																		<div class="menu-title-row">

																			<h3>

																				<%=menu.getItemName()%>

																			</h3>

																			<span class="price"> ₹<%=menu.getPrice()%>

																			</span>

																		</div>

																		<p class="description">


																			<%=menu.getDescription()%>


																		</p>

																		<% com.tap.model.CartItem existingItem=(cart
																			!=null) ? cart.get(menu.getMenuId()) : null;
																			int cartQty=(existingItem !=null) ?
																			existingItem.getQuantity() : 0; %>
																			
																			<% if (canOrderMenu) { %>
																				<form
																					action="<%=request.getContextPath()%>/cart"
																					method="post"
																					id="qty-form-<%= menu.getMenuId() %>">
																					<input type="hidden" name="itemId"
																						value="<%=menu.getMenuId()%>">
																					<input type="hidden" name="restaurantId"
																						value="<%=itemRestId%>">

																					<% if (cartQty==0) { %>
																						<input type="hidden" name="action"
																							value="add">
																						<input type="hidden" name="quantity"
																							value="1">
																						<button type="submit"
																							class="add-to-cart-btn">Add To
																							Cart +</button>
																						<% } else { %>
																							<input type="hidden"
																								name="action" value="update"
																								id="action-<%= menu.getMenuId() %>">
																							<input type="hidden"
																								name="quantity"
																								value="<%= cartQty %>"
																								id="qty-<%= menu.getMenuId() %>">
																							<div class="qty-selector"
																								style="display: flex;">
																								<button type="button"
																									class="qty-btn minus"
																									onclick="submitMenuQtyChange('<%= menu.getMenuId() %>', -1)">−</button>
																								<span class="qty-val">
																									<%= cartQty %>
																								</span>
																								<button type="button"
																									class="qty-btn plus"
																									onclick="submitMenuQtyChange('<%= menu.getMenuId() %>', 1)">+</button>
																							</div>
																							<% } %>
																				</form>
																			<% } else { %>
																				<button type="button" class="add-to-cart-btn" disabled style="background: rgba(255,255,255,0.06); color: #94a3b8; border: 1px solid rgba(255,255,255,0.15); cursor: not-allowed; opacity: 0.7;">
																					🔒 Ordering Closed (Inactive)
																				</button>
																			<% } %>
																	</div>

																</div>


																<% } } else{ %>

																	<div class="empty-menu">



																		<h3>No Menu Items Available</h3>



																	</div>

																	<% } %>


														</section>

												</main>

												<script>
													function submitMenuQtyChange(itemId, delta) {
														const qtyInput = document.getElementById('qty-' + itemId);
														const actionInput = document.getElementById('action-' + itemId);
														const form = document.getElementById('qty-form-' + itemId);
														if (qtyInput && form) {
															let currentQty = parseInt(qtyInput.value);
															let newQty = currentQty + delta;
															if (newQty <= 0) {
																actionInput.value = 'remove';
															} else {
																qtyInput.value = newQty;
															}
															form.submit();
														}
													}
												</script>

											</body>

											</html>