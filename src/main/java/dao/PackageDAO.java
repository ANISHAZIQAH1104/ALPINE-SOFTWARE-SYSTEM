package dao;

import db.DBConnection;
import model.Package;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class PackageDAO {

    public List<Package> getAllPackages() {
        List<Package> list = new ArrayList<>();
        String sql = "SELECT * FROM Package ORDER BY packageID ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Package p = new Package();
                p.setPackageID(rs.getInt("packageID"));
                p.setPackageName(rs.getString("packageName"));
                p.setPackagePrice(rs.getDouble("packagePrice"));
                p.setPackageDesc(rs.getString("packageDesc"));
                p.setPackageStatus(rs.getString("packageStatus"));
                p.setDurationDays(rs.getInt("durationDays"));
                p.setUserID(rs.getInt("userID"));
                list.add(p);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public Package getPackageById(int packageID) {
        String sql = "SELECT * FROM Package WHERE packageID = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, packageID);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Package p = new Package();
                    p.setPackageID(rs.getInt("packageID"));
                    p.setPackageName(rs.getString("packageName"));
                    p.setPackagePrice(rs.getDouble("packagePrice"));
                    p.setPackageDesc(rs.getString("packageDesc"));
                    p.setPackageStatus(rs.getString("packageStatus"));
                    p.setDurationDays(rs.getInt("durationDays"));
                    p.setUserID(rs.getInt("userID"));
                    return p;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public boolean addPackage(Package p) {
        String sql = "INSERT INTO Package (packageName, packagePrice, packageDesc, packageStatus, durationDays, userID) VALUES (?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, p.getPackageName());
            ps.setDouble(2, p.getPackagePrice());
            ps.setString(3, p.getPackageDesc());
            ps.setString(4, p.getPackageStatus() != null ? p.getPackageStatus() : "ACTIVE");
            ps.setInt(5, p.getDurationDays());
            ps.setInt(6, p.getUserID());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean updatePackage(Package p) {
        String sql = "UPDATE Package SET packageName = ?, packagePrice = ?, packageDesc = ?, packageStatus = ?, durationDays = ? WHERE packageID = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, p.getPackageName());
            ps.setDouble(2, p.getPackagePrice());
            ps.setString(3, p.getPackageDesc());
            ps.setString(4, p.getPackageStatus());
            ps.setInt(5, p.getDurationDays());
            ps.setInt(6, p.getPackageID());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean deletePackage(int packageID) {
        String sql = "DELETE FROM Package WHERE packageID = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, packageID);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
}