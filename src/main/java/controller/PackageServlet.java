package controller;

import dao.PackageDAO;
import model.Package;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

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
        request.setAttribute("packageList", packageDAO.getAllPackages());
        String role = (String) session.getAttribute("role");
        String target = "STAFF".equalsIgnoreCase(role) ? "/Staff/package.jsp" : "/Admin/package.jsp";
        request.getRequestDispatcher(target).forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(false);
        int userID = (session != null && session.getAttribute("userID") != null) ? (int) session.getAttribute("userID") : 1;
        String action = request.getParameter("action");

        if ("add".equals(action)) {
            Package p = new Package();
            p.setPackageName(request.getParameter("packageName"));
            p.setPackagePrice(Double.parseDouble(request.getParameter("packagePrice")));
            p.setPackageDesc(request.getParameter("packageDesc"));
            p.setPackageStatus("ACTIVE");
            p.setDurationDays(Integer.parseInt(request.getParameter("durationDays")));
            p.setUserID(userID);
            packageDAO.addPackage(p);
        } else if ("update".equals(action)) {
            Package p = new Package();
            p.setPackageID(Integer.parseInt(request.getParameter("packageID")));
            p.setPackageName(request.getParameter("packageName"));
            p.setPackagePrice(Double.parseDouble(request.getParameter("packagePrice")));
            p.setPackageDesc(request.getParameter("packageDesc"));
            p.setPackageStatus(request.getParameter("packageStatus"));
            p.setDurationDays(Integer.parseInt(request.getParameter("durationDays")));
            packageDAO.updatePackage(p);
        }
        response.sendRedirect(request.getContextPath() + "/PackageServlet");
    }
}