package controller;

import dao.DashboardDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.Collections;
import java.util.List;

@WebServlet("/DashboardServlet")
public class DashboardServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final DashboardDAO dashboardDAO = new DashboardDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("username") == null || session.getAttribute("userID") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        boolean isAdmin = AuthServlet.isAdminLevel3(session);

        if (isAdmin) {
            int pendingCount  = dashboardDAO.countServiceRequestsByStatus("PENDING");
            int followUpCount = dashboardDAO.countServiceRequestsByStatus("FOLLOW UP")
                              + dashboardDAO.countServiceRequestsByStatus("FOLLOW-UP");
            int inProcCount   = dashboardDAO.countServiceRequestsByStatus("IN PROCESS");
            int activeStaff   = dashboardDAO.countActiveStaff();

            List<String[]> recentList = dashboardDAO.getRecentServiceRequests(5);
            if (recentList == null) {
                recentList = Collections.emptyList();
            }

            request.setAttribute("pendingCount", pendingCount);
            request.setAttribute("followUpCount", followUpCount);
            request.setAttribute("inProcCount", inProcCount);
            request.setAttribute("activeStaffCount", activeStaff);
            request.setAttribute("recentSrList", recentList);
        } else {
            Object userIdObj = session.getAttribute("userID");
            String username  = String.valueOf(session.getAttribute("username"));

            List<String[]> mySrList = dashboardDAO.getServiceRequestsByUser(userIdObj, username);
            if (mySrList == null) {
                mySrList = Collections.emptyList();
            }

            request.setAttribute("recentSrList", mySrList);
            request.setAttribute("serviceRequestList", mySrList);
        }

        String target = isAdmin
                ? "/Admin/dashboard.jsp"
                : "/Staff/dashboard.jsp";
        request.getRequestDispatcher(target).forward(request, response);
    }
}