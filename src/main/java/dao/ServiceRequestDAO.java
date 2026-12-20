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
        String sql = "SELECT sr.requestid, sr.requesttitle, sr.requestremark, sr.assignedto, sr.assignstatus, " +
                     "TO_CHAR(sr.assigneddate, 'YYYY-MM-DD') AS assigneddate, sr.assignlevel, " +
                     "sr.requestevidence, sr.completionevidence, TO_CHAR(sr.completedate, 'YYYY-MM-DD') AS completedate, " +
                     "sr.requesttype, sr.companypackageid, sr.userid, sr.categoryid, " +
                     "c.compname, cat.categoryname " +
                     "FROM servicerequest sr " +
                     "JOIN companypackage cp ON sr.companypackageid = cp.companypackageid " +
                     "JOIN company c ON cp.compid = c.compid " +
                     "JOIN category cat ON sr.categoryid = cat.categoryid " +
                     "ORDER BY sr.requestid DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                ServiceRequest sr = new ServiceRequest();
                sr.setRequestID(rs.getInt("requestid"));
                sr.setRequestTitle(rs.getString("requesttitle"));
                sr.setRequestRemark(rs.getString("requestremark"));
                sr.setAssignedTo(rs.getString("assignedto"));
                sr.setAssignStatus(rs.getString("assignstatus"));
                sr.setAssignedDate(rs.getString("assigneddate"));
                sr.setAssignLevel(rs.getInt("assignlevel"));
                sr.setRequestEvidence(rs.getString("requestevidence"));
                sr.setCompletionEvidence(rs.getString("completionevidence"));
                sr.setCompleteDate(rs.getString("completedate"));
                sr.setRequestType(rs.getString("requesttype"));
                sr.setCompanyPackageID(rs.getInt("companypackageid"));
                sr.setUserID(rs.getInt("userid"));
                sr.setCategoryID(rs.getInt("categoryid"));
                sr.setCompName(rs.getString("compname"));
                sr.setCategoryName(rs.getString("categoryname"));
                list.add(sr);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public ServiceRequest getRequestById(int requestID) {
        String sql = "SELECT sr.requestid, sr.requesttitle, sr.requestremark, sr.assignedto, sr.assignstatus, " +
                     "TO_CHAR(sr.assigneddate, 'YYYY-MM-DD') AS assigneddate, sr.assignlevel, " +
                     "sr.requestevidence, sr.completionevidence, TO_CHAR(sr.completedate, 'YYYY-MM-DD') AS completedate, " +
                     "sr.requesttype, sr.companypackageid, sr.userid, sr.categoryid, " +
                     "c.compname, cat.categoryname, " +
                     "nr.prioritylevel, TO_CHAR(nr.preferredcompletiondate, 'YYYY-MM-DD') AS preferredcompletiondate, " +
                     "fur.followupcount, fur.followupreason " +
                     "FROM servicerequest sr " +
                     "LEFT JOIN companypackage cp ON sr.companypackageid = cp.companypackageid " +
                     "LEFT JOIN company c ON cp.compid = c.compid " +
                     "LEFT JOIN category cat ON sr.categoryid = cat.categoryid " +
                     "LEFT JOIN newrequest nr ON sr.requestid = nr.requestid " +
                     "LEFT JOIN followuprequest fur ON sr.requestid = fur.requestid " +
                     "WHERE sr.requestid = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, requestID);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    String type = rs.getString("requesttype");
                    ServiceRequest sr;
                    if (type != null && type.toUpperCase().contains("FOLLOW")) {
                        FollowUpRequest fur = new FollowUpRequest();
                        fur.setFollowUpCount(rs.getInt("followupcount"));
                        fur.setFollowUpReason(rs.getString("followupreason"));
                        sr = fur;
                    } else {
                        NewRequest nr = new NewRequest();
                        nr.setPriorityLevel(rs.getString("prioritylevel"));
                        nr.setPreferredCompletionDate(rs.getString("preferredcompletiondate"));
                        sr = nr;
                    }
                    sr.setRequestID(rs.getInt("requestid"));
                    sr.setRequestTitle(rs.getString("requesttitle"));
                    sr.setRequestRemark(rs.getString("requestremark"));
                    sr.setAssignedTo(rs.getString("assignedto"));
                    sr.setAssignStatus(rs.getString("assignstatus"));
                    sr.setAssignedDate(rs.getString("assigneddate"));
                    sr.setAssignLevel(rs.getInt("assignlevel"));
                    sr.setRequestEvidence(rs.getString("requestevidence"));
                    sr.setCompletionEvidence(rs.getString("completionevidence"));
                    sr.setCompleteDate(rs.getString("completedate"));
                    sr.setRequestType(type);
                    sr.setCompanyPackageID(rs.getInt("companypackageid"));
                    sr.setUserID(rs.getInt("userid"));
                    sr.setCategoryID(rs.getInt("categoryid"));
                    sr.setCompName(rs.getString("compname"));
                    sr.setCategoryName(rs.getString("categoryname"));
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
        String sqlParent = "INSERT INTO servicerequest (requesttitle, requestremark, assignedto, assignstatus, assigneddate, assignlevel, requestevidence, requesttype, companypackageid, userid, categoryid) " +
                           "VALUES (?, ?, ?, 'PENDING', CURRENT_DATE, ?, ?, 'NEW REQUEST', ?, ?, ?)";
        String sqlChild = "INSERT INTO newrequest (requestid, prioritylevel, preferredcompletiondate) VALUES (?, ?, TO_DATE(?, 'YYYY-MM-DD'))";

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try (PreparedStatement ps1 = conn.prepareStatement(sqlParent, new String[]{"requestid"})) {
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
        String sqlParent = "INSERT INTO servicerequest (requesttitle, requestremark, assignedto, assignstatus, assigneddate, assignlevel, requestevidence, requesttype, companypackageid, userid, categoryid) " +
                           "VALUES (?, ?, ?, 'PENDING', CURRENT_DATE, ?, ?, 'FOLLOW UP', ?, ?, ?)";
        String sqlChild = "INSERT INTO followuprequest (requestid, followupcount, followupreason) VALUES (?, ?, ?)";

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try (PreparedStatement ps1 = conn.prepareStatement(sqlParent, new String[]{"requestid"})) {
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
            ? "UPDATE servicerequest SET assignedto = ?, assignstatus = ?, completionevidence = ?, completedate = CURRENT_DATE WHERE requestid = ?"
            : "UPDATE servicerequest SET assignedto = ?, assignstatus = ?, completionevidence = ? WHERE requestid = ?";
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
        String sql = "UPDATE servicerequest SET assignstatus = 'COMPLETED', completionevidence = ?, completedate = CURRENT_DATE WHERE requestid = ?";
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