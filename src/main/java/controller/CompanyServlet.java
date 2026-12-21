package controller;

import dao.CompanyDAO;
import dao.PackageDAO;
import model.Company;
import model.CompanyPackage;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.net.URLEncoder;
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

        boolean canManage = AuthServlet.isAdminLevel3(session);
        String action = request.getParameter("action");

        if ("addForm".equals(action)) {
            if (!canManage) {
                response.sendError(HttpServletResponse.SC_FORBIDDEN, "Only Level 3 Admin can add companies.");
                return;
            }
            request.setAttribute("packageList", packageDAO.getAllPackages());
            String compIdParam = request.getParameter("companyId");
            if (compIdParam == null) compIdParam = request.getParameter("compID");
            if (compIdParam != null && !compIdParam.trim().isEmpty()) {
                request.setAttribute("company", companyDAO.getCompanyById(compIdParam.trim()));
            }
            request.getRequestDispatcher("/Admin/addFormComp.jsp").forward(request, response);
            return;

        } else if ("edit".equals(action)) {
            if (!canManage) {
                response.sendError(HttpServletResponse.SC_FORBIDDEN, "Only Level 3 Admin can edit companies.");
                return;
            }
            String compID = request.getParameter("id");
            request.setAttribute("company", companyDAO.getCompanyById(compID));
            request.getRequestDispatcher("/Admin/editCompanyPack.jsp").forward(request, response);
            return;

        } else if ("view".equals(action)) {
            String compID = request.getParameter("id");
            request.setAttribute("company", companyDAO.getCompanyById(compID));
            request.setAttribute("companyPackageList", companyDAO.getCompanyPackagesByCompId(compID));
            request.setAttribute("packageList", packageDAO.getAllPackages());
            String viewTarget = canManage ? "/Admin/viewCompany.jsp" : "/Staff/viewCompany.jsp";
            request.getRequestDispatcher(viewTarget).forward(request, response);
            return;

        } else if ("viewAccounts".equals(action)) {
            String compID = request.getParameter("id");
            request.setAttribute("company", companyDAO.getCompanyById(compID));
            request.setAttribute("companyPackageList", companyDAO.getCompanyPackagesByCompId(compID));
            String accTarget = canManage ? "/Admin/viewAccounts.jsp" : "/Staff/viewAccounts.jsp";
            request.getRequestDispatcher(accTarget).forward(request, response);
            return;
        }

        String search = request.getParameter("search");
        List<Company> companyList = (search != null && !search.trim().isEmpty())
                ? companyDAO.searchCompanies(search.trim())
                : companyDAO.getAllCompanies();

        request.setAttribute("companyList", companyList);
        request.setAttribute("companyPackageList", companyDAO.getAllCompanyPackages());
        request.setAttribute("packageList", packageDAO.getAllPackages());

        String target = canManage ? "/Admin/companyPack.jsp" : "/Staff/companyPack.jsp";
        request.getRequestDispatcher(target).forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("username") == null || session.getAttribute("userID") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        if (!AuthServlet.isAdminLevel3(session)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Only Level 3 Admin can modify company records.");
            return;
        }

        String action = request.getParameter("action");

        if ("addCompanyAndPackage".equals(action)) {
            Company c = new Company();
            c.setCompName(request.getParameter("compName"));
            c.setCompNoPhone(request.getParameter("compNoPhone"));
            c.setCompAddress(request.getParameter("compAddress"));
            c.setContactPerson(request.getParameter("contactPerson"));

            String expDate = request.getParameter("expiredDate");
            if (expDate == null || expDate.trim().isEmpty()) expDate = request.getParameter("expiryDate");

            String qtyParam = request.getParameter("quantity");
            if (qtyParam == null || qtyParam.trim().isEmpty()) qtyParam = request.getParameter("qty");

            CompanyPackage cp = new CompanyPackage();
            cp.setCompAcc(request.getParameter("compAcc"));
            cp.setAccUsername(request.getParameter("accUsername"));
            cp.setStartDate(request.getParameter("startDate"));
            cp.setExpiryDate(expDate);
            cp.setQty(Integer.parseInt(qtyParam));
            cp.setPackageID(request.getParameter("packageID"));

            boolean ok = companyDAO.addCompanyAndPackage(c, cp);
            response.sendRedirect(request.getContextPath() + "/CompanyServlet?" +
                    (ok ? "msg=Company+and+package+added+successfully" : "error=Failed+to+add+company+and+package"));
            return;

        } else if ("addPackage".equals(action) || "assignPackage".equals(action)) {
            String expDate = request.getParameter("expiredDate");
            if (expDate == null || expDate.trim().isEmpty()) expDate = request.getParameter("expiryDate");

            String qtyParam = request.getParameter("quantity");
            if (qtyParam == null || qtyParam.trim().isEmpty()) qtyParam = request.getParameter("qty");

            CompanyPackage cp = new CompanyPackage();
            cp.setCompAcc(request.getParameter("compAcc"));
            cp.setAccUsername(request.getParameter("accUsername"));
            cp.setStartDate(request.getParameter("startDate"));
            cp.setExpiryDate(expDate);
            cp.setQty(Integer.parseInt(qtyParam));
            cp.setPackageID(request.getParameter("packageID"));
            cp.setCompID(request.getParameter("compID"));

            boolean ok = companyDAO.assignPackageToCompany(cp);
            if ("addPackage".equals(action)) {
                response.sendRedirect(request.getContextPath() + "/CompanyServlet?action=view&id=" + cp.getCompID() +
                        (ok ? "&msg=Package+added+successfully" : "&error=Failed+to+add+package"));
            } else {
                response.sendRedirect(request.getContextPath() + "/CompanyServlet?" +
                        (ok ? "msg=Package+assigned+successfully" : "error=Failed+to+assign+package"));
            }
            return;

        } else if ("addCompany".equals(action)) {
            Company c = new Company();
            c.setCompName(request.getParameter("compName"));
            c.setCompNoPhone(request.getParameter("compNoPhone"));
            c.setCompAddress(request.getParameter("compAddress"));
            c.setContactPerson(request.getParameter("contactPerson"));
            companyDAO.addCompany(c);
            response.sendRedirect(request.getContextPath() + "/CompanyServlet?msg=Company+added+successfully");
            return;

        } else if ("updateCompany".equals(action)) {
            Company c = new Company();
            c.setCompID(request.getParameter("compID"));
            c.setCompName(request.getParameter("compName"));
            c.setCompNoPhone(request.getParameter("compNoPhone"));
            c.setCompAddress(request.getParameter("compAddress"));
            c.setContactPerson(request.getParameter("contactPerson"));
            companyDAO.updateCompany(c);
            response.sendRedirect(request.getContextPath() + "/CompanyServlet?msg=Company+details+updated+successfully");
            return;

        } else if ("updateAccUsername".equals(action)) {
            String companyPackageID = request.getParameter("companyPackageID");
            String accUsername      = request.getParameter("accUsername");

            if (companyPackageID == null || companyPackageID.trim().isEmpty()
                    || accUsername == null || accUsername.trim().isEmpty()) {
                response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                response.setContentType("text/plain; charset=UTF-8");
                response.getWriter().write("Missing companyPackageID or accUsername");
                return;
            }

            boolean ok = companyDAO.updateAccUsername(companyPackageID.trim(), accUsername.trim());

            response.setContentType("text/plain; charset=UTF-8");
            if (ok) {
                response.setStatus(HttpServletResponse.SC_OK);
                response.getWriter().write("OK");
            } else {
                response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
                response.getWriter().write("Database update returned false");
            }
            return;

        } else if ("renewAccount".equals(action)) {
            String cpId       = request.getParameter("companyPackageID");
            String compID     = request.getParameter("compID");
            String startDate  = request.getParameter("startDate");
            String expiryDate = request.getParameter("expiryDate");

            boolean ok = companyDAO.renewAccount(cpId, startDate, expiryDate);
            String msg = ok ? "Account renewed successfully!" : "Failed to renew account.";
            response.sendRedirect(request.getContextPath() + "/CompanyServlet?action=view&id="
                    + URLEncoder.encode(compID != null ? compID : "", "UTF-8")
                    + "&" + (ok ? "msg=" : "error=") + URLEncoder.encode(msg, "UTF-8"));
            return;
        }

        response.sendRedirect(request.getContextPath() + "/CompanyServlet");
    }
}