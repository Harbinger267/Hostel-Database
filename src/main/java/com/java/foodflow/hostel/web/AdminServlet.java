package com.java.foodflow.hostel.web;

import com.java.foodflow.hostel.dao.AdminDao;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.SQLException;
import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import java.util.Set;
import java.util.regex.Pattern;

@WebServlet("/admin")
public class AdminServlet extends HttpServlet {

    private final AdminDao adminDao = new AdminDao();
    private static final Pattern NAME_PATTERN = Pattern.compile("^[A-Za-z][A-Za-z\\s'\\-]{1,98}$");
    private static final Pattern PHONE_PATTERN = Pattern.compile("^\\+?[0-9]{7,15}$");
    private static final Pattern REG_NO_PATTERN = Pattern.compile("^[A-Za-z0-9/\\-]{4,25}$");
    private static final Pattern ACADEMIC_YEAR_PATTERN = Pattern.compile("^\\d{4}/\\d{4}$");
    private static final Set<String> BOOKING_STATUSES = Set.of("PENDING", "CONFIRMED", "CANCELLED", "COMPLETED");
    private static final Set<String> PAYMENT_METHODS = Set.of("MOBILE_MONEY", "BANK", "CARD", "CASH");
    private static final Set<String> PAYMENT_STATUSES = Set.of("PENDING", "PARTIAL", "PAID", "FAILED");
    private static final Set<String> GENDERS = Set.of("M", "F", "MALE", "FEMALE", "OTHER");

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        Object flash = session.getAttribute("flash");
        if (flash != null) {
            request.setAttribute("flash", flash.toString());
            session.removeAttribute("flash");
        }
        request.getRequestDispatcher("/admin.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = value(request, "action");
        HttpSession session = request.getSession();

        try {
            if ("addStudent".equals(action)) {
                handleAddStudent(request);
                session.setAttribute("flash", "Student added successfully.");
            } else if ("addBooking".equals(action)) {
                handleAddBooking(request);
                session.setAttribute("flash", "Booking added successfully.");
            } else if ("updateBookingStatus".equals(action)) {
                handleUpdateBookingStatus(request);
                session.setAttribute("flash", "Booking status updated successfully.");
            } else if ("updatePaymentDetails".equals(action)) {
                handleUpdatePaymentDetails(request);
                session.setAttribute("flash", "Payment details updated successfully.");
            } else if ("deletePayment".equals(action)) {
                handleDeletePayment(request);
                session.setAttribute("flash", "Payment deleted successfully.");
            } else {
                session.setAttribute("flash", "Unknown action.");
            }
        } catch (IllegalArgumentException ex) {
            session.setAttribute("flash", "Input error: " + ex.getMessage());
        } catch (SQLException ex) {
            session.setAttribute("flash", "Database error: " + ex.getMessage());
        }

        response.sendRedirect(request.getContextPath() + "/admin");
    }

    private void handleAddStudent(HttpServletRequest request) throws SQLException {
        String fullName = validateName(required(request, "fullName"));
        LocalDate dateOfBirth = parsePastOrPresentDate(required(request, "dateOfBirth"), "Date of birth");
        String gender = validateGender(required(request, "gender"));
        String phone = validatePhone(required(request, "phone"));
        String regNo = validateRegNo(required(request, "regNo"));
        String course = validateNonNumericText(required(request, "course"), "Course");
        String password = validatePassword(required(request, "studentPassword"));

        adminDao.addStudent(fullName, dateOfBirth, gender, phone, regNo, course, password);
    }

    private void handleAddBooking(HttpServletRequest request) throws SQLException {
        String regNo = validateRegNo(required(request, "bookingRegNo"));
        int bedId = parsePositiveInt(required(request, "bedId"), "Bed ID");
        LocalDate bookingDate = parsePastOrPresentDate(required(request, "bookingDate"), "Booking date");
        String semester = validateFreeText(required(request, "semester"), "Semester", 30);
        String academicYear = validateAcademicYear(required(request, "academicYear"));
        LocalDate checkInDate = parsePastOrPresentDate(required(request, "checkInDate"), "Check-in date");
        LocalDate checkOutDate = parsePastOrPresentDate(required(request, "checkOutDate"), "Check-out date");
        String status = validateBookingStatus(required(request, "bookingStatus"));

        if (checkInDate.isBefore(bookingDate)) {
            throw new IllegalArgumentException("Check-in date cannot be before booking date.");
        }
        if (checkOutDate.isBefore(checkInDate)) {
            throw new IllegalArgumentException("Check-out date cannot be before check-in date.");
        }

        adminDao.addBooking(regNo, bedId, bookingDate, semester, academicYear, checkInDate, checkOutDate, status);
    }

