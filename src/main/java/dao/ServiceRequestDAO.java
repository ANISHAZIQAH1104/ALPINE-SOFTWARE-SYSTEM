package dao;

import db.DBConnection;
import model.FollowUpRequest;
import model.NewRequest;
import model.ServiceRequest;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ServiceRequestDAO {

    public List<ServiceRequest> getAllRequests() {
        List<ServiceRequest> list = new ArrayList<>();
        String sql = "SELECT sr.requestID, sr.requestTitle, sr.requestRemark, sr.assignedTo, sr.assignStatus, " +
                     "TO_CHAR(sr.assignedDate, 'YYYY-MM-DD') AS assignedDate, sr.assignLevel, " +
                     "sr.requestEvidence, sr.completionEvidence, TO_CHAR(sr.completeDate, 'YYYY-MM-DD') AS completeDate, " +
                     "sr.requestType, sr.companyPackageID, sr.userID, sr.categoryID, " +
                     "c.compName, cat.categoryName " +
                     "FROM ServiceRequest sr " +
                     "JOIN companyPackage cp ON sr.companyPackageID = cp.companyPackageID " +
                     "JOIN Company c ON cp.compID = c.compID " +
                     "JOIN Category cat ON sr.categoryID = cat.categoryID " +
                     "ORDER BY sr.requestID DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                ServiceRequest sr = new ServiceRequest();
                sr.setRequestID(rs.getInt("requestID"));
                sr.setRequestTitle(rs.getString("requestTitle"));
                sr.setRequestRemark(rs.getString("requestRemark"));
                sr.setAssignedTo(rs.getString("assignedTo"));
                sr.setAssignStatus(rs.getString("assignStatus"));
                sr.setAssignedDate(rs.getString("assignedDate"));
                sr.setAssignLevel(rs.getInt("assignLevel"));
                sr.setRequestEvidence(rs.getString("requestEvidence"));
                sr.setCompletionEvidence(rs.getString("completionEvidence"));
                sr.setCompleteDate(rs.getString("completeDate"));
                sr.setRequestType(rs.getString("requestType"));
                sr.setCompanyPackageID(rs.getInt("companyPackageID"));
                sr.setUserID(rs.getInt("userID"));
                sr.setCategoryID(rs.getInt("categoryID"));
                sr.setCompName(rs.getString("compName"));
                sr.setCategoryName(rs.getString("categoryName"));
                list.add(sr);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public ServiceRequest getRequestById(int requestID) {
        String sql = "SELECT sr.requestID, sr.requestTitle, sr.requestRemark, sr.assignedTo, sr.assignStatus, " +
                     "TO_CHAR(sr.assignedDate, 'YYYY-MM-DD') AS assignedDate, sr.assignLevel, " +
                     "sr.requestEvidence, sr.completionEvidence, TO_CHAR(sr.completeDate, 'YYYY-MM-DD') AS completeDate, " +
                     "sr.requestType, sr.companyPackageID, sr.userID, sr.categoryID, " +
                     "c.compName, cat.categoryName, " +
                     "nr.priorityLevel, TO_CHAR(nr.preferredCompletionDate, 'YYYY-MM-DD') AS preferredCompletionDate, " +
                     "fur.followUpCount, fur.followUpReason " +
                     "FROM ServiceRequest sr " +
                     "LEFT JOIN companyPackage cp ON sr.companyPackageID = cp.companyPackageID " +
                     "LEFT JOIN Company c ON cp.compID = c.compID " +
                     "LEFT JOIN Category cat ON sr.categoryID = cat.categoryID " +
                     "LEFT JOIN NewRequest nr ON sr.requestID = nr.requestID " +
                     "LEFT JOIN FollowUpRequest fur ON sr.requestID = fur.requestID " +
                     "WHERE sr.requestID = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, requestID);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    String type = rs.getString("requestType");
                    ServiceRequest sr;
                    if (type != null && type.toUpperCase().contains("FOLLOW")) {
                        FollowUpRequest fur = new FollowUpRequest();
                        fur.setFollowUpCount(rs.getInt("followUpCount"));
                        fur.setFollowUpReason(rs.getString("followUpReason"));
                        sr = fur;
                    } else {
                        NewRequest nr = new NewRequest();
                        nr.setPriorityLevel(rs.getString("priorityLevel"));
                        nr.setPreferredCompletionDate(rs.getString("preferredCompletionDate"));
                        sr = nr;
                    }
                    sr.setRequestID(rs.getInt("requestID"));
                    sr.setRequestTitle(rs.getString("requestTitle"));
                    sr.setRequestRemark(rs.getString("requestRemark"));
                    sr.setAssignedTo(rs.getString("assignedTo"));
                    sr.setAssignStatus(rs.getString("assignStatus"));
                    sr.setAssignedDate(rs.getString("assignedDate"));
                    sr.setAssignLevel(rs.getInt("assignLevel"));
                    sr.setRequestEvidence(rs.getString("requestEvidence"));
                    sr.setCompletionEvidence(rs.getString("completionEvidence"));
                    sr.setCompleteDate(rs.getString("completeDate"));
                    sr.setRequestType(type);
                    sr.setCompanyPackageID(rs.getInt("companyPackageID"));
                    sr.setUserID(rs.getInt("userID"));
                    sr.setCategoryID(rs.getInt("categoryID"));
                    sr.setCompName(rs.getString("compName"));
                    sr.setCategoryName(rs.getString("categoryName"));
                    return sr;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    // Simpan ServiceRequest + Subtype NewRequest dalam 1 transaksi
    public boolean createNewRequest(NewRequest nr) {
        String sqlParent = "INSERT INTO ServiceRequest (requestTitle, requestRemark, assignedTo, assignStatus, assignedDate, assignLevel, requestEvidence, requestType, companyPackageID, userID, categoryID) " +
                           "VALUES (?, ?, ?, 'PENDING', SYSDATE, ?, ?, 'NEW REQUEST', ?, ?, ?)";
        String sqlChild = "INSERT INTO NewRequest (requestID, priorityLevel, preferredCompletionDate) VALUES (?, ?, TO_DATE(?, 'YYYY-MM-DD'))";

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try (PreparedStatement ps1 = conn.prepareStatement(sqlParent, new String[]{"requestID"})) {
                ps1.setString(1, nr.getRequestTitle());
                ps1.setString(2, nr.getRequestRemark());
                ps1.setString(3, nr.getAssignedTo());
                ps1.setInt(4, nr.getAssignLevel());
                ps1.setString(5, nr.getRequestEvidence());
                ps1.setInt(6, nr.getCompanyPackageID());
                ps1.setInt(7, nr.getUserID());
                ps1.setInt(8, nr.getCategoryID());
                ps1.executeUpdate();

                int generatedID = 0;
                try (ResultSet keys = ps1.getGeneratedKeys()) {
                    if (keys.next()) generatedID = keys.getInt(1);
                }

                try (PreparedStatement ps2 = conn.prepareStatement(sqlChild)) {
                    ps2.setInt(1, generatedID);
                    ps2.setString(2, nr.getPriorityLevel());
                    ps2.setString(3, nr.getPreferredCompletionDate());
                    ps2.executeUpdate();
                }

                conn.commit();
                return true;
            } catch (SQLException ex) {
                conn.rollback();
                ex.printStackTrace();
                return false;
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // Simpan ServiceRequest + Subtype FollowUpRequest dalam 1 transaksi
    public boolean createFollowUpRequest(FollowUpRequest fur) {
        String sqlParent = "INSERT INTO ServiceRequest (requestTitle, requestRemark, assignedTo, assignStatus, assignedDate, assignLevel, requestEvidence, requestType, companyPackageID, userID, categoryID) " +
                           "VALUES (?, ?, ?, 'PENDING', SYSDATE, ?, ?, 'FOLLOW UP', ?, ?, ?)";
        String sqlChild = "INSERT INTO FollowUpRequest (requestID, followUpCount, followUpReason) VALUES (?, ?, ?)";

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try (PreparedStatement ps1 = conn.prepareStatement(sqlParent, new String[]{"requestID"})) {
                ps1.setString(1, fur.getRequestTitle());
                ps1.setString(2, fur.getRequestRemark());
                ps1.setString(3, fur.getAssignedTo());
                ps1.setInt(4, fur.getAssignLevel());
                ps1.setString(5, fur.getRequestEvidence());
                ps1.setInt(6, fur.getCompanyPackageID());
                ps1.setInt(7, fur.getUserID());
                ps1.setInt(8, fur.getCategoryID());
                ps1.executeUpdate();

                int generatedID = 0;
                try (ResultSet keys = ps1.getGeneratedKeys()) {
                    if (keys.next()) generatedID = keys.getInt(1);
                }

                try (PreparedStatement ps2 = conn.prepareStatement(sqlChild)) {
                    ps2.setInt(1, generatedID);
                    ps2.setInt(2, fur.getFollowUpCount());
                    ps2.setString(3, fur.getFollowUpReason());
                    ps2.executeUpdate();
                }

                conn.commit();
                return true;
            } catch (SQLException ex) {
                conn.rollback();
                ex.printStackTrace();
                return false;
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean updateRequest(int requestID, String assignedTo, String assignStatus, String completionEvidence) {
        boolean isCompleted = "COMPLETED".equalsIgnoreCase(assignStatus);
        String sql = isCompleted
            ? "UPDATE ServiceRequest SET assignedTo = ?, assignStatus = ?, completionEvidence = ?, completeDate = SYSDATE WHERE requestID = ?"
            : "UPDATE ServiceRequest SET assignedTo = ?, assignStatus = ?, completionEvidence = ? WHERE requestID = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, assignedTo);
            ps.setString(2, assignStatus);
            ps.setString(3, completionEvidence);
            ps.setInt(4, requestID);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean completeRequest(int requestID, String completionEvidence) {
        String sql = "UPDATE ServiceRequest SET assignStatus = 'COMPLETED', completionEvidence = ?, completeDate = SYSDATE WHERE requestID = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, completionEvidence);
            ps.setInt(2, requestID);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
}