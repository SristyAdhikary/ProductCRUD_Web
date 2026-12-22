<%
    String navAdminName = (String) session.getAttribute("adminName");
    if (navAdminName == null) {
        navAdminName = "Guest";
    }
%>
<style>
    .top-nav {
        background: #312e81;
        color: #ffffff;
        padding: 12px 24px;
        display: flex;
        justify-content: space-between;
        align-items: center;
        font-family: 'Segoe UI', sans-serif;
    }
    .top-nav .brand { font-size: 1.15rem; font-weight: 700; color: #fff; text-decoration: none; }
    .top-nav .nav-links a {
        color: #e0e7ff;
        text-decoration: none;
        margin-left: 12px;
        font-size: 0.85rem;
        padding: 6px 12px;
        border-radius: 999px;
        background: rgba(255,255,255,0.12);
    }
    .top-nav .nav-links a:hover { background: rgba(255,255,255,0.22); }
</style>
<nav class="top-nav">
    <a href="index.jsp" class="brand">Product Inventory System</a>
    <div class="nav-links">
        <span>Admin: <%= navAdminName %></span>
        <a href="orders.jsp">Orders</a>
        <a href="shop.jsp">Storefront</a>
        <a href="logout.jsp">Logout</a>
    </div>
</nav>
