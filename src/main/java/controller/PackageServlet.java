package controller;

import dao.PackageDAO;
import model.Package;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.List;

@WebServlet("/PackageServlet")
public class PackageServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final PackageDAO packageDAO = new PackageDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("username") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        List<Package> packageList = packageDAO.getAllPackages();
        request.setAttribute("packageList", packageList);

        String role = (String) session.getAttribute("role");
        String target = "STAFF".equalsIgnoreCase(role) ? "/Staff/package.jsp" : "/Admin/package.jsp";
        request.getRequestDispatcher(target).forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("username") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String role = (String) session.getAttribute("role");
        if ("STAFF".equalsIgnoreCase(role)) {
            session.setAttribute("flashError", "You do not have permission to perform this action.");
            response.sendRedirect(request.getContextPath() + "/PackageServlet");
            return;
        }

        int userID = (session.getAttribute("userID") != null) ? (int) session.getAttribute("userID") : 1;
        String action = request.getParameter("action");

        try {
            if ("add".equals(action)) {
                String name = trimOrNull(request.getParameter("packageName"));
                String desc = trimOrNull(request.getParameter("packageDesc"));
                double price = Double.parseDouble(request.getParameter("packagePrice"));
                int durationDays = Integer.parseInt(request.getParameter("durationDays"));
                String status = "UNACTIVE".equals(request.getParameter("packageStatus")) ? "UNACTIVE" : "ACTIVE";

                if (name == null || desc == null || price < 0 || durationDays <= 0) {
                    session.setAttribute("flashError", "Please provide valid package details, price, and duration.");
                } else {
                    Package p = new Package();
                    p.setPackageName(name);
                    p.setPackagePrice(price);
                    p.setPackageDesc(desc);
                    p.setPackageStatus(status);
                    p.setDurationDays(durationDays);
                    p.setUserID(userID);

                    boolean ok = packageDAO.addPackage(p);
                    if (ok) {
                        session.setAttribute("flashSuccess", "Package \"" + name + "\" was added.");
                    } else {
                        session.setAttribute("flashError", "Failed to add package.");
                    }
                }
            } else if ("update".equals(action)) {
                int packageID = Integer.parseInt(request.getParameter("packageID"));
                String name = trimOrNull(request.getParameter("packageName"));
                String desc = trimOrNull(request.getParameter("packageDesc"));
                double price = Double.parseDouble(request.getParameter("packagePrice"));
                int durationDays = Integer.parseInt(request.getParameter("durationDays"));
                String status = "UNACTIVE".equals(request.getParameter("packageStatus")) ? "UNACTIVE" : "ACTIVE";

                if (name == null || desc == null || price < 0 || durationDays <= 0) {
                    session.setAttribute("flashError", "Please provide valid package details, price, and duration.");
                } else {
                    Package p = new Package();
                    p.setPackageID(packageID);
                    p.setPackageName(name);
                    p.setPackagePrice(price);
                    p.setPackageDesc(desc);
                    p.setPackageStatus(status);
                    p.setDurationDays(durationDays);

                    boolean ok = packageDAO.updatePackage(p);
                    if (ok) {
                        session.setAttribute("flashSuccess", "Package #" + packageID + " was updated.");
                    } else {
                        session.setAttribute("flashError", "Failed to update package #" + packageID + ".");
                    }
                }
            } else if ("delete".equals(action)) {
                int packageID = Integer.parseInt(request.getParameter("packageID"));
                boolean ok = packageDAO.deletePackage(packageID);
                if (ok) {
                    session.setAttribute("flashSuccess", "Package #" + packageID + " was deleted.");
                } else {
                    session.setAttribute("flashError", "Failed to delete package #" + packageID + ".");
                }
            }
        } catch (NumberFormatException e) {
            session.setAttribute("flashError", "Invalid number format for price, duration, or package ID.");
        }

        response.sendRedirect(request.getContextPath() + "/PackageServlet");
    }

    private String trimOrNull(String s) {
        if (s == null) return null;
        String t = s.trim();
        return t.isEmpty() ? null : t;
    }
}