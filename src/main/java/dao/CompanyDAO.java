package dao;

import db.DBConnection;
import model.Company;
import model.CompanyPackage;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

public class CompanyDAO {

    public String generateCompID() {
        String sql = "SELECT compid FROM company ORDER BY compid DESC LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                String lastID = rs.getString("compid"); // contoh: CMP001
                if (lastID != null && lastID.startsWith("CMP")) {
                    int num = Integer.parseInt(lastID.substring(3));
                    return String.format("CMP%03d", num + 1);
                }
            }
        } catch (SQLException | NumberFormatException e) {
            e.printStackTrace();
        }
        return "CMP001";
    }

    private int getNextCompanyPackageNum(Connection conn) {
        String sql = "SELECT companypackageid FROM companypackage ORDER BY companypackageid DESC LIMIT 1";
        try (PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                String lastID = rs.getString("companypackageid"); // contoh: CP001
                if (lastID != null && lastID.startsWith("CP")) {
                    return Integer.parseInt(lastID.substring(2)) + 1;
                }
            }
        } catch (SQLException | NumberFormatException e) {
            e.printStackTrace();
        }
        return 1;
    }

    // Helper: Auto-increment kod akaun (cth: acckh001 + offset 1 -> acckh002)
    private String generateAccountCode(String baseCode, int offset) {
        if (baseCode == null || baseCode.trim().isEmpty()) return "";
        String code = baseCode.trim();
        Matcher m = Pattern.compile("^(.*?)(\\d+)$").matcher(code);
        if (m.matches()) {
            String prefix = m.group(1);
            String numStr = m.group(2);
            int num = Integer.parseInt(numStr) + offset;
            return prefix + String.format("%0" + numStr.length() + "d", num);
        }
        return code + String.format("%02d", offset + 1);
    }

    public List<Company> getAllCompanies() {
        List<Company> list = new ArrayList<>();
        String sql = "SELECT * FROM company ORDER BY compid ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Company c = new Company();
                c.setCompID(rs.getString("compid"));
                c.setCompName(rs.getString("compname"));
                c.setCompNoPhone(rs.getString("compnophone"));
                c.setCompAddress(rs.getString("compaddress"));
                c.setContactPerson(rs.getString("contactperson"));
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
                    c.setCompID(rs.getString("compid"));
                    c.setCompName(rs.getString("compname"));
                    c.setCompNoPhone(rs.getString("compnophone"));
                    c.setCompAddress(rs.getString("compaddress"));
                    c.setContactPerson(rs.getString("contactperson"));
                    list.add(c);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public Company getCompanyById(String compID) {
        String sql = "SELECT * FROM company WHERE compid = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, compID);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Company c = new Company();
                    c.setCompID(rs.getString("compid"));
                    c.setCompName(rs.getString("compname"));
                    c.setCompNoPhone(rs.getString("compnophone"));
                    c.setCompAddress(rs.getString("compaddress"));
                    c.setContactPerson(rs.getString("contactperson"));
                    return c;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public boolean addCompany(Company c) {
        String sql = "INSERT INTO company (compid, compname, compnophone, compaddress, contactperson) VALUES (?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            String newCompID = (c.getCompID() != null && !c.getCompID().trim().isEmpty())
                    ? c.getCompID()
                    : generateCompID();
            c.setCompID(newCompID);

            ps.setString(1, newCompID);
            ps.setString(2, c.getCompName());
            ps.setString(3, c.getCompNoPhone());
            ps.setString(4, c.getCompAddress());
            ps.setString(5, c.getContactPerson());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // Simpan Company + N baris CompanyPackage ikut Quantity dalam 1 transaksi PostgreSQL
    public boolean addCompanyAndPackage(Company c, CompanyPackage cp) {
        String sqlComp = "INSERT INTO company (compid, compname, compnophone, compaddress, contactperson) " +
                         "VALUES (?, ?, ?, ?, ?)";
        String sqlPkg  = "INSERT INTO companypackage (companypackageid, compacc, accusername, startdate, expirydate, qty, packageid, compid) " +
                         "VALUES (?, ?, ?, TO_DATE(?, 'YYYY-MM-DD'), TO_DATE(?, 'YYYY-MM-DD'), ?, ?, ?)";

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try {
                String newCompID = (c.getCompID() != null && !c.getCompID().trim().isEmpty())
                        ? c.getCompID()
                        : generateCompID();
                c.setCompID(newCompID);

                try (PreparedStatement ps1 = conn.prepareStatement(sqlComp)) {
                    ps1.setString(1, newCompID);
                    ps1.setString(2, c.getCompName());
                    ps1.setString(3, c.getCompNoPhone());
                    ps1.setString(4, c.getCompAddress());
                    ps1.setString(5, c.getContactPerson());
                    ps1.executeUpdate();
                }

                int totalQty = Math.max(1, cp.getQty());
                int nextCpNum = getNextCompanyPackageNum(conn);

                try (PreparedStatement ps2 = conn.prepareStatement(sqlPkg)) {
                    for (int i = 0; i < totalQty; i++) {
                        String newCpID = String.format("CP%03d", nextCpNum + i);
                        String accCode = generateAccountCode(cp.getCompAcc(), i);
                        String accUser = (i == 0) ? cp.getAccUsername() : "";

                        ps2.setString(1, newCpID);
                        ps2.setString(2, accCode);
                        ps2.setString(3, accUser);
                        ps2.setString(4, cp.getStartDate());
                        ps2.setString(5, cp.getExpiryDate());
                        ps2.setInt(6, 1);
                        ps2.setString(7, cp.getPackageID());
                        ps2.setString(8, newCompID);
                        ps2.addBatch();
                    }
                    ps2.executeBatch();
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
            ps.setString(5, c.getCompID());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // Kemaskini username bagi 1 baris companypackage (selaras dengan CompanyServlet)
    public boolean updateAccUsername(String companyPackageID, String accUsername) {
        String sql = "UPDATE companypackage SET accusername = ? WHERE companypackageid = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, accUsername != null ? accUsername.trim() : "");
            ps.setString(2, companyPackageID);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // RENEW ACCOUNT: Kemaskini startdate & expirydate tanpa tambah kolum baru
    public boolean renewAccount(String companyPackageID, String startDate, String expiryDate) {
        String sql = "UPDATE companypackage SET startdate = TO_DATE(?, 'YYYY-MM-DD'), expirydate = TO_DATE(?, 'YYYY-MM-DD') WHERE companypackageid = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, startDate);
            ps.setString(2, expiryDate);
            ps.setString(3, companyPackageID);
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
                cp.setCompanyPackageID(rs.getString("companypackageid"));
                cp.setCompAcc(rs.getString("compacc"));
                cp.setAccUsername(rs.getString("accusername"));
                cp.setStartDate(rs.getString("startdate"));
                cp.setExpiryDate(rs.getString("expirydate"));
                cp.setQty(rs.getInt("qty"));
                cp.setPackageID(rs.getString("packageid"));
                cp.setCompID(rs.getString("compid"));
                cp.setPackageName(rs.getString("packagename"));
                cp.setCompName(rs.getString("compname"));
                list.add(cp);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<CompanyPackage> getCompanyPackagesByCompId(String compID) {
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
            ps.setString(1, compID);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    CompanyPackage cp = new CompanyPackage();
                    cp.setCompanyPackageID(rs.getString("companypackageid"));
                    cp.setCompAcc(rs.getString("compacc"));
                    cp.setAccUsername(rs.getString("accusername"));
                    cp.setStartDate(rs.getString("startdate"));
                    cp.setExpiryDate(rs.getString("expirydate"));
                    cp.setQty(rs.getInt("qty"));
                    cp.setPackageID(rs.getString("packageid"));
                    cp.setCompID(rs.getString("compid"));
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

    // Untuk "Add Package" (company lama tambah pakej baru) — pun auto-generate ikut Quantity
    public boolean assignPackageToCompany(CompanyPackage cp) {
        String sql = "INSERT INTO companypackage (companypackageid, compacc, accusername, startdate, expirydate, qty, packageid, compid) " +
                     "VALUES (?, ?, ?, TO_DATE(?, 'YYYY-MM-DD'), TO_DATE(?, 'YYYY-MM-DD'), ?, ?, ?)";
        int totalQty = Math.max(1, cp.getQty());

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try {
                int nextCpNum = getNextCompanyPackageNum(conn);
                try (PreparedStatement ps = conn.prepareStatement(sql)) {
                    for (int i = 0; i < totalQty; i++) {
                        String newCpID = String.format("CP%03d", nextCpNum + i);
                        String accCode = generateAccountCode(cp.getCompAcc(), i);
                        String accUser = (i == 0) ? cp.getAccUsername() : "";

                        ps.setString(1, newCpID);
                        ps.setString(2, accCode);
                        ps.setString(3, accUser);
                        ps.setString(4, cp.getStartDate());
                        ps.setString(5, cp.getExpiryDate());
                        ps.setInt(6, 1);
                        ps.setString(7, cp.getPackageID());
                        ps.setString(8, cp.getCompID());
                        ps.addBatch();
                    }
                    ps.executeBatch();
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
}