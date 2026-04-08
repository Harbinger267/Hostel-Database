<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="java.util.Map"%>
<!DOCTYPE html>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
    <title>Current Database Records</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 1.5rem; background: #f4f6f9; color: #1f2937; }
        .shell { max-width: 1100px; margin: 0 auto; }
        .topbar { display: flex; justify-content: space-between; align-items: center; margin-bottom: 1rem; flex-wrap: wrap; gap: 0.6rem; }
        .title { margin: 0; font-size: 1.4rem; }
        .actions a, .actions button {
            border: none;
            border-radius: 8px;
            padding: 0.55rem 0.85rem;
            text-decoration: none;
            color: #fff;
            background: #174ea6;
            cursor: pointer;
            font-size: 0.9rem;
            margin-left: 0.4rem;
        }
        .actions button { background: #374151; }
        .card { background: #fff; padding: 1rem; border-radius: 10px; box-shadow: 0 8px 24px rgba(0,0,0,.06); margin-bottom: 1rem; overflow-x: auto; }
        table { width: 100%; border-collapse: collapse; min-width: 760px; }
        th, td { border-bottom: 1px solid #e5e7eb; padding: 0.55rem; text-align: left; font-size: 0.9rem; }
        th { background: #f9fafb; }
        .empty { color: #6b7280; }
        .error { color: #991b1b; background: #fee2e2; padding: 0.65rem; border-radius: 8px; margin-bottom: 1rem; }
    </style>
</head>
<body>
<%
    List<Map<String, Object>> students = (List<Map<String, Object>>) request.getAttribute("students");
    List<Map<String, Object>> bookings = (List<Map<String, Object>>) request.getAttribute("bookings");
    List<Map<String, Object>> payments = (List<Map<String, Object>>) request.getAttribute("payments");
    String recordsError = (String) request.getAttribute("recordsError");
%>
<div class="shell">
    <div class="topbar">
        <h1 class="title">Current Database Records</h1>
        <div class="actions">
            <a href="<%=request.getContextPath()%>/admin">Back to Admin</a>
            <form action="<%=request.getContextPath()%>/logout" method="post" style="display:inline;">
                <button type="submit">Logout</button>
            </form>
        </div>
    </div>

    <% if (recordsError != null) { %>
    <div class="error"><%= recordsError %></div>
    <% } %>

    <div class="card">
        <h2>Students (Latest 30)</h2>
        <% if (students == null || students.isEmpty()) { %>
            <div class="empty">No student records found.</div>
        <% } else { %>
            <table>
                <thead>
                    <tr>
                        <th>Reg No</th>
                        <th>User ID</th>
                        <th>Name</th>
                        <th>Course</th>
                        <th>Phone</th>
                        <th>Role</th>
                    </tr>
                </thead>
                <tbody>
                <% for (Map<String, Object> row : students) { %>
                    <tr>
                        <td><%= row.get("reg_no") %></td>
                        <td><%= row.get("user_id") %></td>
                        <td><%= row.get("name") %></td>
                        <td><%= row.get("course") %></td>
                        <td><%= row.get("phone") %></td>
                        <td><%= row.get("role_name") %></td>
                    </tr>
                <% } %>
                </tbody>
            </table>
        <% } %>
    </div>

    <div class="card">
        <h2>Bookings (Latest 30)</h2>
        <% if (bookings == null || bookings.isEmpty()) { %>
            <div class="empty">No booking records found.</div>
        <% } else { %>
            <table>
                <thead>
                    <tr>
                        <th>Booking ID</th>
                        <th>Reg No</th>
                        <th>Bed ID</th>
                        <th>Booking Date</th>
                        <th>Check In</th>
                        <th>Check Out</th>
                        <th>Status</th>
                    </tr>
                </thead>
                <tbody>
                <% for (Map<String, Object> row : bookings) { %>
                    <tr>
                        <td><%= row.get("booking_id") %></td>
                        <td><%= row.get("reg_no") %></td>
                        <td><%= row.get("bed_id") %></td>
                        <td><%= row.get("booking_date") %></td>
                        <td><%= row.get("check_in_date") %></td>
                        <td><%= row.get("check_out_date") %></td>
                        <td><%= row.get("status") %></td>
                    </tr>
                <% } %>
                </tbody>
            </table>
        <% } %>
    </div>

    <div class="card">
        <h2>Payments (Latest 30)</h2>
        <% if (payments == null || payments.isEmpty()) { %>
            <div class="empty">No payment records found.</div>
        <% } else { %>
            <table>
                <thead>
                    <tr>
                        <th>Payment ID</th>
                        <th>Booking ID</th>
                        <th>Amount</th>
                        <th>Payment Date</th>
                        <th>Method</th>
                        <th>Status</th>
                    </tr>
                </thead>
                <tbody>
                <% for (Map<String, Object> row : payments) { %>
                    <tr>
                        <td><%= row.get("payment_id") %></td>
                        <td><%= row.get("booking_id") %></td>
                        <td><%= row.get("amount") %></td>
                        <td><%= row.get("payment_date") %></td>
                        <td><%= row.get("payment_method") %></td>
                        <td><%= row.get("payment_status") %></td>
                    </tr>
                <% } %>
                </tbody>
            </table>
        <% } %>
    </div>
</div>
</body>
</html>

