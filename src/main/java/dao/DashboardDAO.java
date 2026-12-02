package dao;

import db.DBConnection;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class DashboardDAO {

    public int countServiceRequestsByStatus(String status) {
        String sql = "SELECT COUNT(*) FROM ServiceRequest WHERE UPPER(srStatus) = UPPER(?)";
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
        String sql = "SELECT COUNT(*) FROM Users WHERE UPPER(userStatus) = 'ACTIVE'";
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
        String sql = "SELECT * FROM (" +
                     "  SELECT sr.srID, " +
                     "         TO_CHAR(sr.requestDate, 'DD/MM/YYYY') AS reqDateFmt, " +
                     "         TO_CHAR(sr.requestDate, 'YYYY-MM-DD') AS reqDateIso, " +
                     "         sr.srTitle, " +
                     "         NVL(u.username, '-') AS staffName, " +
                     "         NVL(sr.requestType, 'NEW REQUEST') AS reqType, " +
                     "         NVL(sr.srStatus, 'PENDING') AS srStatus, " +
                     "         NVL(c.compName, '-') AS compName, " +
                     "         NVL(sr.srDesc, '') AS srDesc, " +
                     "         TO_CHAR(sr.dueDate, 'DD/MM/YYYY') AS dueDateFmt " +
                     "  FROM ServiceRequest sr " +
                     "  LEFT JOIN Company c ON sr.compID = c.compID " +
                     "  LEFT JOIN Users u ON sr.userID = u.userID " +
                     "  ORDER BY sr.srID DESC" +
                     ") WHERE ROWNUM <= ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, limit);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    String[] row = new String[10];
                    row[0] = rs.getString("srID");
                    row[1] = rs.getString("reqDateFmt");
                    row[2] = rs.getString("reqDateIso");
                    row[3] = rs.getString("srTitle");
                    row[4] = rs.getString("staffName");
                    row[5] = rs.getString("reqType");
                    row[6] = rs.getString("srStatus");
                    row[7] = rs.getString("compName");
                    row[8] = rs.getString("srDesc");
                    row[9] = rs.getString("dueDateFmt");
                    list.add(row);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }
}