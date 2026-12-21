package dao;

import db.DBConnection;
import model.User;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class UserDAO {

    public String lastError = "";

    public String generateUserID() {
        String sql = "SELECT userID FROM \"User\" ORDER BY userID DESC LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                String lastID = rs.getString("userID"); // contoh: USR001
                if (lastID != null && lastID.startsWith("USR")) {
                    int num = Integer.parseInt(lastID.substring(3));
                    return String.format("USR%03d", num + 1);
                }
            }
        } catch (SQLException | NumberFormatException e) {
            e.printStackTrace();
            lastError = e.getMessage();
        }
        return "USR001";
    }

    public User authenticate(String username, String password) {
        String sql = "SELECT * FROM \"User\" WHERE UPPER(username) = UPPER(?) AND userPass = ? AND UPPER(COALESCE(userStatus, 'ACTIVE')) = 'ACTIVE'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, username);
            ps.setString(2, password);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
            lastError = e.getMessage();
        }
        return null;
    }

    public List<User> getAllUsers() {
        List<User> list = new ArrayList<>();
        String sql = "SELECT * FROM \"User\" ORDER BY userID DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) list.add(mapRow(rs));
        } catch (SQLException e) {
            e.printStackTrace();
            lastError = e.getMessage();
        }
        return list;
    }

    public User getUserById(String userID) {
        String sql = "SELECT * FROM \"User\" WHERE userID = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, userID);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
            lastError = e.getMessage();
        }
        return null;
    }

    public boolean usernameExists(String username) {
        String sql = "SELECT 1 FROM \"User\" WHERE UPPER(username) = UPPER(?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, username);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (SQLException e) {
            e.printStackTrace();
            lastError = e.getMessage();
        }
        return false;
    }

    public boolean addUser(User u) {
        lastError = "";
        String sql = "INSERT INTO \"User\" (userID, username, fullName, userPass, userRole, userContact, userEmail, userLevel, adminID, userStatus) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            String newUserID = (u.getUserID() != null && !u.getUserID().trim().isEmpty())
                    ? u.getUserID()
                    : generateUserID();
            u.setUserID(newUserID);

            String status = (u.getUserStatus() != null && !u.getUserStatus().trim().isEmpty())
                    ? u.getUserStatus().trim().toUpperCase()
                    : "ACTIVE";
            u.setUserStatus(status);

            ps.setString(1, newUserID);
            ps.setString(2, u.getUsername());
            ps.setString(3, u.getFullName());
            ps.setString(4, u.getUserPass());
            ps.setString(5, u.getUserRole());
            ps.setString(6, u.getUserContact());
            ps.setString(7, u.getUserEmail());
            ps.setInt(8, u.getUserLevel());

            if (u.getAdminID() != null && !u.getAdminID().trim().isEmpty() && getUserById(u.getAdminID()) != null) {
                ps.setString(9, u.getAdminID());
            } else {
                ps.setNull(9, Types.VARCHAR);
            }

            ps.setString(10, status);

            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            lastError = e.getMessage();
            return false;
        }
    }

    public boolean updateUserRole(String userID, String newRole) {
        lastError = "";
        String sql = "UPDATE \"User\" SET userRole = ? WHERE userID = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, newRole);
            ps.setString(2, userID);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            lastError = e.getMessage();
            return false;
        }
    }

    // Soft Delete / Activate User
    public boolean updateUserStatus(String userID, String newStatus) {
        lastError = "";
        String sql = "UPDATE \"User\" SET userStatus = ? WHERE userID = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, newStatus);
            ps.setString(2, userID);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            lastError = e.getMessage();
            return false;
        }
    }

    public boolean updateProfile(String userID, String userContact, String userEmail, String userPass) {
        lastError = "";
        String sql = "UPDATE \"User\" SET userContact = ?, userEmail = ?, userPass = ? WHERE userID = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, userContact);
            ps.setString(2, userEmail);
            ps.setString(3, userPass);
            ps.setString(4, userID);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            lastError = e.getMessage();
            return false;
        }
    }

    private User mapRow(ResultSet rs) throws SQLException {
        User u = new User();
        u.setUserID(rs.getString("userID"));
        u.setUsername(rs.getString("username"));
        u.setFullName(rs.getString("fullName"));
        u.setUserPass(rs.getString("userPass"));
        u.setUserRole(rs.getString("userRole"));
        u.setUserContact(rs.getString("userContact"));
        u.setUserEmail(rs.getString("userEmail"));
        u.setUserLevel(rs.getInt("userLevel"));
        u.setAdminID(rs.getString("adminID"));
        String status = rs.getString("userStatus");
        u.setUserStatus(status != null && !status.trim().isEmpty() ? status : "ACTIVE");
        return u;
    }
}