<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
    <title>Hostel Admin Login</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 2rem; background: #f4f6f9; }
        .card { max-width: 420px; margin: 4rem auto; padding: 1.5rem; background: #fff; border-radius: 10px; box-shadow: 0 8px 24px rgba(0,0,0,.08); }
        h1 { margin-top: 0; font-size: 1.4rem; }
        label { display: block; margin: 0.6rem 0 0.2rem; font-weight: 600; }
        input { width: 100%; padding: 0.55rem; border: 1px solid #d2d8e0; border-radius: 6px; }
        button { margin-top: 1rem; width: 100%; padding: 0.65rem; background: #174ea6; color: #fff; border: none; border-radius: 6px; cursor: pointer; }
        .error { color: #b91c1c; background: #fee2e2; border-radius: 6px; padding: 0.6rem; margin-bottom: 0.8rem; }
        .hint { font-size: 0.9rem; color: #555; margin-top: 0.8rem; }
    </style>
</head>
<body>
<div class="card">
    <h1>Hostel Admin Login</h1>
    <%
        String error = (String) request.getAttribute("error");
        if (error != null) {
    %>
    <div class="error"><%= error %></div>
    <% } %>

    <form action="<%=request.getContextPath()%>/login" method="post">
        <label for="userId">User ID (numeric)</label>
        <input id="userId" name="userId" type="number" required>

        <label for="password">Password</label>
        <input id="password" name="password" type="password" required>

        <button type="submit">Sign In</button>
    </form>
    <div class="hint">Only <b>ADMIN</b> and <b>CUSTODIAN</b> roles can access management actions.</div>
</div>
</body>
</html>
