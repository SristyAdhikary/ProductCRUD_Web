<%@page isErrorPage="true" contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>404 - Page Not Found</title>
    <style>
        body { font-family: 'Segoe UI', sans-serif; background: #f1f5f9; display: flex; justify-content: center; align-items: center; height: 100vh; margin: 0; }
        .card { background: #fff; padding: 32px; border-radius: 12px; text-align: center; border: 1px solid #e2e8f0; max-width: 380px; box-shadow: 0 4px 12px rgba(0,0,0,0.06); }
        h1 { color: #4f46e5; font-size: 3rem; margin: 0 0 8px; }
        p { color: #475569; margin: 0 0 18px; }
        a { display: inline-block; padding: 10px 18px; background: #4f46e5; color: #fff; border-radius: 8px; text-decoration: none; font-weight: 600; }
        a:hover { background: #4338ca; }
    </style>
</head>
<body>
    <div class="card">
        <h1>404</h1>
        <p>The page you requested does not exist.</p>
        <a href="index.jsp">Back to Dashboard</a>
    </div>
</body>
</html>
