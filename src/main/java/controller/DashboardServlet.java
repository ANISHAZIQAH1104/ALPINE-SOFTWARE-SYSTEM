package controller;

import dao.DashboardDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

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

        int pendingCount  = dashboardDAO.countServiceRequestsByStatus("PENDING");
        int followUpCount = dashboardDAO.countServiceRequestsByStatus("FOLLOW UP")
                          + dashboardDAO.countServiceRequestsByStatus("FOLLOW-UP");
        int inProcCount   = dashboardDAO.countServiceRequestsByStatus("IN PROCESS");
        int activeStaff   = dashboardDAO.countActiveStaff();

        request.setAttribute("pendingCount", pendingCount);
        request.setAttribute("followUpCount", followUpCount);
        request.setAttribute("inProcCount", inProcCount);
        request.setAttribute("activeStaffCount", activeStaff);
        request.setAttribute("recentSrList", dashboardDAO.getRecentServiceRequests(5));

        String target = AuthServlet.isAdminLevel3(session)
                ? "/Admin/dashboard.jsp"
                : "/Staff/dashboard.jsp";
        request.getRequestDispatcher(target).forward(request, response);
    }
}