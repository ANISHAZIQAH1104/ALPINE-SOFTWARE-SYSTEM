package dao;

import db.DBConnection;
import model.User;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class UserDAO {

    public String lastError = "";

    public User authenticate(String username, String password) {
        String sql = "SELECT * FROM \"User\" WHERE UPPER(username) = UPPER(?) AND userPass = ? AND UPPER(userRole) <> 'INACTIVE'";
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

    public User getUserById(int userID) {
        String sql = "SELECT * FROM \"User\" WHERE userID = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userID);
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
        String sql = "INSERT INTO \"User\" (username, fullName, userPass, userRole, userContact, userEmail, userLevel, adminID) VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, u.getUsername());
            ps.setString(2, u.getFullName());
            ps.setString(3, u.getUserPass());
            ps.setString(4, u.getUserRole());
            ps.setString(5, u.getUserContact());
            ps.setString(6, u.getUserEmail());
            ps.setInt(7, u.getUserLevel());

            if (u.getAdminID() != null && u.getAdminID() > 0 && getUserById(u.getAdminID()) != null) {
                ps.setInt(8, u.getAdminID());
            } else {
                ps.setNull(8, Types.INTEGER);
            }

            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            lastError = e.getMessage();
            return false;
        }
    }

    public boolean updateUserRole(int userID, String newRole) {
        lastError = "";
        String sql = "UPDATE \"User\" SET userRole = ? WHERE userID = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, newRole);
            ps.setInt(2, userID);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            lastError = e.getMessage();
            return false;
        }
    }

    public boolean updateProfile(int userID, String userContact, String userEmail, String userPass) {
        lastError = "";
        String sql = "UPDATE \"User\" SET userContact = ?, userEmail = ?, userPass = ? WHERE userID = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, userContact);
            ps.setString(2, userEmail);
            ps.setString(3, userPass);
            ps.setInt(4, userID);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            lastError = e.getMessage();
            return false;
        }
    }

    private User mapRow(ResultSet rs) throws SQLException {
        User u = new User();
        u.setUserID(rs.getInt("userID"));
        u.setUsername(rs.getString("username"));
        u.setFullName(rs.getString("fullName"));
        u.setUserPass(rs.getString("userPass"));
        u.setUserRole(rs.getString("userRole"));
        u.setUserContact(rs.getString("userContact"));
        u.setUserEmail(rs.getString("userEmail"));
        u.setUserLevel(rs.getInt("userLevel"));
        int adminVal = rs.getInt("adminID");
        u.setAdminID(rs.wasNull() ? null : adminVal);
        return u;
    }
}