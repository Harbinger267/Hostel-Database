package com.java.foodflow.hostel.dao;

import com.java.foodflow.hostel.config.DatabaseConnection;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.ResultSetMetaData;
import java.sql.SQLException;
import java.sql.Statement;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

public class AdminDao {

    public void addStudent(
            String fullName,
            LocalDate dateOfBirth,
            String gender,
            String phone,
            String regNo,
            String course,
            String plainPassword
    ) throws SQLException {
        String getRoleSql = "SELECT role_id FROM roles WHERE role_name = ?";
        String createRoleSql = "INSERT INTO roles(role_name) VALUES (?)";
        String insertUserSql = "INSERT INTO users(name, date_of_birth, gender, phone, role_id, password_hash) "
                + "VALUES (?, ?, ?, ?, ?, SHA2(?, 256))";
        String insertStudentSql = "INSERT INTO students(reg_no, user_id, course) VALUES (?, ?, ?)";

        try (Connection connection = DatabaseConnection.getConnection()) {
            connection.setAutoCommit(false);
            try {
                int studentRoleId = findOrCreateRole(connection, getRoleSql, createRoleSql, "STUDENT");
                int createdUserId;

                try (PreparedStatement userStatement = connection.prepareStatement(insertUserSql, Statement.RETURN_GENERATED_KEYS)) {
                    userStatement.setString(1, fullName);
                    userStatement.setDate(2, Date.valueOf(dateOfBirth));
                    userStatement.setString(3, gender);
                    userStatement.setString(4, phone);
                    userStatement.setInt(5, studentRoleId);
                    userStatement.setString(6, plainPassword);
                    userStatement.executeUpdate();

                    try (ResultSet generatedKeys = userStatement.getGeneratedKeys()) {
                        if (generatedKeys.next()) {
                            createdUserId = generatedKeys.getInt(1);
                        } else {
                            throw new SQLException("Failed to retrieve generated user_id.");
                        }
                    }
                }

                try (PreparedStatement studentStatement = connection.prepareStatement(insertStudentSql)) {
                    studentStatement.setString(1, regNo);
                    studentStatement.setInt(2, createdUserId);
                    studentStatement.setString(3, course);
                    studentStatement.executeUpdate();
                }

                connection.commit();
            } catch (SQLException ex) {
                connection.rollback();
                throw ex;
            } finally {
                connection.setAutoCommit(true);
            }
        }
    }

    public void addBooking(
            String regNo,
            int bedId,
            LocalDate bookingDate,
            String semester,
            String academicYear,
            LocalDate checkInDate,
            LocalDate checkOutDate,
            String status
    ) throws SQLException {
        String sql = "INSERT INTO bookings(reg_no, bed_id, booking_date, semester, academic_year, check_in_date, check_out_date, status) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";

        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setString(1, regNo);
            statement.setInt(2, bedId);
            statement.setDate(3, Date.valueOf(bookingDate));
            statement.setString(4, semester);
            statement.setString(5, academicYear);
            statement.setDate(6, Date.valueOf(checkInDate));
            statement.setDate(7, Date.valueOf(checkOutDate));
            statement.setString(8, status);
            statement.executeUpdate();
        }
    }

    public void updateBookingStatus(int bookingId, String status) throws SQLException {
        String sql = "UPDATE bookings SET status = ? WHERE booking_id = ?";

        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setString(1, status);
            statement.setInt(2, bookingId);
            statement.executeUpdate();
        }
    }

    public void deletePayment(int paymentId) throws SQLException {
        String sql = "DELETE FROM payments WHERE payment_id = ?";

        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, paymentId);
            statement.executeUpdate();
        }
    }

    public void updatePaymentDetails(int paymentId, String paymentMethod, String paymentStatus) throws SQLException {
        String sql = "UPDATE payments SET payment_method = ?, payment_status = ? WHERE payment_id = ?";

        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setString(1, paymentMethod);
            statement.setString(2, paymentStatus);
            statement.setInt(3, paymentId);
            statement.executeUpdate();
        }
    }

    public List<Map<String, Object>> fetchStudents() throws SQLException {
        String sql = "SELECT s.reg_no, u.user_id, u.name, s.course, u.phone, r.role_name "
                + "FROM students s "
                + "JOIN users u ON s.user_id = u.user_id "
                + "LEFT JOIN roles r ON u.role_id = r.role_id "
                + "ORDER BY u.user_id DESC LIMIT 30";
        return queryRows(sql);
    }

    public List<Map<String, Object>> fetchBookings() throws SQLException {
        String sql = "SELECT booking_id, reg_no, bed_id, booking_date, check_in_date, check_out_date, status "
                + "FROM bookings ORDER BY booking_id DESC LIMIT 30";
        return queryRows(sql);
    }

    public List<Map<String, Object>> fetchPayments() throws SQLException {
        String sql = "SELECT payment_id, booking_id, amount, payment_date, payment_method, payment_status "
                + "FROM payments ORDER BY payment_id DESC LIMIT 30";
        return queryRows(sql);
    }

    private List<Map<String, Object>> queryRows(String sql) throws SQLException {
        List<Map<String, Object>> rows = new ArrayList<>();

        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql);
             ResultSet resultSet = statement.executeQuery()) {
            ResultSetMetaData metaData = resultSet.getMetaData();
            int columnCount = metaData.getColumnCount();

            while (resultSet.next()) {
                Map<String, Object> row = new LinkedHashMap<>();
                for (int i = 1; i <= columnCount; i++) {
                    row.put(metaData.getColumnLabel(i), resultSet.getObject(i));
                }
                rows.add(row);
            }
        }

        return rows;
    }

    private int findOrCreateRole(
            Connection connection,
            String getRoleSql,
            String createRoleSql,
            String roleName
    ) throws SQLException {
        try (PreparedStatement getRoleStatement = connection.prepareStatement(getRoleSql)) {
            getRoleStatement.setString(1, roleName);
            try (ResultSet resultSet = getRoleStatement.executeQuery()) {
                if (resultSet.next()) {
                    return resultSet.getInt("role_id");
                }
            }
        }

        try (PreparedStatement createRoleStatement = connection.prepareStatement(createRoleSql)) {
            createRoleStatement.setString(1, roleName);
            createRoleStatement.executeUpdate();
        }

        try (PreparedStatement getRoleStatement = connection.prepareStatement(getRoleSql)) {
            getRoleStatement.setString(1, roleName);
            try (ResultSet resultSet = getRoleStatement.executeQuery()) {
                if (resultSet.next()) {
                    return resultSet.getInt("role_id");
                }
            }
        }

        throw new SQLException("Failed to create or retrieve role: " + roleName);
    }
}
