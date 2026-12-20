package dao;

import db.DBConnection;
import model.Package;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class PackageDAO {

    public String generatePackageID() {
        String sql = "SELECT packageID FROM Package ORDER BY packageID DESC LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                String lastID = rs.getString("packageID"); // contoh: PKG001
                if (lastID != null && lastID.startsWith("PKG")) {
                    int num = Integer.parseInt(lastID.substring(3));
                    return String.format("PKG%03d", num + 1);
                }
            }
        } catch (SQLException | NumberFormatException e) {
            e.printStackTrace();
        }
        return "PKG001";
    }

    public List<Package> getAllPackages() {
        List<Package> list = new ArrayList<>();
        String sql = "SELECT * FROM Package ORDER BY packageID ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Package p = new Package();
                p.setPackageID(rs.getString("packageID"));
                p.setPackageName(rs.getString("packageName"));
                p.setPackagePrice(rs.getDouble("packagePrice"));
                p.setPackageDesc(rs.getString("packageDesc"));
                p.setPackageStatus(rs.getString("packageStatus"));
                p.setDurationDays(rs.getInt("durationDays"));
                list.add(p);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public Package getPackageById(String packageID) {
        String sql = "SELECT * FROM Package WHERE packageID = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, packageID);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Package p = new Package();
                    p.setPackageID(rs.getString("packageID"));
                    p.setPackageName(rs.getString("packageName"));
                    p.setPackagePrice(rs.getDouble("packagePrice"));
                    p.setPackageDesc(rs.getString("packageDesc"));
                    p.setPackageStatus(rs.getString("packageStatus"));
                    p.setDurationDays(rs.getInt("durationDays"));
                    return p;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public boolean addPackage(Package p) {
        String sql = "INSERT INTO Package (packageID, packageName, packagePrice, packageDesc, packageStatus, durationDays) VALUES (?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            String newPackageID = (p.getPackageID() != null && !p.getPackageID().trim().isEmpty())
                    ? p.getPackageID()
                    : generatePackageID();
            p.setPackageID(newPackageID);

            ps.setString(1, newPackageID);
            ps.setString(2, p.getPackageName());
            ps.setDouble(3, p.getPackagePrice());
            ps.setString(4, p.getPackageDesc());
            ps.setString(5, p.getPackageStatus() != null ? p.getPackageStatus() : "ACTIVE");
            ps.setInt(6, p.getDurationDays());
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
            ps.setString(6, p.getPackageID());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean deletePackage(String packageID) {
        String sql = "DELETE FROM Package WHERE packageID = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, packageID);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
}