# Product Inventory System (`ProductCRUD_Web`)

Web-based Inventory Management and Order Tracking System built with **Java JSP, JDBC, MySQL, and Apache Tomcat** as an MCA Data Science mini-project.

**Team (Group 3):** Sristy Adhikary, Ananya Mitra, Shruti Karmakar

## Features
- **Admin Authentication:** Session-based login and logout (`login.jsp`, `logout.jsp`).
- **Product CRUD:** Add, edit, update, delete, and quick stock adjustment (`+`/`-`) with client-side JS validation and SQL-injection-safe sorting.
- **Analytics Dashboard:** Live KPI cards (total products, stock units, valuation, low stock), Chart.js category doughnut chart, instant search, category filter pills, pagination, and CSV export (`index.jsp`, `exportCSV.jsp`).
- **Customer Storefront & Order History:** Browse products and place orders (`shop.jsp`, `placeOrder.jsp`), plus an admin order report powered by an `INNER JOIN` on `ORDERS` and `PRODUCT` with print/PDF support (`orders.jsp`).
- **Modular Layout & Error Handling:** Reusable `header.jsp` / `footer.jsp` includes and custom `404.jsp` / `error.jsp` pages mapped in `WEB-INF/web.xml`.

## Tech Stack
- **Backend:** Java, JSP, JDBC (`mysql-connector-java`)
- **Database:** MySQL (`inventory_db` — 3 normalized tables: `PRODUCT`, `ADMIN`, `ORDERS`)
- **Server & IDE:** Apache Tomcat, Apache NetBeans
- **Frontend:** HTML, CSS, JavaScript, Chart.js

## Project Structure
```text
ProductCRUD_Web/
├── database/
│   └── schema.sql
├── src/
│   └── java/com/db/DBConnection.java
├── web/
│   ├── META-INF/
│   │   ├── MANIFEST.MF
│   │   └── context.xml
│   ├── WEB-INF/
│   │   ├── lib/
│   │   └── web.xml
│   ├── 404.jsp
│   ├── addProduct.jsp
│   ├── adjustStock.jsp
│   ├── deleteProduct.jsp
│   ├── editProduct.jsp
│   ├── error.jsp
│   ├── exportCSV.jsp
│   ├── footer.jsp
│   ├── header.jsp
│   ├── index.jsp
│   ├── login.jsp
│   ├── logout.jsp
│   ├── orders.jsp
│   ├── placeOrder.jsp
│   ├── shop.jsp
│   └── updateProduct.jsp
├── .gitignore
└── README.md
