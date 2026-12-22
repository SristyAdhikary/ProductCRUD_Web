<%@page isErrorPage="true" contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Something Went Wrong</title>
    <style>
        body { font-family: 'Segoe UI', sans-serif; background: #f1f5f9; display: flex; justify-content: center; align-items: center; height: 100vh; margin: 0; }
        .card { background: #fff; padding: 32px; border-radius: 12px; text-align: center; border: 1px solid #e2e8f0; max-width: 420px; box-shadow: 0 4px 12px rgba(0,0,0,0.06); }
        h2 { color: #dc2626; margin: 0 0 8px; }
        p { color: #475569; margin: 0 0 18px; font-size: 0.92rem; }
        a { display: inline-block; padding: 10px 18px; background: #4f46e5; color: #fff; border-radius: 8px; text-decoration: none; font-weight: 600; }
        a:hover { background: #4338ca; }
    </style>
</head>
<body>
    <div class="card">
        <h2>Unexpected Error</h2>
        <p><%= (exception != null) ? exception.getMessage() : "Unable to process your request right now." %></p>
        <a href="index.jsp">Return to Dashboard</a>
    </div>
</body>
</html>
