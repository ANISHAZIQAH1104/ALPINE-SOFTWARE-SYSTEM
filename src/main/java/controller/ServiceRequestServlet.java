package controller;

import dao.CategoryDAO;
import dao.CompanyDAO;
import dao.ServiceRequestDAO;
import dao.UserDAO;
import model.Category;
import model.FollowUpRequest;
import model.NewRequest;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.List;

@WebServlet("/ServiceRequestServlet")
public class ServiceRequestServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final ServiceRequestDAO srDAO = new ServiceRequestDAO();
    private final CompanyDAO companyDAO = new CompanyDAO();
    private final CategoryDAO categoryDAO = new CategoryDAO();
    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("username") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        boolean canManage = AuthServlet.isAdminLevel3(session);
        String folder = canManage ? "/Admin" : "/Staff";
        String action = request.getParameter("action");

        List<Category> categoryList = categoryDAO.getAllCategories();
        boolean hasCategories = (categoryList != null && !categoryList.isEmpty());

        if ("newForm".equals(action)) {
            if (!canManage) {
                response.sendError(HttpServletResponse.SC_FORBIDDEN, "Only Level 3 Admin can create new service requests.");
                return;
            }

            if (!hasCategories) {
                session.setAttribute("flashError", "Cannot create a Service Request because no Category exists yet. Please create at least one Category first.");
                response.sendRedirect(request.getContextPath() + "/ServiceRequestServlet");
                return;
            }

            request.setAttribute("requestList", srDAO.getAllRequests());
            request.setAttribute("companyPackageList", companyDAO.getAllCompanyPackages());
            request.setAttribute("categoryList", categoryList);
            request.setAttribute("staffList", userDAO.getAllUsers());

            String prevId = request.getParameter("prevId");
            if (prevId != null && !prevId.trim().isEmpty()) {
                request.setAttribute("prevServiceRequest", srDAO.getRequestById(prevId.trim()));
            }
            request.getRequestDispatcher(folder + "/addServiceRequest.jsp").forward(request, response);
            return;

        } else if ("view".equals(action)) {
            String idParam = request.getParameter("id");
            if (idParam != null && !idParam.trim().isEmpty()) {
                request.setAttribute("serviceRequest", srDAO.getRequestById(idParam.trim()));
                request.setAttribute("staffList", userDAO.getAllUsers());
                request.getRequestDispatcher(folder + "/viewServiceRequest.jsp").forward(request, response);
                return;
            }
        }

        request.setAttribute("hasCategories", hasCategories);
        request.setAttribute("requestList", srDAO.getAllRequests());
        request.getRequestDispatcher(folder + "/serviceRequest.jsp").forward(request, response);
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

        String userID = String.valueOf(session.getAttribute("userID"));
        String username = String.valueOf(session.getAttribute("username"));
        String action = request.getParameter("action");

        // --- TINDAKAN STAFF: ACCEPT TASK / COMPLETE TASK ---
        if ("acceptTask".equals(action)) {
            String requestID = request.getParameter("requestID");
            if (requestID == null || requestID.trim().isEmpty()) {
                requestID = request.getParameter("srId");
            }
            if (requestID != null && !requestID.trim().isEmpty()) {
                srDAO.updateRequest(requestID.trim(), username, "IN PROCESS", "");
                response.sendRedirect(request.getContextPath() + "/ServiceRequestServlet?action=view&id=" + requestID.trim() + "&msg=Task+accepted.+Status+updated+to+IN+PROCESS");
                return;
            }
            response.sendRedirect(request.getContextPath() + "/ServiceRequestServlet");
            return;
        }

        if ("completeTask".equals(action)) {
            String requestID = request.getParameter("requestID");
            if (requestID == null || requestID.trim().isEmpty()) {
                requestID = request.getParameter("srId");
            }
            String proofFileName = request.getParameter("proofFileName");
            if (requestID != null && !requestID.trim().isEmpty()) {
                srDAO.updateRequest(requestID.trim(), username, "COMPLETED", proofFileName != null ? proofFileName.trim() : "");
                response.sendRedirect(request.getContextPath() + "/ServiceRequestServlet?action=view&id=" + requestID.trim() + "&msg=Task+completed+successfully");
                return;
            }
            response.sendRedirect(request.getContextPath() + "/ServiceRequestServlet");
            return;
        }

        // --- TINDAKAN ADMIN SAHAJA ---
        if (!AuthServlet.isAdminLevel3(session)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Only Level 3 Admin can create or modify service requests.");
            return;
        }

        if ("createNew".equals(action) || "createFollowUp".equals(action)) {
            List<Category> categoryList = categoryDAO.getAllCategories();
            if (categoryList == null || categoryList.isEmpty()) {
                session.setAttribute("flashError", "Service Request creation blocked: No Category exists in the database.");
                response.sendRedirect(request.getContextPath() + "/ServiceRequestServlet");
                return;
            }

            String categoryID = request.getParameter("categoryID");
            if (categoryID == null || categoryID.trim().isEmpty()) {
                session.setAttribute("flashError", "Service Request creation blocked: Please select a valid Category.");
                response.sendRedirect(request.getContextPath() + "/ServiceRequestServlet");
                return;
            }
            categoryID = categoryID.trim();

            boolean validCategory = false;
            for (Category c : categoryList) {
                if (categoryID.equals(c.getCategoryID())) {
                    validCategory = true;
                    break;
                }
            }

            if (!validCategory) {
                session.setAttribute("flashError", "Service Request creation blocked: Selected Category does not exist.");
                response.sendRedirect(request.getContextPath() + "/ServiceRequestServlet");
                return;
            }

            if ("createNew".equals(action)) {
                NewRequest nr = new NewRequest();
                nr.setRequestTitle(request.getParameter("requestTitle"));
                nr.setRequestRemark(request.getParameter("requestRemark"));
                nr.setAssignedTo(request.getParameter("assignedTo"));
                nr.setAssignLevel(Integer.parseInt(request.getParameter("assignLevel")));
                nr.setRequestEvidence(request.getParameter("requestEvidence"));
                nr.setCompanyPackageID(request.getParameter("companyPackageID"));
                nr.setCategoryID(categoryID);
                nr.setUserID(userID);
                nr.setPriorityLevel(request.getParameter("priorityLevel"));
                nr.setPreferredCompletionDate(request.getParameter("preferredCompletionDate"));
                srDAO.createNewRequest(nr);
                response.sendRedirect(request.getContextPath() + "/ServiceRequestServlet?msg=New+service+request+created");
                return;

            } else {
                FollowUpRequest fur = new FollowUpRequest();
                fur.setRequestTitle(request.getParameter("requestTitle"));
                fur.setRequestRemark(request.getParameter("requestRemark"));
                fur.setAssignedTo(request.getParameter("assignedTo"));
                fur.setAssignLevel(Integer.parseInt(request.getParameter("assignLevel")));
                fur.setRequestEvidence(request.getParameter("requestEvidence"));
                fur.setCompanyPackageID(request.getParameter("companyPackageID"));
                fur.setCategoryID(categoryID);
                fur.setUserID(userID);
                fur.setFollowUpCount(Integer.parseInt(request.getParameter("followUpCount")));
                fur.setFollowUpReason(request.getParameter("followUpReason"));
                srDAO.createFollowUpRequest(fur);
                response.sendRedirect(request.getContextPath() + "/ServiceRequestServlet?msg=Follow-up+request+created");
                return;
            }

        } else if ("updateSR".equals(action)) {
            String requestID = request.getParameter("requestID");
            String assignedTo = request.getParameter("assignedTo");
            String assignStatus = request.getParameter("assignStatus");
            String completionEvidence = request.getParameter("completionEvidence");
            srDAO.updateRequest(requestID, assignedTo, assignStatus, completionEvidence);
            response.sendRedirect(request.getContextPath() + "/ServiceRequestServlet?msg=Service+request+updated");
            return;
        }

        response.sendRedirect(request.getContextPath() + "/ServiceRequestServlet");
    }
}