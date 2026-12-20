package dao;

import db.DBConnection;
import model.Category;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class CategoryDAO {

    public String generateCategoryID() {
        String sql = "SELECT categoryid FROM category ORDER BY categoryid DESC LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                String lastID = rs.getString("categoryid"); // contoh: CAT001
                if (lastID != null && lastID.startsWith("CAT")) {
                    int num = Integer.parseInt(lastID.substring(3));
                    return String.format("CAT%03d", num + 1);
                }
            }
        } catch (SQLException | NumberFormatException e) {
            e.printStackTrace();
        }
        return "CAT001";
    }

    public List<Category> getAllCategories() {
        List<Category> list = new ArrayList<>();
        String sql = "SELECT categoryid, categoryname, categorydescription FROM category ORDER BY categoryid ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Category c = new Category();
                c.setCategoryID(rs.getString("categoryid"));
                c.setCategoryName(rs.getString("categoryname"));
                c.setCategoryDescription(rs.getString("categorydescription"));
                list.add(c);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public boolean addCategory(Category c) {
        String sql = "INSERT INTO category (categoryid, categoryname, categorydescription) VALUES (?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            String newCatID = (c.getCategoryID() != null && !c.getCategoryID().trim().isEmpty())
                    ? c.getCategoryID()
                    : generateCategoryID();
            c.setCategoryID(newCatID);

            ps.setString(1, newCatID);
            ps.setString(2, c.getCategoryName());
            ps.setString(3, c.getCategoryDescription());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean updateCategory(Category c) {
        String sql = "UPDATE category SET categoryname = ?, categorydescription = ? WHERE categoryid = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, c.getCategoryName());
            ps.setString(2, c.getCategoryDescription());
            ps.setString(3, c.getCategoryID());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean deleteCategory(String categoryID) {
        String sql = "DELETE FROM category WHERE categoryid = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, categoryID);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
}