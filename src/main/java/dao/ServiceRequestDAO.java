package dao;

import db.DBConnection;
import model.FollowUpRequest;
import model.NewRequest;
import model.ServiceRequest;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ServiceRequestDAO {

    public String generateRequestID() {
        String sql = "SELECT requestid FROM Request ORDER BY requestid DESC LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                String lastID = rs.getString("requestid"); // contoh: REQ001
                if (lastID != null && lastID.startsWith("REQ")) {
                    int num = Integer.parseInt(lastID.substring(3));
                    return String.format("REQ%03d", num + 1);
                }
            }
        } catch (SQLException | NumberFormatException e) {
            e.printStackTrace();
        }
        return "REQ001";
    }

    public List<ServiceRequest> getAllRequests() {
        List<ServiceRequest> list = new ArrayList<>();
        String sql = "SELECT sr.requestid, sr.requesttitle, sr.requestremark, sr.assignedto, sr.assignstatus, " +
                     "TO_CHAR(sr.assigneddate, 'YYYY-MM-DD') AS assigneddate, sr.assignlevel, " +
                     "sr.requestevidence, sr.completionevidence, TO_CHAR(sr.completedate, 'YYYY-MM-DD') AS completedate, " +
                     "sr.requesttype, sr.companypackageid, sr.userid, sr.categoryid, " +
                     "c.compname, cat.categoryname, u.username AS assignedbyname " +
                     "FROM Request sr " +
                     "JOIN companypackage cp ON sr.companypackageid = cp.companypackageid " +
                     "JOIN company c ON cp.compid = c.compid " +
                     "JOIN category cat ON sr.categoryid = cat.categoryid " +
                     "LEFT JOIN \"User\" u ON sr.userid = u.userid " +
                     "ORDER BY sr.requestid DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                ServiceRequest sr = new ServiceRequest();
                sr.setRequestID(rs.getString("requestid"));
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
                sr.setCompanyPackageID(rs.getString("companypackageid"));
                sr.setUserID(rs.getString("userid"));
                sr.setCategoryID(rs.getString("categoryid"));
                sr.setCompName(rs.getString("compname"));
                sr.setCategoryName(rs.getString("categoryname"));
                sr.setAssignedByName(rs.getString("assignedbyname"));
                list.add(sr);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public ServiceRequest getRequestById(String requestID) {
        String sql = "SELECT sr.requestid, sr.requesttitle, sr.requestremark, sr.assignedto, sr.assignstatus, " +
                     "TO_CHAR(sr.assigneddate, 'YYYY-MM-DD') AS assigneddate, sr.assignlevel, " +
                     "sr.requestevidence, sr.completionevidence, TO_CHAR(sr.completedate, 'YYYY-MM-DD') AS completedate, " +
                     "sr.requesttype, sr.companypackageid, sr.userid, sr.categoryid, " +
                     "c.compname, cat.categoryname, u.username AS assignedbyname, " +
                     "nr.prioritylevel, TO_CHAR(nr.preferredcompletiondate, 'YYYY-MM-DD') AS preferredcompletiondate, " +
                     "fur.followupcount, fur.followupreason " +
                     "FROM Request sr " +
                     "LEFT JOIN companypackage cp ON sr.companypackageid = cp.companypackageid " +
                     "LEFT JOIN company c ON cp.compid = c.compid " +
                     "LEFT JOIN category cat ON sr.categoryid = cat.categoryid " +
                     "LEFT JOIN \"User\" u ON sr.userid = u.userid " +
                     "LEFT JOIN newrequest nr ON sr.requestid = nr.requestid " +
                     "LEFT JOIN followuprequest fur ON sr.requestid = fur.requestid " +
                     "WHERE sr.requestid = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, requestID);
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
                    sr.setRequestID(rs.getString("requestid"));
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
                    sr.setCompanyPackageID(rs.getString("companypackageid"));
                    sr.setUserID(rs.getString("userid"));
                    sr.setCategoryID(rs.getString("categoryid"));
                    sr.setCompName(rs.getString("compname"));
                    sr.setCategoryName(rs.getString("categoryname"));
                    sr.setAssignedByName(rs.getString("assignedbyname"));
                    return sr;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    // Simpan Request + Subtype NewRequest dalam 1 transaksi
    public boolean createNewRequest(NewRequest nr) {
        String sqlParent = "INSERT INTO Request (requestid, requesttitle, requestremark, assignedto, assignstatus, assigneddate, assignlevel, requestevidence, requesttype, companypackageid, userid, categoryid) " +
                           "VALUES (?, ?, ?, ?, 'PENDING', CURRENT_DATE, ?, ?, 'NEW REQUEST', ?, ?, ?)";
        String sqlChild = "INSERT INTO newrequest (requestid, prioritylevel, preferredcompletiondate) VALUES (?, ?, TO_DATE(?, 'YYYY-MM-DD'))";

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try {
                String newReqID = (nr.getRequestID() != null && !nr.getRequestID().trim().isEmpty())
                        ? nr.getRequestID()
                        : generateRequestID();
                nr.setRequestID(newReqID);

                try (PreparedStatement ps1 = conn.prepareStatement(sqlParent)) {
                    ps1.setString(1, newReqID);
                    ps1.setString(2, nr.getRequestTitle());
                    ps1.setString(3, nr.getRequestRemark());
                    ps1.setString(4, nr.getAssignedTo());
                    ps1.setInt(5, nr.getAssignLevel());
                    ps1.setString(6, nr.getRequestEvidence());
                    ps1.setString(7, nr.getCompanyPackageID());
                    ps1.setString(8, nr.getUserID());
                    ps1.setString(9, nr.getCategoryID());
                    ps1.executeUpdate();
                }

                try (PreparedStatement ps2 = conn.prepareStatement(sqlChild)) {
                    ps2.setString(1, newReqID);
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

    // Simpan Request + Subtype FollowUpRequest dalam 1 transaksi
    public boolean createFollowUpRequest(FollowUpRequest fur) {
        String sqlParent = "INSERT INTO Request (requestid, requesttitle, requestremark, assignedto, assignstatus, assigneddate, assignlevel, requestevidence, requesttype, companypackageid, userid, categoryid) " +
                           "VALUES (?, ?, ?, ?, 'PENDING', CURRENT_DATE, ?, ?, 'FOLLOW UP', ?, ?, ?)";
        String sqlChild = "INSERT INTO followuprequest (requestid, followupcount, followupreason) VALUES (?, ?, ?)";

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try {
                String newReqID = (fur.getRequestID() != null && !fur.getRequestID().trim().isEmpty())
                        ? fur.getRequestID()
                        : generateRequestID();
                fur.setRequestID(newReqID);

                try (PreparedStatement ps1 = conn.prepareStatement(sqlParent)) {
                    ps1.setString(1, newReqID);
                    ps1.setString(2, fur.getRequestTitle());
                    ps1.setString(3, fur.getRequestRemark());
                    ps1.setString(4, fur.getAssignedTo());
                    ps1.setInt(5, fur.getAssignLevel());
                    ps1.setString(6, fur.getRequestEvidence());
                    ps1.setString(7, fur.getCompanyPackageID());
                    ps1.setString(8, fur.getUserID());
                    ps1.setString(9, fur.getCategoryID());
                    ps1.executeUpdate();
                }

                try (PreparedStatement ps2 = conn.prepareStatement(sqlChild)) {
                    ps2.setString(1, newReqID);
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

    public boolean updateRequest(String requestID, String assignedTo, String assignStatus, String completionEvidence) {
        boolean isCompleted = "COMPLETED".equalsIgnoreCase(assignStatus);
        String sql = isCompleted
            ? "UPDATE Request SET assignedto = ?, assignstatus = ?, completionevidence = ?, completedate = CURRENT_DATE WHERE requestid = ?"
            : "UPDATE Request SET assignedto = ?, assignstatus = ?, completionevidence = ? WHERE requestid = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, assignedTo);
            ps.setString(2, assignStatus);
            ps.setString(3, completionEvidence);
            ps.setString(4, requestID);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // Kemas kini Admin: Edit Details + Assignment + Status + Request Evidence
    // Medan Edit Details yang tidak dihantar dan Request Evidence asal dikekalkan.
    public boolean updateRequestDetails(String requestID, String requestTitle, String requestRemark,
                                        String assignedTo, String assignStatus, String requestEvidence,
                                        String priorityLevel, String preferredCompletionDate,
                                        String followUpReason) {
        boolean isCompleted = "COMPLETED".equalsIgnoreCase(assignStatus);
        String sqlParent = "UPDATE Request SET requesttitle = COALESCE(?, requesttitle), " +
                "requestremark = COALESCE(?, requestremark), assignedto = ?, assignstatus = ?, " +
                "requestevidence = COALESCE(NULLIF(?, ''), requestevidence)" +
                (isCompleted ? ", completedate = CURRENT_DATE" : "") + " WHERE requestid = ?";

        String sqlNew = "UPDATE newrequest SET prioritylevel = ?, preferredcompletiondate = TO_DATE(?, 'YYYY-MM-DD') WHERE requestid = ?";
        String sqlFollow = "UPDATE followuprequest SET followupreason = ? WHERE requestid = ?";

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try {
                try (PreparedStatement ps = conn.prepareStatement(sqlParent)) {
                    ps.setString(1, requestTitle);
                    ps.setString(2, requestRemark);
                    ps.setString(3, assignedTo);
                    ps.setString(4, assignStatus);
                    ps.setString(5, requestEvidence);
                    ps.setString(6, requestID);
                    if (ps.executeUpdate() == 0) {
                        conn.rollback();
                        return false;
                    }
                }

                if (followUpReason != null) {
                    try (PreparedStatement psFollow = conn.prepareStatement(sqlFollow)) {
                        psFollow.setString(1, followUpReason);
                        psFollow.setString(2, requestID);
                        psFollow.executeUpdate();
                    }
                } else if (priorityLevel != null) {
                    try (PreparedStatement psNew = conn.prepareStatement(sqlNew)) {
                        psNew.setString(1, priorityLevel);
                        psNew.setString(2, preferredCompletionDate != null && !preferredCompletionDate.trim().isEmpty()
                                ? preferredCompletionDate.trim() : null);
                        psNew.setString(3, requestID);
                        psNew.executeUpdate();
                    }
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

    public boolean completeRequest(String requestID, String completionEvidence) {
        String sql = "UPDATE Request SET assignstatus = 'COMPLETED', completionevidence = ?, completedate = CURRENT_DATE WHERE requestid = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, completionEvidence);
            ps.setString(2, requestID);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
}