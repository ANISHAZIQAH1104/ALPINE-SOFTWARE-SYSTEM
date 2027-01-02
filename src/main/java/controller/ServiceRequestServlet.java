package controller;

import dao.CategoryDAO;
import dao.CompanyDAO;
import dao.ServiceRequestDAO;
import dao.UserDAO;
import model.Category;
import model.FollowUpRequest;
import model.NewRequest;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.File;
import java.io.IOException;
import java.nio.file.Paths;
import java.util.ArrayList;
import java.util.List;

@WebServlet("/ServiceRequestServlet")
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024 * 2,  // 2MB
    maxFileSize       = 1024 * 1024 * 10, // 10MB setiap fail
    maxRequestSize    = 1024 * 1024 * 50  // 50MB jumlah semua fail
)
public class ServiceRequestServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final ServiceRequestDAO srDAO = new ServiceRequestDAO();
    private final CompanyDAO companyDAO = new CompanyDAO();
    private final CategoryDAO categoryDAO = new CategoryDAO();
    private final UserDAO userDAO = new UserDAO();

    // Helper: simpan banyak fail (PDF / imej / dokumen) ke folder /uploads
    private String saveMultipleFiles(HttpServletRequest request, String partName)
            throws IOException, ServletException {
        String contentType = request.getContentType();
        if (contentType == null || !contentType.toLowerCase().startsWith("multipart/")) {
            return "";
        }

        String uploadDirPath = getServletContext().getRealPath("") + File.separator + "uploads";
        File uploadDir = new File(uploadDirPath);
        if (!uploadDir.exists()) {
            uploadDir.mkdirs();
        }

        List<String> savedNames = new ArrayList<>();
        for (Part part : request.getParts()) {
            if (partName.equals(part.getName()) && part.getSize() > 0) {
                String submittedName = part.getSubmittedFileName();
                if (submittedName != null && !submittedName.trim().isEmpty()) {
                    String cleanName = Paths.get(submittedName).getFileName().toString();
                    String uniqueName = System.currentTimeMillis() + "_" + cleanName;
                    part.write(uploadDirPath + File.separator + uniqueName);
                    savedNames.add(uniqueName);
                }
            }
        }
        return String.join(", ", savedNames);
    }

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

            // Terima banyak fail bukti daripada staff (jika form multipart)
            String proofFiles = saveMultipleFiles(request, "completionEvidenceFiles");
            if (proofFiles.isEmpty()) {
                String fallback = request.getParameter("proofFileName");
                proofFiles = fallback != null ? fallback.trim() : "";
            }

            if (requestID != null && !requestID.trim().isEmpty()) {
                srDAO.updateRequest(requestID.trim(), username, "COMPLETED", proofFiles);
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

            // Simpan banyak fail Request Evidence (PDF / imej / dokumen)
            String evidenceFiles = saveMultipleFiles(request, "requestEvidenceFiles");
            if (evidenceFiles.isEmpty()) {
                String fallbackEv = request.getParameter("requestEvidence");
                evidenceFiles = fallbackEv != null ? fallbackEv.trim() : "";
            }

            if ("createNew".equals(action)) {
                NewRequest nr = new NewRequest();
                nr.setRequestTitle(request.getParameter("requestTitle"));
                nr.setRequestRemark(request.getParameter("requestRemark"));
                nr.setAssignedTo(request.getParameter("assignedTo"));
                nr.setAssignLevel(Integer.parseInt(request.getParameter("assignLevel")));
                nr.setRequestEvidence(evidenceFiles);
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
                fur.setRequestEvidence(evidenceFiles);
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

            // Admin hanya mengemas kini Request Evidence, bukan Completion Evidence staff.
            // Jika bahagian Edit Details tidak dibuka, medan tersebut tidak dihantar.
            String requestTitle = request.getParameter("requestTitle");
            String requestRemark = request.getParameter("requestRemark");
            String priorityLevel = request.getParameter("priorityLevel");
            String preferredCompletionDate = request.getParameter("preferredCompletionDate");
            String followUpReason = request.getParameter("followUpReason");

            String requestEvidence = saveMultipleFiles(request, "requestEvidenceFiles");

            // DAO mengekalkan Request Evidence asal jika tiada fail baharu.
            // Completion Evidence staff tidak disentuh.
            boolean updated = srDAO.updateRequestDetails(requestID, requestTitle, requestRemark,
                    assignedTo, assignStatus, requestEvidence, priorityLevel,
                    preferredCompletionDate, followUpReason);

            if (updated) {
                response.sendRedirect(request.getContextPath() + "/ServiceRequestServlet?msg=Service+request+updated");
            } else {
                session.setAttribute("flashError", "Failed to update service request.");
                response.sendRedirect(request.getContextPath() + "/ServiceRequestServlet");
            }
            return;
        }

        response.sendRedirect(request.getContextPath() + "/ServiceRequestServlet");
    }
}