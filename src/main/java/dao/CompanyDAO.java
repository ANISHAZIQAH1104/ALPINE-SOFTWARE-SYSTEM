package dao;

import db.DBConnection;
import model.Company;
import model.CompanyPackage;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class CompanyDAO {

    public List<Company> getAllCompanies() {
        List<Company> list = new ArrayList<>();
        String sql = "SELECT * FROM Company ORDER BY compID ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Company c = new Company();
                c.setCompID(rs.getInt("compID"));
                c.setCompName(rs.getString("compName"));
                c.setCompNoPhone(rs.getString("compNoPhone"));
                c.setCompAddress(rs.getString("compAddress"));
                c.setContactPerson(rs.getString("contactPerson"));
                c.setUserID(rs.getInt("userID"));
                list.add(c);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<Company> searchCompanies(String keyword) {
        List<Company> list = new ArrayList<>();
        String sql = "SELECT * FROM Company WHERE LOWER(compName) LIKE ? ORDER BY compID ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, "%" + keyword.toLowerCase() + "%");
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Company c = new Company();
                    c.setCompID(rs.getInt("compID"));
                    c.setCompName(rs.getString("compName"));
                    c.setCompNoPhone(rs.getString("compNoPhone"));
                    c.setCompAddress(rs.getString("compAddress"));
                    c.setContactPerson(rs.getString("contactPerson"));
                    c.setUserID(rs.getInt("userID"));
                    list.add(c);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public Company getCompanyById(int compID) {
        String sql = "SELECT * FROM Company WHERE compID = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, compID);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Company c = new Company();
                    c.setCompID(rs.getInt("compID"));
                    c.setCompName(rs.getString("compName"));
                    c.setCompNoPhone(rs.getString("compNoPhone"));
                    c.setCompAddress(rs.getString("compAddress"));
                    c.setContactPerson(rs.getString("contactPerson"));
                    c.setUserID(rs.getInt("userID"));
                    return c;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public boolean addCompany(Company c) {
        String sql = "INSERT INTO Company (compName, compNoPhone, compAddress, contactPerson, userID) VALUES (?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, c.getCompName());
            ps.setString(2, c.getCompNoPhone());
            ps.setString(3, c.getCompAddress());
            ps.setString(4, c.getContactPerson());
            ps.setInt(5, c.getUserID());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean updateCompany(Company c) {
        String sql = "UPDATE Company SET compName = ?, compNoPhone = ?, compAddress = ?, contactPerson = ? WHERE compID = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, c.getCompName());
            ps.setString(2, c.getCompNoPhone());
            ps.setString(3, c.getCompAddress());
            ps.setString(4, c.getContactPerson());
            ps.setInt(5, c.getCompID());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public List<CompanyPackage> getAllCompanyPackages() {
        List<CompanyPackage> list = new ArrayList<>();
        String sql = "SELECT cp.companyPackageID, cp.compAcc, cp.accUsername, " +
                     "TO_CHAR(cp.startDate, 'YYYY-MM-DD') AS startDate, " +
                     "TO_CHAR(cp.expiryDate, 'YYYY-MM-DD') AS expiryDate, " +
                     "cp.qty, cp.packageID, cp.compID, p.packageName, c.compName " +
                     "FROM companyPackage cp " +
                     "JOIN Package p ON cp.packageID = p.packageID " +
                     "JOIN Company c ON cp.compID = c.compID " +
                     "ORDER BY cp.companyPackageID ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                CompanyPackage cp = new CompanyPackage();
                cp.setCompanyPackageID(rs.getInt("companyPackageID"));
                cp.setCompAcc(rs.getString("compAcc"));
                cp.setAccUsername(rs.getString("accUsername"));
                cp.setStartDate(rs.getString("startDate"));
                cp.setExpiryDate(rs.getString("expiryDate"));
                cp.setQty(rs.getInt("qty"));
                cp.setPackageID(rs.getInt("packageID"));
                cp.setCompID(rs.getInt("compID"));
                cp.setPackageName(rs.getString("packageName"));
                cp.setCompName(rs.getString("compName"));
                list.add(cp);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<CompanyPackage> getCompanyPackagesByCompId(int compID) {
        List<CompanyPackage> list = new ArrayList<>();
        String sql = "SELECT cp.companyPackageID, cp.compAcc, cp.accUsername, " +
                     "TO_CHAR(cp.startDate, 'YYYY-MM-DD') AS startDate, " +
                     "TO_CHAR(cp.expiryDate, 'YYYY-MM-DD') AS expiryDate, " +
                     "cp.qty, cp.packageID, cp.compID, p.packageName, c.compName " +
                     "FROM companyPackage cp " +
                     "JOIN Package p ON cp.packageID = p.packageID " +
                     "JOIN Company c ON cp.compID = c.compID " +
                     "WHERE cp.compID = ? " +
                     "ORDER BY cp.companyPackageID ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, compID);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    CompanyPackage cp = new CompanyPackage();
                    cp.setCompanyPackageID(rs.getInt("companyPackageID"));
                    cp.setCompAcc(rs.getString("compAcc"));
                    cp.setAccUsername(rs.getString("accUsername"));
                    cp.setStartDate(rs.getString("startDate"));
                    cp.setExpiryDate(rs.getString("expiryDate"));
                    cp.setQty(rs.getInt("qty"));
                    cp.setPackageID(rs.getInt("packageID"));
                    cp.setCompID(rs.getInt("compID"));
                    cp.setPackageName(rs.getString("packageName"));
                    cp.setCompName(rs.getString("compName"));
                    list.add(cp);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public boolean assignPackageToCompany(CompanyPackage cp) {
        String sql = "INSERT INTO companyPackage (compAcc, accUsername, startDate, expiryDate, qty, packageID, compID) " +
                     "VALUES (?, ?, TO_DATE(?, 'YYYY-MM-DD'), TO_DATE(?, 'YYYY-MM-DD'), ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, cp.getCompAcc());
            ps.setString(2, cp.getAccUsername());
            ps.setString(3, cp.getStartDate());
            ps.setString(4, cp.getExpiryDate());
            ps.setInt(5, cp.getQty());
            ps.setInt(6, cp.getPackageID());
            ps.setInt(7, cp.getCompID());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
}