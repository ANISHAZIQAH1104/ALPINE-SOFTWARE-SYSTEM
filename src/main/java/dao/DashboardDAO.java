package dao;

import db.DBConnection;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class DashboardDAO {

    public int countServiceRequestsByStatus(String status) {
        String sql = "SELECT COUNT(*) FROM Request WHERE UPPER(assignStatus) = UPPER(?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    public int countActiveStaff() {
        String sql = "SELECT COUNT(*) FROM \"User\" " +
                     "WHERE UPPER(COALESCE(userRole, '')) <> 'INACTIVE' " +
                     "  AND UPPER(COALESCE(userStatus, 'ACTIVE')) NOT IN ('INACTIVE', 'DEACTIVATED', 'DISABLED')";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) return rs.getInt(1);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    public List<String[]> getRecentServiceRequests(int limit) {
        List<String[]> list = new ArrayList<>();
        String sql = "SELECT sr.requestID, " +
                     "       TO_CHAR(sr.assignedDate, 'DD/MM/YYYY') AS reqDateFmt, " +
                     "       TO_CHAR(sr.assignedDate, 'YYYY-MM-DD') AS reqDateIso, " +
                     "       sr.requestTitle, " +
                     "       COALESCE(NULLIF(TRIM(sr.assignedTo), ''), COALESCE(u.username, '-')) AS staffName, " +
                     "       COALESCE(sr.requestType, 'NEW REQUEST') AS reqType, " +
                     "       COALESCE(sr.assignStatus, 'PENDING') AS srStatus, " +
                     "       COALESCE(c.compName, '-') AS compName, " +
                     "       COALESCE(sr.requestRemark, '') AS srDesc, " +
                     "       COALESCE(TO_CHAR(nr.preferredCompletionDate, 'DD/MM/YYYY'), '-') AS dueDateFmt " +
                     "FROM Request sr " +
                     "LEFT JOIN CompanyPackage cp ON sr.companyPackageID = cp.companyPackageID " +
                     "LEFT JOIN Company c ON cp.compID = c.compID " +
                     "LEFT JOIN \"User\" u ON sr.userID = u.userID " +
                     "LEFT JOIN NewRequest nr ON sr.requestID = nr.requestID " +
                     "ORDER BY sr.requestID DESC " +
                     "LIMIT ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, limit);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    // Overload supaya DashboardServlet lama tidak ralat compile
    public List<String[]> getServiceRequestsByUser(Object userID) {
        return getServiceRequestsByUser(userID, null);
    }

    public List<String[]> getServiceRequestsByUser(Object userID, String username) {
        List<String[]> list = new ArrayList<>();
        String sql = "SELECT sr.requestID, " +
                     "       TO_CHAR(sr.assignedDate, 'DD/MM/YYYY') AS reqDateFmt, " +
                     "       TO_CHAR(sr.assignedDate, 'YYYY-MM-DD') AS reqDateIso, " +
                     "       sr.requestTitle, " +
                     "       COALESCE(NULLIF(TRIM(sr.assignedTo), ''), COALESCE(u.username, '-')) AS staffName, " +
                     "       COALESCE(sr.requestType, 'NEW REQUEST') AS reqType, " +
                     "       COALESCE(sr.assignStatus, 'PENDING') AS srStatus, " +
                     "       COALESCE(c.compName, '-') AS compName, " +
                     "       COALESCE(sr.requestRemark, '') AS srDesc, " +
                     "       COALESCE(TO_CHAR(nr.preferredCompletionDate, 'DD/MM/YYYY'), '-') AS dueDateFmt " +
                     "FROM Request sr " +
                     "LEFT JOIN CompanyPackage cp ON sr.companyPackageID = cp.companyPackageID " +
                     "LEFT JOIN Company c ON cp.compID = c.compID " +
                     "LEFT JOIN \"User\" u ON sr.userID = u.userID " +
                     "LEFT JOIN NewRequest nr ON sr.requestID = nr.requestID " +
                     "WHERE LOWER(TRIM(COALESCE(sr.assignedTo, ''))) = LOWER(TRIM(?)) " +
                     "   OR (TRIM(?) <> '' AND LOWER(TRIM(COALESCE(sr.assignedTo, ''))) LIKE LOWER(TRIM(?))) " +
                     "   OR CAST(sr.userID AS TEXT) = CAST(? AS TEXT) " +
                     "ORDER BY sr.requestID DESC";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            String uId   = userID != null ? String.valueOf(userID).trim() : "";
            String uName = username != null ? username.trim() : "";

            ps.setString(1, uName);
            ps.setString(2, uName);
            ps.setString(3, "%" + uName + "%");
            ps.setString(4, uId);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    private String[] mapRow(ResultSet rs) throws SQLException {
        String[] row = new String[10];
        row[0] = rs.getString("requestID");
        row[1] = rs.getString("reqDateFmt");
        row[2] = rs.getString("reqDateIso");
        row[3] = rs.getString("requestTitle");
        row[4] = rs.getString("staffName");
        row[5] = rs.getString("reqType");
        row[6] = rs.getString("srStatus");
        row[7] = rs.getString("compName");
        row[8] = rs.getString("srDesc");
        row[9] = rs.getString("dueDateFmt");
        return row;
    }
}