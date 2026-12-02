package controller;

import dao.CompanyDAO;
import dao.PackageDAO;
import model.Company;
import model.CompanyPackage;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet("/CompanyServlet")
public class CompanyServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final CompanyDAO companyDAO = new CompanyDAO();
    private final PackageDAO packageDAO = new PackageDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("username") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        request.setAttribute("companyList", companyDAO.getAllCompanies());
        request.setAttribute("companyPackageList", companyDAO.getAllCompanyPackages());
        request.setAttribute("packageList", packageDAO.getAllPackages());

        String role = (String) session.getAttribute("role");
        String target = "STAFF".equalsIgnoreCase(role) ? "/Staff/companyPack.jsp" : "/Admin/companyPack.jsp";
        request.getRequestDispatcher(target).forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(false);
        int userID = (session != null && session.getAttribute("userID") != null) ? (int) session.getAttribute("userID") : 1;
        String action = request.getParameter("action");

        if ("addCompany".equals(action)) {
            Company c = new Company();
            c.setCompName(request.getParameter("compName"));
            c.setCompNoPhone(request.getParameter("compNoPhone"));
            c.setCompAddress(request.getParameter("compAddress"));
            c.setContactPerson(request.getParameter("contactPerson"));
            c.setUserID(userID);
            companyDAO.addCompany(c);
        } else if ("assignPackage".equals(action)) {
            CompanyPackage cp = new CompanyPackage();
            cp.setCompAcc(request.getParameter("compAcc"));
            cp.setAccUsername(request.getParameter("accUsername"));
            cp.setStartDate(request.getParameter("startDate"));
            cp.setExpiryDate(request.getParameter("expiryDate"));
            cp.setQty(Integer.parseInt(request.getParameter("qty")));
            cp.setPackageID(Integer.parseInt(request.getParameter("packageID")));
            cp.setCompID(Integer.parseInt(request.getParameter("compID")));
            companyDAO.assignPackageToCompany(cp);
        }
        response.sendRedirect(request.getContextPath() + "/CompanyServlet");
    }
}