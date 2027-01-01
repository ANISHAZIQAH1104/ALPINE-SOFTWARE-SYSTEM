package controller;

import dao.UserDAO;
import model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet("/StaffServlet")
public class StaffServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("username") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        request.setAttribute("staffList", userDAO.getAllUsers());
        String target = AuthServlet.isAdminLevel3(session)
                ? "/Admin/staff.jsp"
                : "/Staff/staff.jsp";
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

        if (!AuthServlet.isAdminLevel3(session)) {
            session.setAttribute("toastMsg", "Access Denied: Only Level 3 Admin can perform this action.");
            session.setAttribute("toastType", "error");
            response.sendRedirect(request.getContextPath() + "/StaffServlet");
            return;
        }

        String action = request.getParameter("action");

        if ("toggleStatus".equals(action)) {
            try {
                String userId = request.getParameter("userId");
                User targetUser = userDAO.getUserById(userId);
                if (targetUser != null) {
                    // Sekatan keselamatan: Primary Admin tidak boleh dinyahaktifkan
                    boolean isPrimaryAdmin = "USR001".equalsIgnoreCase(targetUser.getUserID())
                            || "admin".equalsIgnoreCase(targetUser.getUsername());
                    if (isPrimaryAdmin) {
                        session.setAttribute("toastMsg", "Action Denied: Primary Admin account cannot be deactivated.");
                        session.setAttribute("toastType", "error");
                        response.sendRedirect(request.getContextPath() + "/StaffServlet");
                        return;
                    }

                    String currentStatus = targetUser.getUserStatus();
                    String nextStatus = "INACTIVE".equalsIgnoreCase(currentStatus) ? "ACTIVE" : "INACTIVE";

                    if (userDAO.updateUserStatus(userId, nextStatus)) {
                        session.setAttribute("toastMsg", "Account " + targetUser.getUsername() + " updated to " + nextStatus + ".");
                        session.setAttribute("toastType", "success");
                    } else {
                        session.setAttribute("toastMsg", "Failed to update status: " + userDAO.lastError);
                        session.setAttribute("toastType", "error");
                    }
                }
            } catch (Exception e) {
                e.printStackTrace();
                session.setAttribute("toastMsg", "Error: " + e.getMessage());
                session.setAttribute("toastType", "error");
            }
            response.sendRedirect(request.getContextPath() + "/StaffServlet");
            return;
        }

        String adminID = (session.getAttribute("userID") != null)
                ? String.valueOf(session.getAttribute("userID"))
                : "USR001";

        String fullName = request.getParameter("fullName") != null ? request.getParameter("fullName").trim() : "";
        String email    = request.getParameter("email") != null ? request.getParameter("email").trim() : "";
        String phone    = request.getParameter("phone") != null ? request.getParameter("phone").trim() : "";

        String password = request.getParameter("password") != null
                ? request.getParameter("password").trim()
                : (request.getParameter("userPass") != null ? request.getParameter("userPass").trim() : "");

        String lvlParam = request.getParameter("assignLevel") != null
                ? request.getParameter("assignLevel")
                : request.getParameter("userLevel");

        int userLevel = 1;
        try {
            if (lvlParam != null && !lvlParam.trim().isEmpty()) {
                userLevel = Integer.parseInt(lvlParam.trim());
            }
        } catch (NumberFormatException ignored) {}

        if (fullName.isEmpty() || password.isEmpty()) {
            session.setAttribute("toastMsg", "Please fill in all required fields.");
            session.setAttribute("toastType", "error");
            response.sendRedirect(request.getContextPath() + "/StaffServlet");
            return;
        }

        String prefix = (userLevel == 3) ? "ADMIN_" : "STAFF_";

        String firstWord = fullName.split("\\s+")[0]
                .toUpperCase()
                .replaceAll("[^A-Z0-9]", "");
        if (firstWord.isEmpty()) {
            firstWord = "USER";
        }
        if (firstWord.length() > 10) {
            firstWord = firstWord.substring(0, 10);
        }

        String baseUsername = prefix + firstWord;
        String rawUser = baseUsername;
        int counter = 2;
        while (userDAO.usernameExists(rawUser)) {
            rawUser = baseUsername + counter;
            counter++;
        }

        String userRole = request.getParameter("userRole");
        if (userRole == null || userRole.trim().isEmpty()) {
            userRole = (userLevel == 3) ? "Admin" : "Staff";
        }

        User u = new User();
        u.setUsername(rawUser);
        u.setFullName(fullName);
        u.setUserPass(password);
        u.setUserRole(userRole);
        u.setUserEmail(email);
        u.setUserContact(phone);
        u.setUserLevel(userLevel);
        u.setAdminID(adminID);
        u.setUserStatus("ACTIVE");

        boolean added = userDAO.addUser(u);
        if (added) {
            session.setAttribute("toastMsg", "Staff account " + rawUser + " registered successfully!");
            session.setAttribute("toastType", "success");
        } else {
            session.setAttribute("toastMsg", "Failed to save: " + userDAO.lastError);
            session.setAttribute("toastType", "error");
        }

        response.sendRedirect(request.getContextPath() + "/StaffServlet");
    }
}
```[cite: 7]

*Save* dan *redeploy/restart* server — selepas ni, setiap kali Admin mendaftarkan akaun **Staff** atau **Admin** baharu, kolum `adminID` dalam jadual `"User"` akan terus merekodkan ID Admin yang menciptanya (kecuali Primary Admin `USR001` yang sedia ada dalam pangkalan data).