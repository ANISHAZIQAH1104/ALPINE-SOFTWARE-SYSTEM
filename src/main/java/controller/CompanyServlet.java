package controller;

import dao.CompanyDAO;
import dao.PackageDAO;
import model.Company;
import model.CompanyPackage;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.List;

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

        String action = request.getParameter("action");

        if ("addForm".equals(action)) {
            request.setAttribute("packageList", packageDAO.getAllPackages());
            request.getRequestDispatcher("/Admin/addFormComp.jsp").forward(request, response);
            return;
        } else if ("view".equals(action)) {
            int compID = Integer.parseInt(request.getParameter("id"));
            request.setAttribute("company", companyDAO.getCompanyById(compID));
            request.setAttribute("companyPackageList", companyDAO.getCompanyPackagesByCompId(compID));
            request.setAttribute("packageList", packageDAO.getAllPackages());
            request.getRequestDispatcher("/Admin/viewCompany.jsp").forward(request, response);
            return;
        } else if ("edit".equals(action)) {
            int compID = Integer.parseInt(request.getParameter("id"));
            request.setAttribute("company", companyDAO.getCompanyById(compID));
            request.getRequestDispatcher("/Admin/editCompanyPack.jsp").forward(request, response);
            return;
        } else if ("viewAccounts".equals(action)) {
            int compID = Integer.parseInt(request.getParameter("id"));
            request.setAttribute("company", companyDAO.getCompanyById(compID));
            request.setAttribute("companyPackageList", companyDAO.getCompanyPackagesByCompId(compID));
            request.getRequestDispatcher("/Admin/viewAccounts.jsp").forward(request, response);
            return;
        }

        String search = request.getParameter("search");
        List<Company> companyList = (search != null && !search.trim().isEmpty())
                ? companyDAO.searchCompanies(search.trim())
                : companyDAO.getAllCompanies();

        request.setAttribute("companyList", companyList);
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
            response.sendRedirect(request.getContextPath() + "/CompanyServlet?msg=Company+added+successfully");
            return;
        } else if ("updateCompany".equals(action)) {
            Company c = new Company();
            c.setCompID(Integer.parseInt(request.getParameter("compID")));
            c.setCompName(request.getParameter("compName"));
            c.setCompNoPhone(request.getParameter("compNoPhone"));
            c.setCompAddress(request.getParameter("compAddress"));
            c.setContactPerson(request.getParameter("contactPerson"));
            companyDAO.updateCompany(c);
            response.sendRedirect(request.getContextPath() + "/CompanyServlet?msg=Company+details+updated+successfully");
            return;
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
            response.sendRedirect(request.getContextPath() + "/CompanyServlet?msg=Package+assigned+successfully");
            return;
        }

        response.sendRedirect(request.getContextPath() + "/CompanyServlet");
    }
}