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
        String sql = "SELECT * FROM company ORDER BY compid ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Company c = new Company();
                c.setCompID(rs.getInt("compid"));
                c.setCompName(rs.getString("compname"));
                c.setCompNoPhone(rs.getString("compnophone"));
                c.setCompAddress(rs.getString("compaddress"));
                c.setContactPerson(rs.getString("contactperson"));
                c.setUserID(rs.getInt("userid"));
                list.add(c);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<Company> searchCompanies(String keyword) {
        List<Company> list = new ArrayList<>();
        String sql = "SELECT * FROM company WHERE LOWER(compname) LIKE ? ORDER BY compid ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, "%" + keyword.toLowerCase() + "%");
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Company c = new Company();
                    c.setCompID(rs.getInt("compid"));
                    c.setCompName(rs.getString("compname"));
                    c.setCompNoPhone(rs.getString("compnophone"));
                    c.setCompAddress(rs.getString("compaddress"));
                    c.setContactPerson(rs.getString("contactperson"));
                    c.setUserID(rs.getInt("userid"));
                    list.add(c);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public Company getCompanyById(int compID) {
        String sql = "SELECT * FROM company WHERE compid = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, compID);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Company c = new Company();
                    c.setCompID(rs.getInt("compid"));
                    c.setCompName(rs.getString("compname"));
                    c.setCompNoPhone(rs.getString("compnophone"));
                    c.setCompAddress(rs.getString("compaddress"));
                    c.setContactPerson(rs.getString("contactperson"));
                    c.setUserID(rs.getInt("userid"));
                    return c;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public boolean addCompany(Company c) {
        String sql = "INSERT INTO company (compname, compnophone, compaddress, contactperson, userid) VALUES (?, ?, ?, ?, ?)";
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

    // Simpan Company + CompanyPackage serentak dalam 1 transaksi PostgreSQL
    public boolean addCompanyAndPackage(Company c, CompanyPackage cp) {
        String sqlComp = "INSERT INTO company (compname, compnophone, compaddress, contactperson, userid) " +
                         "VALUES (?, ?, ?, ?, ?)";
        String sqlPkg  = "INSERT INTO companypackage (compacc, accusername, startdate, expirydate, qty, packageid, compid) " +
                         "VALUES (?, ?, TO_DATE(?, 'YYYY-MM-DD'), TO_DATE(?, 'YYYY-MM-DD'), ?, ?, ?)";

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try (PreparedStatement ps1 = conn.prepareStatement(sqlComp, new String[]{"compid"})) {
                ps1.setString(1, c.getCompName());
                ps1.setString(2, c.getCompNoPhone());
                ps1.setString(3, c.getCompAddress());
                ps1.setString(4, c.getContactPerson());
                ps1.setInt(5, c.getUserID());
                ps1.executeUpdate();

                int generatedCompID = 0;
                try (ResultSet keys = ps1.getGeneratedKeys()) {
                    if (keys.next()) {
                        generatedCompID = keys.getInt(1);
                    }
                }

                try (PreparedStatement ps2 = conn.prepareStatement(sqlPkg)) {
                    ps2.setString(1, cp.getCompAcc());
                    ps2.setString(2, cp.getAccUsername());
                    ps2.setString(3, cp.getStartDate());
                    ps2.setString(4, cp.getExpiryDate());
                    ps2.setInt(5, cp.getQty());
                    ps2.setInt(6, cp.getPackageID());
                    ps2.setInt(7, generatedCompID);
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

    public boolean updateCompany(Company c) {
        String sql = "UPDATE company SET compname = ?, compnophone = ?, compaddress = ?, contactperson = ? WHERE compid = ?";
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
        String sql = "SELECT cp.companypackageid, cp.compacc, cp.accusername, " +
                     "TO_CHAR(cp.startdate, 'YYYY-MM-DD') AS startdate, " +
                     "TO_CHAR(cp.expirydate, 'YYYY-MM-DD') AS expirydate, " +
                     "cp.qty, cp.packageid, cp.compid, p.packagename, c.compname " +
                     "FROM companypackage cp " +
                     "JOIN package p ON cp.packageid = p.packageid " +
                     "JOIN company c ON cp.compid = c.compid " +
                     "ORDER BY cp.companypackageid ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                CompanyPackage cp = new CompanyPackage();
                cp.setCompanyPackageID(rs.getInt("companypackageid"));
                cp.setCompAcc(rs.getString("compacc"));
                cp.setAccUsername(rs.getString("accusername"));
                cp.setStartDate(rs.getString("startdate"));
                cp.setExpiryDate(rs.getString("expirydate"));
                cp.setQty(rs.getInt("qty"));
                cp.setPackageID(rs.getInt("packageid"));
                cp.setCompID(rs.getInt("compid"));
                cp.setPackageName(rs.getString("packagename"));
                cp.setCompName(rs.getString("compname"));
                list.add(cp);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<CompanyPackage> getCompanyPackagesByCompId(int compID) {
        List<CompanyPackage> list = new ArrayList<>();
        String sql = "SELECT cp.companypackageid, cp.compacc, cp.accusername, " +
                     "TO_CHAR(cp.startdate, 'YYYY-MM-DD') AS startdate, " +
                     "TO_CHAR(cp.expirydate, 'YYYY-MM-DD') AS expirydate, " +
                     "cp.qty, cp.packageid, cp.compid, p.packagename, c.compname " +
                     "FROM companypackage cp " +
                     "JOIN package p ON cp.packageid = p.packageid " +
                     "JOIN company c ON cp.compid = c.compid " +
                     "WHERE cp.compid = ? " +
                     "ORDER BY cp.companypackageid ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, compID);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    CompanyPackage cp = new CompanyPackage();
                    cp.setCompanyPackageID(rs.getInt("companypackageid"));
                    cp.setCompAcc(rs.getString("compacc"));
                    cp.setAccUsername(rs.getString("accusername"));
                    cp.setStartDate(rs.getString("startdate"));
                    cp.setExpiryDate(rs.getString("expirydate"));
                    cp.setQty(rs.getInt("qty"));
                    cp.setPackageID(rs.getInt("packageid"));
                    cp.setCompID(rs.getInt("compid"));
                    cp.setPackageName(rs.getString("packagename"));
                    cp.setCompName(rs.getString("compname"));
                    list.add(cp);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public boolean assignPackageToCompany(CompanyPackage cp) {
        String sql = "INSERT INTO companypackage (compacc, accusername, startdate, expirydate, qty, packageid, compid) " +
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