    private void handleUpdateBookingStatus(HttpServletRequest request) throws SQLException {
        int bookingId = parsePositiveInt(required(request, "updateBookingId"), "Booking ID");
        String status = validateBookingStatus(required(request, "updateStatus"));
        adminDao.updateBookingStatus(bookingId, status);
    }

    private void handleDeletePayment(HttpServletRequest request) throws SQLException {
        int paymentId = parsePositiveInt(required(request, "deletePaymentId"), "Payment ID");
        adminDao.deletePayment(paymentId);
    }

    private void handleUpdatePaymentDetails(HttpServletRequest request) throws SQLException {
        int paymentId = parsePositiveInt(required(request, "updatePaymentId"), "Payment ID");
        String paymentMethod = validateAllowedValue(required(request, "paymentMethod"), "Payment method", PAYMENT_METHODS);
        String paymentStatus = validateAllowedValue(required(request, "paymentStatus"), "Payment status", PAYMENT_STATUSES);
        adminDao.updatePaymentDetails(paymentId, paymentMethod, paymentStatus);
    }

    private String value(HttpServletRequest request, String key) {
        String raw = request.getParameter(key);
        return raw == null ? "" : raw.trim();
    }

    private String required(HttpServletRequest request, String key) {
        String value = value(request, key);
        if (value.isEmpty()) {
            throw new IllegalArgumentException("Missing field: " + key);
        }
        return value;
    }

    private String validateName(String name) {
        if (!NAME_PATTERN.matcher(name).matches()) {
            throw new IllegalArgumentException("Name should contain letters only (spaces, apostrophes, hyphens allowed).");
        }
        return name;
    }

    private String validatePhone(String phone) {
        if (!PHONE_PATTERN.matcher(phone).matches()) {
            throw new IllegalArgumentException("Phone must be 7-15 digits and may start with +.");
        }
        return phone;
    }

    private String validateRegNo(String regNo) {
        if (!REG_NO_PATTERN.matcher(regNo).matches()) {
            throw new IllegalArgumentException("Registration number format is invalid.");
        }
        return regNo;
    }

    private String validateGender(String gender) {
        String normalized = gender.trim().toUpperCase();
        if (!GENDERS.contains(normalized)) {
            throw new IllegalArgumentException("Gender must be one of: M, F, MALE, FEMALE, OTHER.");
        }
        return normalized;
    }

    private String validateBookingStatus(String status) {
        String normalized = status.trim().toUpperCase();
        if (!BOOKING_STATUSES.contains(normalized)) {
            throw new IllegalArgumentException("Invalid booking status.");
        }
        return normalized;
    }

    private String validateAllowedValue(String value, String fieldName, Set<String> allowedValues) {
        String normalized = value.trim().toUpperCase();
        if (!allowedValues.contains(normalized)) {
            throw new IllegalArgumentException("Invalid " + fieldName.toLowerCase() + ".");
        }
        return normalized;
    }

    private String validateAcademicYear(String academicYear) {
        if (!ACADEMIC_YEAR_PATTERN.matcher(academicYear).matches()) {
            throw new IllegalArgumentException("Academic year must be in YYYY/YYYY format.");
        }
        return academicYear;
    }

    private String validateNonNumericText(String value, String fieldName) {
        if (value.matches(".*\\d.*")) {
            throw new IllegalArgumentException(fieldName + " should not contain numbers.");
        }
        if (value.length() < 2 || value.length() > 100) {
            throw new IllegalArgumentException(fieldName + " must be between 2 and 100 characters.");
        }
        return value;
    }

    private String validateFreeText(String value, String fieldName, int maxLen) {
        if (value.length() < 2 || value.length() > maxLen) {
            throw new IllegalArgumentException(fieldName + " must be between 2 and " + maxLen + " characters.");
        }
        return value;
    }

    private String validatePassword(String password) {
        if (password.length() < 6) {
            throw new IllegalArgumentException("Password must be at least 6 characters.");
        }
        return password;
    }

    private int parsePositiveInt(String value, String fieldName) {
        try {
            int parsed = Integer.parseInt(value);
            if (parsed <= 0) {
                throw new IllegalArgumentException(fieldName + " must be a positive number.");
            }
            return parsed;
        } catch (NumberFormatException ex) {
            throw new IllegalArgumentException(fieldName + " must be a valid number.");
        }
    }

    private LocalDate parsePastOrPresentDate(String raw, String fieldName) {
        try {
            LocalDate date = LocalDate.parse(raw);
            if (date.isAfter(LocalDate.now())) {
                throw new IllegalArgumentException(fieldName + " cannot be in the future.");
            }
            return date;
        } catch (DateTimeParseException ex) {
            throw new IllegalArgumentException(fieldName + " has invalid date format.");
        }
    }
}
