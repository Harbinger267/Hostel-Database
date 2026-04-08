package com.java.foodflow.hostel.web;

import com.java.foodflow.hostel.dao.AuthDao;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.SQLException;
import java.util.Optional;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    private final AuthDao authDao = new AuthDao();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session != null && session.getAttribute("role") != null) {
            response.sendRedirect(request.getContextPath() + "/admin");
            return;
        }
        request.getRequestDispatcher("/login.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String userId = value(request, "userId");
        String password = value(request, "password");

        if (userId.isEmpty() || password.isEmpty()) {
            request.setAttribute("error", "Enter both user ID and password.");
            request.getRequestDispatcher("/login.jsp").forward(request, response);
            return;
        }

        try {
            Optional<String> role = authDao.authenticate(userId, password);
            if (role.isPresent()) {
                String roleName = role.get();
                if ("ADMIN".equals(roleName) || "CUSTODIAN".equals(roleName)) {
                    HttpSession session = request.getSession(true);
                    session.setAttribute("userId", userId);
                    session.setAttribute("role", roleName);
                    response.sendRedirect(request.getContextPath() + "/admin");
                    return;
                }
                request.setAttribute("error", "Access denied. Only admin/custodian can manage data.");
            } else {
                request.setAttribute("error", "Invalid credentials.");
            }
        } catch (SQLException ex) {
            request.setAttribute("error", "Database error during login: " + ex.getMessage());
        }

        request.getRequestDispatcher("/login.jsp").forward(request, response);
    }

    private String value(HttpServletRequest request, String key) {
        String value = request.getParameter(key);
        return value == null ? "" : value.trim();
    }
}

