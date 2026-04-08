package com.java.foodflow.hostel.web;

import com.java.foodflow.hostel.dao.AdminDao;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;
import java.util.Collections;

@WebServlet("/records")
public class RecordsServlet extends HttpServlet {

    private final AdminDao adminDao = new AdminDao();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            request.setAttribute("students", adminDao.fetchStudents());
            request.setAttribute("bookings", adminDao.fetchBookings());
            request.setAttribute("payments", adminDao.fetchPayments());
        } catch (SQLException ex) {
            request.setAttribute("recordsError", "Failed to load records: " + ex.getMessage());
            request.setAttribute("students", Collections.emptyList());
            request.setAttribute("bookings", Collections.emptyList());
            request.setAttribute("payments", Collections.emptyList());
        }

        request.getRequestDispatcher("/records.jsp").forward(request, response);
    }
}

