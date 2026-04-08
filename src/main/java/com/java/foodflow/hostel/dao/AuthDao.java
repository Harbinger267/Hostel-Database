package com.java.foodflow.hostel.dao;

import com.java.foodflow.hostel.config.DatabaseConnection;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.Locale;
import java.util.Optional;

public class AuthDao {

    public Optional<String> authenticate(String userId, String password) throws SQLException {
        int parsedUserId;
        try {
            parsedUserId = Integer.parseInt(userId);
        } catch (NumberFormatException ex) {
            return Optional.empty();
        }

        String sql = "SELECT r.role_name "
                + "FROM users u "
                + "JOIN roles r ON r.role_id = u.role_id "
                + "WHERE u.user_id = ? AND u.password_hash = SHA2(?, 256)";

        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, parsedUserId);
            statement.setString(2, password);

            try (ResultSet resultSet = statement.executeQuery()) {
                if (resultSet.next()) {
                    return Optional.of(
                            resultSet.getString("role_name").toUpperCase(Locale.ROOT)
                    );
                }
            }
        }
        return Optional.empty();
    }
}
