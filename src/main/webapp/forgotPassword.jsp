<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <script src="<%=request.getContextPath()%>/js/theme.js?v=20261214f"></script>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link rel="icon" type="image/png" href="<%=request.getContextPath()%>/images/favicon.png?v=20261214f">
    <link rel="shortcut icon" href="<%=request.getContextPath()%>/favicon.ico?v=20261214f">
    <link rel="apple-touch-icon" href="<%=request.getContextPath()%>/images/favicon.png?v=20261214f">
    <title>Forgot Password — BiteSpeed</title>
    <link href="https://fonts.googleapis.com/css2?family=Cormorant+Garamond:wght@300;400;600;700&family=Outfit:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="<%=request.getContextPath()%>/css/variables.css">
    <link rel="stylesheet" href="<%=request.getContextPath()%>/css/base.css">
    <link rel="stylesheet" href="<%=request.getContextPath()%>/css/components.css">
    <link rel="stylesheet" href="<%=request.getContextPath()%>/css/layout.css?v=20261214f">
    <link rel="stylesheet" href="<%=request.getContextPath()%>/css/info-card.css?v=20261214c">
    <link rel="stylesheet" href="<%=request.getContextPath()%>/css/style.css?v=20261214f">
</head>
<body>
    <div class="noise"></div>

    <jsp:include page="/WEB-INF/includes/navbar.jsp">
        <jsp:param name="activeNav" value="login" />
    </jsp:include>

    <div class="info-card" style="margin-top: 120px;">
        <h2>Forgot Password</h2>
        <p>Enter your registered operator email on the login page or request an OTP reset token to verify identity.</p>
        <a href="<%=request.getContextPath()%>/login.jsp" class="btn-home">Back to Login</a>
    </div>
</body>
</html>