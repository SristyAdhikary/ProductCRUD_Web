<%@page import="java.sql.*"%>
<%@page import="java.util.*"%>
<%@page import="com.db.DBConnection"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    if (session.getAttribute("adminUser") == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    // 1. Whitelisted Sorting Parameters (SQL-injection safe)
    String sortParam = request.getParameter("sort");
    String dirParam = request.getParameter("dir");

    String sortKey = "id";
    String orderByCol = "PROD_ID";
    if ("name".equalsIgnoreCase(sortParam)) {
        sortKey = "name";
        orderByCol = "PROD_NAME";
    } else if ("category".equalsIgnoreCase(sortParam)) {
        sortKey = "category";
        orderByCol = "CATEGORY";
    } else if ("stock".equalsIgnoreCase(sortParam)) {
        sortKey = "stock";
        orderByCol = "STOCK_COUNT";
    } else if ("price".equalsIgnoreCase(sortParam)) {
        sortKey = "price";
        orderByCol = "UNIT_PRICE";
    }

    String orderDir = "DESC".equalsIgnoreCase(dirParam) ? "DESC" : "ASC";

    // 2. Pagination Parameters
    int pageSize = 10;
    int currentPage = 1;
    try {
        if (request.getParameter("page") != null) {
            currentPage = Math.max(1, Integer.parseInt(request.getParameter("page")));
        }
    } catch (NumberFormatException ignored) {
        currentPage = 1;
    }

    // Summary metrics & Chart.js data variables
    int totalProducts = 0;
    int totalStockUnits = 0;
    double totalInventoryValue = 0.0;
    int lowStockCount = 0;
    List<String> categories = new ArrayList<>();
    List<Integer> categoryStockTotals = new ArrayList<>();

    try (Connection con = DBConnection.getConnection()) {
        // Feature 5: Live Valuation & Low-Stock KPI Cards query
        String summarySql = "SELECT COUNT(*) AS total_products, "
                          + "COALESCE(SUM(STOCK_COUNT), 0) AS total_stock, "
                          + "COALESCE(SUM(STOCK_COUNT * UNIT_PRICE), 0) AS total_value, "
                          + "COALESCE(SUM(CASE WHEN STOCK_COUNT < 10 THEN 1 ELSE 0 END), 0) AS low_stock "
                          + "FROM PRODUCT";
        try (Statement st = con.createStatement();
             ResultSet rsSum = st.executeQuery(summarySql)) {
            if (rsSum.next()) {
                totalProducts = rsSum.getInt("total_products");
                totalStockUnits = rsSum.getInt("total_stock");
                totalInventoryValue = rsSum.getDouble("total_value");
                lowStockCount = rsSum.getInt("low_stock");
            }
        }

        // Fetch category names + stock distribution for Filter Pills and Chart.js
        String catSql = "SELECT CATEGORY, COALESCE(SUM(STOCK_COUNT), 0) AS cat_stock "
                      + "FROM PRODUCT WHERE CATEGORY IS NOT NULL AND CATEGORY <> '' "
                      + "GROUP BY CATEGORY ORDER BY CATEGORY ASC";
        try (Statement stCat = con.createStatement();
             ResultSet rsCat = stCat.executeQuery(catSql)) {
            while (rsCat.next()) {
                categories.add(rsCat.getString("CATEGORY"));
                categoryStockTotals.add(rsCat.getInt("cat_stock"));
            }
        }
    } catch (Exception e) {
        // Handled cleanly in the table body if connection fails
    }

    int totalPages = Math.max(1, (int) Math.ceil((double) totalProducts / pageSize));
    if (currentPage > totalPages) {
        currentPage = totalPages;
    }
    int offset = (currentPage - 1) * pageSize;

    // Build JS array strings for Chart.js
    StringBuilder jsLabels = new StringBuilder("[");
    StringBuilder jsData = new StringBuilder("[");
    for (int i = 0; i < categories.size(); i++) {
        String safeCat = categories.get(i).replace("\\", "\\\\").replace("'", "\\'");
        jsLabels.append("'").append(safeCat).append("'");
        jsData.append(categoryStockTotals.get(i));
        if (i < categories.size() - 1) {
            jsLabels.append(", ");
            jsData.append(", ");
        }
    }
    jsLabels.append("]");
    jsData.append("]");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Product Inventory Dashboard</title>
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <style>
        :root {
            --primary: #4f46e5;
            --primary-hover: #4338ca;
            --bg: #f1f5f9;
            --card: #ffffff;
            --text: #1e293b;
            --muted: #64748b;
            --border: #e2e8f0;
            --danger: #ef4444;
            --danger-bg: #fef2f2;
            --edit: #2563eb;
            --edit-bg: #eff6ff;
        }
        * { box-sizing: border-box; margin: 0; padding: 0; }
        body {
            font-family: 'Segoe UI', system-ui, -apple-system, sans-serif;
            background-color: var(--bg);
            color: var(--text);
            line-height: 1.5;
        }

        /* Feature 5: Summary KPI Strip */
        .summary-wrapper {
            max-width: 1200px;
            margin: 28px auto 0;
            padding: 0 20px;
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 20px;
        }
        @media (max-width: 960px) {
            .summary-wrapper { grid-template-columns: repeat(2, 1fr); }
        }
        @media (max-width: 520px) {
            .summary-wrapper { grid-template-columns: 1fr; }
        }
        .stat-card {
            background: var(--card);
            border-radius: 12px;
            padding: 18px 22px;
            border: 1px solid var(--border);
            box-shadow: 0 2px 4px rgba(0,0,0,0.03);
            border-left: 4px solid var(--primary);
        }
        .stat-card.green { border-left-color: #16a34a; }
        .stat-card.amber { border-left-color: #d97706; }
        .stat-card.red { border-left-color: #dc2626; }
        .stat-label {
            font-size: 0.78rem;
            text-transform: uppercase;
            letter-spacing: 0.05em;
            color: var(--muted);
            font-weight: 600;
        }
        .stat-value {
            font-size: 1.55rem;
            font-weight: 700;
            color: #0f172a;
            margin-top: 4px;
        }

        /* Main Layout */
        .container {
            max-width: 1200px;
            margin: 24px auto 40px;
            padding: 0 20px;
            display: grid;
            grid-template-columns: 350px 1fr;
            gap: 28px;
            align-items: start;
        }
        @media (max-width: 860px) {
            .container { grid-template-columns: 1fr; }
        }
        .sidebar-stack {
            display: flex;
            flex-direction: column;
            gap: 24px;
        }
        .card {
            background: var(--card);
            border-radius: 12px;
            padding: 24px;
            box-shadow: 0 4px 6px -1px rgba(0,0,0,0.05), 0 2px 4px -2px rgba(0,0,0,0.05);
            border: 1px solid var(--border);
        }
        .card h2 {
            font-size: 1.1rem;
            font-weight: 600;
            margin-bottom: 18px;
            padding-bottom: 12px;
            border-bottom: 1px solid var(--border);
            color: #0f172a;
        }
        .card-header-flex {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 18px;
            padding-bottom: 12px;
            border-bottom: 1px solid var(--border);
        }
        .card-header-flex h2 {
            margin-bottom: 0;
            padding-bottom: 0;
            border-bottom: none;
        }

        /* Feature 4: CSV Export Button */
        .btn-export {
            background-color: #16a34a;
            color: #ffffff;
            padding: 7px 14px;
            border-radius: 8px;
            font-size: 0.84rem;
            font-weight: 600;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 6px;
            transition: background-color 0.2s;
        }
        .btn-export:hover { background-color: #15803d; }

        .form-group { margin-bottom: 15px; }
        label {
            display: block;
            font-size: 0.85rem;
            font-weight: 600;
            color: #334155;
            margin-bottom: 6px;
        }
        input[type="text"], input[type="number"] {
            width: 100%;
            padding: 10px 12px;
            border: 1px solid #cbd5e1;
            border-radius: 8px;
            font-size: 0.95rem;
            background-color: #fff;
            transition: border-color 0.2s, box-shadow 0.2s;
        }
        input:focus {
            outline: none;
            border-color: var(--primary);
            box-shadow: 0 0 0 3px rgba(79, 70, 229, 0.15);
        }
        .btn-submit {
            width: 100%;
            background-color: var(--primary);
            color: white;
            padding: 11px;
            border: none;
            border-radius: 8px;
            font-size: 0.95rem;
            font-weight: 600;
            cursor: pointer;
            margin-top: 6px;
            transition: background-color 0.2s;
        }
        .btn-submit:hover { background-color: var(--primary-hover); }

        /* Chart Container */
        .chart-box {
            position: relative;
            height: 240px;
            width: 100%;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        /* Feature 6: Instant Search & Category Filter Pills */
        .live-filter-section {
            margin-bottom: 18px;
            display: flex;
            flex-direction: column;
            gap: 12px;
        }
        .search-input-wrap {
            position: relative;
        }
        .search-input-wrap input {
            padding: 9px 14px;
            font-size: 0.92rem;
        }
        .pill-group {
            display: flex;
            flex-wrap: wrap;
            gap: 8px;
        }
        .filter-pill {
            padding: 5px 14px;
            border-radius: 999px;
            font-size: 0.82rem;
            font-weight: 600;
            border: 1px solid #cbd5e1;
            background-color: #f8fafc;
            color: #475569;
            cursor: pointer;
            transition: all 0.15s ease;
        }
        .filter-pill:hover {
            background-color: #e2e8f0;
            color: #1e293b;
        }
        .filter-pill.active {
            background-color: var(--primary);
            border-color: var(--primary);
            color: #ffffff;
        }

        /* Table, Sortable Headers & Quick Stock Adjuster */
        .table-wrapper { overflow-x: auto; }
        table { width: 100%; border-collapse: collapse; text-align: left; }
        th {
            background-color: #f8fafc;
            color: var(--muted);
            font-size: 0.78rem;
            text-transform: uppercase;
            letter-spacing: 0.05em;
            padding: 12px 14px;
            border-bottom: 2px solid var(--border);
        }
        .sort-link {
            color: inherit;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 4px;
        }
        .sort-link:hover { color: var(--primary); }
        td {
            padding: 14px;
            border-bottom: 1px solid var(--border);
            font-size: 0.92rem;
        }
        tr:hover { background-color: #f8fafc; }
        .badge-cat {
            background: #e0e7ff;
            color: #3730a3;
            padding: 3px 10px;
            border-radius: 999px;
            font-size: 0.8rem;
            font-weight: 600;
        }
        .stock-control {
            display: inline-flex;
            align-items: center;
            gap: 8px;
        }
        .btn-qty {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            width: 24px;
            height: 24px;
            border-radius: 6px;
            background: #f1f5f9;
            border: 1px solid #cbd5e1;
            color: #334155;
            font-weight: 700;
            text-decoration: none;
            font-size: 0.9rem;
            line-height: 1;
            transition: background-color 0.15s, border-color 0.15s;
        }
        .btn-qty:hover {
            background: #e2e8f0;
            border-color: #94a3b8;
        }
        .btn-qty.disabled {
            opacity: 0.4;
            pointer-events: none;
        }
        .stock-ok { color: #15803d; font-weight: 600; min-width: 68px; text-align: center; }
        .stock-low { color: #b91c1c; font-weight: 600; min-width: 68px; text-align: center; }
        .actions { display: flex; gap: 8px; }
        .btn-action {
            padding: 5px 12px;
            border-radius: 6px;
            font-size: 0.82rem;
            font-weight: 600;
            text-decoration: none;
            transition: opacity 0.2s;
        }
        .btn-edit { background: var(--edit-bg); color: var(--edit); }
        .btn-del { background: var(--danger-bg); color: var(--danger); }
        .btn-action:hover { opacity: 0.8; }

        .table-footer {
            margin-top: 14px;
            padding-top: 12px;
            border-top: 1px solid var(--border);
            display: flex;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 10px;
            font-size: 0.85rem;
            color: var(--muted);
            font-weight: 600;
        }
        .pagination-bar {
            margin-top: 14px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 10px;
            font-size: 0.85rem;
        }
        .page-btns { display: flex; gap: 6px; align-items: center; flex-wrap: wrap; }
        .page-btn {
            padding: 5px 11px;
            border-radius: 6px;
            border: 1px solid #cbd5e1;
            background: #fff;
            color: #334155;
            text-decoration: none;
            font-weight: 600;
        }
        .page-btn:hover { background: #f1f5f9; }
        .page-btn.active {
            background: var(--primary);
            border-color: var(--primary);
            color: #fff;
        }
        .page-btn.disabled {
            opacity: 0.45;
            pointer-events: none;
        }
    </style>
</head>
<body>

    <%@ include file="header.jsp" %>

    <!-- Feature 5: Live Valuation & Low-Stock KPI Cards -->
    <div class="summary-wrapper">
        <div class="stat-card">
            <div class="stat-label">Total Products</div>
            <div class="stat-value"><%= totalProducts %></div>
        </div>
        <div class="stat-card green">
            <div class="stat-label">Total Stock Units</div>
            <div class="stat-value"><%= totalStockUnits %></div>
        </div>
        <div class="stat-card amber">
            <div class="stat-label">Inventory Valuation</div>
            <div class="stat-value">₹<%= String.format("%,.2f", totalInventoryValue) %></div>
        </div>
        <div class="stat-card red">
            <div class="stat-label">Critical Low Stock (&lt; 10)</div>
            <div class="stat-value"><%= lowStockCount %></div>
        </div>
    </div>

    <div class="container">
        <!-- Left Column: Add Product Form + Category Doughnut Chart -->
        <div class="sidebar-stack">
            <div class="card">
                <h2>+ Add New Product</h2>
                <form action="addProduct.jsp" method="post" onsubmit="return validateProductForm(this);">
                    <div class="form-group">
                        <label>Product Name</label>
                        <input type="text" name="prod_name" placeholder="e.g. Wireless Keyboard" required>
                    </div>

                    <div class="form-group">
                        <label>Category</label>
                        <input type="text" name="category" placeholder="e.g. Electronics" required>
                    </div>

                    <div class="form-group">
                        <label>Stock Count</label>
                        <input type="number" name="stock_count" min="0" placeholder="0" required>
                    </div>

                    <div class="form-group">
                        <label>Unit Price (₹)</label>
                        <input type="number" step="0.01" name="unit_price" min="0" placeholder="0.00" required>
                    </div>

                    <button type="submit" class="btn-submit">Save Product</button>
                </form>
            </div>

            <!-- Category Doughnut Chart Card -->
            <div class="card">
                <h2>Stock by Category</h2>
                <div class="chart-box">
                    <% if (categories.isEmpty()) { %>
                        <p style="color:#64748b; font-size:0.9rem; text-align:center;">Add products to view category distribution.</p>
                    <% } else { %>
                        <canvas id="categoryChart"></canvas>
                    <% } %>
                </div>
            </div>
        </div>

        <!-- Right Card: Product Table + CSV Export + Real-Time Filter Pills + Sort & Pagination -->
        <div class="card">
            <div class="card-header-flex">
                <h2>Product Catalog</h2>
                <!-- Feature 4: One-Click CSV/Excel Report Export -->
                <a href="exportCSV.jsp" class="btn-export" title="Download full inventory as CSV">&#8681; Export CSV</a>
            </div>

            <!-- Feature 6: Instant Client-Side Search & Clickable Category Pills -->
            <div class="live-filter-section">
                <div class="search-input-wrap">
                    <input type="text" id="liveSearchInput" placeholder="Type to search current page products or categories..." onkeyup="applyLiveFilters()">
                </div>
                <div class="pill-group" id="categoryPills">
                    <button type="button" class="filter-pill active" data-category="all" onclick="selectCategoryPill(this)">All (<%= totalProducts %>)</button>
                    <%
                        for (String cat : categories) {
                    %>
                        <button type="button" class="filter-pill" data-category="<%= cat.toLowerCase() %>" onclick="selectCategoryPill(this)"><%= cat %></button>
                    <%
                        }
                    %>
                </div>
            </div>

            <div class="table-wrapper">
                <table id="productTable">
                    <thead>
                        <tr>
                            <%
                                String[][] cols = {
                                    {"id", "ID"},
                                    {"name", "Product Name"},
                                    {"category", "Category"},
                                    {"stock", "Stock"},
                                    {"price", "Unit Price"}
                                };
                                for (String[] c : cols) {
                                    String key = c[0];
                                    String label = c[1];
                                    String nextDir = (key.equals(sortKey) && "ASC".equals(orderDir)) ? "DESC" : "ASC";
                                    String arrow = key.equals(sortKey) ? ("ASC".equals(orderDir) ? " &#9650;" : " &#9660;") : "";
                            %>
                            <th>
                                <a class="sort-link" href="index.jsp?sort=<%= key %>&dir=<%= nextDir %>&page=<%= currentPage %>">
                                    <%= label %><%= arrow %>
                                </a>
                            </th>
                            <%
                                }
                            %>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                    <%
                        int rowCount = 0;
                        int pageStockSum = 0;
                        String pageSql = "SELECT * FROM PRODUCT ORDER BY " + orderByCol + " " + orderDir + " LIMIT ? OFFSET ?";

                        try (Connection con = DBConnection.getConnection();
                             PreparedStatement ps = con.prepareStatement(pageSql)) {

                            ps.setInt(1, pageSize);
                            ps.setInt(2, offset);

                            try (ResultSet rs = ps.executeQuery()) {
                                while (rs.next()) {
                                    rowCount++;
                                    int id = rs.getInt("PROD_ID");
                                    String prodName = rs.getString("PROD_NAME");
                                    String category = rs.getString("CATEGORY");
                                    int stock = rs.getInt("STOCK_COUNT");
                                    pageStockSum += stock;
                    %>
                        <tr class="product-row"
                            data-name="<%= prodName.toLowerCase() %>"
                            data-category="<%= (category != null) ? category.toLowerCase() : "" %>"
                            data-stock="<%= stock %>">
                            <td><strong>#<%= id %></strong></td>
                            <td><%= prodName %></td>
                            <td><span class="badge-cat"><%= category %></span></td>
                            <td>
                                <div class="stock-control">
                                    <a class="btn-qty <%= (stock <= 0) ? "disabled" : "" %>"
                                       href="adjustStock.jsp?id=<%= id %>&delta=-1"
                                       title="Decrease stock by 1">&minus;</a>
                                    <span class="<%= (stock < 10) ? "stock-low" : "stock-ok" %>">
                                        <%= stock %> units
                                    </span>
                                    <a class="btn-qty"
                                       href="adjustStock.jsp?id=<%= id %>&delta=1"
                                       title="Increase stock by 1">+</a>
                                </div>
                            </td>
                            <td>₹<%= String.format("%.2f", rs.getDouble("UNIT_PRICE")) %></td>
                            <td>
                                <div class="actions">
                                    <a class="btn-action btn-edit" href="editProduct.jsp?id=<%= id %>">Edit</a>
                                    <a class="btn-action btn-del" href="deleteProduct.jsp?id=<%= id %>" onclick="return confirm('Are you sure you want to delete this product?');">Delete</a>
                                </div>
                            </td>
                        </tr>
                    <%
                                }
                            }
                    %>
                        <tr id="emptyFilterRow" style="<%= (rowCount == 0) ? "" : "display:none;" %>">
                            <td colspan="6" style="text-align:center; color:#64748b; padding:24px;">
                                <%= (totalProducts == 0) ? "No products found. Add your first product using the form!" : "No products match your search or category filter on this page." %>
                            </td>
                        </tr>
                    <%
                        } catch (Exception e) {
                            out.println("<tr><td colspan='6' style='color:red;'>Error: " + e.getMessage() + "</td></tr>");
                        }
                    %>
                    </tbody>
                </table>
            </div>

            <!-- Live Dynamic Footer -->
            <div class="table-footer">
                <span id="visibleCountLabel">Showing <%= rowCount %> of <%= totalProducts %> total products (Page <%= currentPage %> of <%= totalPages %>)</span>
                <span id="visibleStockLabel">Visible Stock Total: <%= pageStockSum %> units</span>
            </div>

            <!-- Pagination Controls -->
            <div class="pagination-bar">
                <span>Sorted by: <strong><%= orderByCol %> (<%= orderDir %>)</strong></span>
                <div class="page-btns">
                    <a class="page-btn <%= (currentPage <= 1) ? "disabled" : "" %>"
                       href="index.jsp?sort=<%= sortKey %>&dir=<%= orderDir %>&page=<%= currentPage - 1 %>">&laquo; Prev</a>
                    <% for (int p = 1; p <= totalPages; p++) { %>
                        <a class="page-btn <%= (p == currentPage) ? "active" : "" %>"
                           href="index.jsp?sort=<%= sortKey %>&dir=<%= orderDir %>&page=<%= p %>"><%= p %></a>
                    <% } %>
                    <a class="page-btn <%= (currentPage >= totalPages) ? "disabled" : "" %>"
                       href="index.jsp?sort=<%= sortKey %>&dir=<%= orderDir %>&page=<%= currentPage + 1 %>">Next &raquo;</a>
                </div>
            </div>
        </div>
    </div>

    <%@ include file="footer.jsp" %>

    <!-- Client-Side Form Validation Script -->
    <script>
        function validateProductForm(form) {
            const name = form.prod_name.value.trim();
            const category = form.category.value.trim();
            const stock = Number(form.stock_count.value);
            const price = Number(form.unit_price.value);

            if (name.length < 2) {
                alert("Product Name must be at least 2 characters.");
                form.prod_name.focus();
                return false;
            }
            if (category.length < 2) {
                alert("Category must be at least 2 characters.");
                form.category.focus();
                return false;
            }
            if (!Number.isInteger(stock) || stock < 0) {
                alert("Stock Count must be a whole number (0 or more).");
                form.stock_count.focus();
                return false;
            }
            if (isNaN(price) || price <= 0) {
                alert("Unit Price must be greater than 0.");
                form.unit_price.focus();
                return false;
            }
            return true;
        }
    </script>

    <!-- Feature 6: Client-Side Instant Search & Pill Filter Script -->
    <script>
        let activeCategory = 'all';
        const totalDbProducts = <%= totalProducts %>;
        const currentPageNum = <%= currentPage %>;
        const totalPagesNum = <%= totalPages %>;

        function selectCategoryPill(pillBtn) {
            document.querySelectorAll('.filter-pill').forEach(btn => btn.classList.remove('active'));
            pillBtn.classList.add('active');
            activeCategory = pillBtn.getAttribute('data-category');
            applyLiveFilters();
        }

        function applyLiveFilters() {
            const query = document.getElementById('liveSearchInput').value.trim().toLowerCase();
            const rows = document.querySelectorAll('.product-row');
            const emptyRow = document.getElementById('emptyFilterRow');

            let visibleRows = 0;
            let visibleStock = 0;

            rows.forEach(row => {
                const name = row.getAttribute('data-name') || '';
                const category = row.getAttribute('data-category') || '';
                const stock = parseInt(row.getAttribute('data-stock'), 10) || 0;

                const matchesSearch = !query || name.includes(query) || category.includes(query);
                const matchesCategory = (activeCategory === 'all') || (category === activeCategory);

                if (matchesSearch && matchesCategory) {
                    row.style.display = '';
                    visibleRows++;
                    visibleStock += stock;
                } else {
                    row.style.display = 'none';
                }
            });

            if (emptyRow && rows.length > 0) {
                emptyRow.style.display = (visibleRows === 0) ? '' : 'none';
            }

            document.getElementById('visibleCountLabel').textContent =
                'Showing ' + visibleRows + ' of ' + totalDbProducts + ' total products (Page ' + currentPageNum + ' of ' + totalPagesNum + ')';
            document.getElementById('visibleStockLabel').textContent =
                'Visible Stock Total: ' + visibleStock + ' units';
        }
    </script>

    <!-- Feature 2: Category Doughnut Chart Script -->
    <% if (!categories.isEmpty()) { %>
    <script>
        const ctx = document.getElementById('categoryChart').getContext('2d');
        new Chart(ctx, {
            type: 'doughnut',
            data: {
                labels: <%= jsLabels.toString() %>,
                datasets: [{
                    data: <%= jsData.toString() %>,
                    backgroundColor: [
                        '#4f46e5', '#16a34a', '#d97706', '#dc2626',
                        '#0284c7', '#9333ea', '#0d9488', '#ea580c'
                    ],
                    borderWidth: 2,
                    borderColor: '#ffffff'
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                cutout: '62%',
                plugins: {
                    legend: {
                        position: 'bottom',
                        labels: {
                            boxWidth: 12,
                            padding: 14,
                            font: { size: 12 }
                        }
                    }
                }
            }
        });
    </script>
    <% } %>

</body>
</html>
