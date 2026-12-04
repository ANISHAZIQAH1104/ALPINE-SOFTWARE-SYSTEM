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
        String role = (String) session.getAttribute("role");
        String target = "STAFF".equalsIgnoreCase(role) ? "/Staff/staff.jsp" : "/Admin/staff.jsp";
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

        String action = request.getParameter("action");

        if ("toggleStatus".equals(action)) {
            try {
                int userId = Integer.parseInt(request.getParameter("userId"));
                User targetUser = userDAO.getUserById(userId);
                if (targetUser != null) {
                    String nextRole;
                    if ("INACTIVE".equalsIgnoreCase(targetUser.getUserRole())) {
                        nextRole = (targetUser.getUserLevel() == 3) ? "ADMIN" : "STAFF";
                    } else {
                        nextRole = "INACTIVE";
                    }
                    userDAO.updateUserRole(userId, nextRole);
                    session.setAttribute("toastMsg", "Account " + targetUser.getUsername() + " updated to " + nextRole + ".");
                    session.setAttribute("toastType", "success");
                }
            } catch (Exception e) {
                e.printStackTrace();
                session.setAttribute("toastMsg", "Failed to update account status.");
                session.setAttribute("toastType", "error");
            }
            response.sendRedirect(request.getContextPath() + "/StaffServlet");
            return;
        }

        // Default / action = registerStaff
        Integer adminID = (session.getAttribute("userID") != null) ? (Integer) session.getAttribute("userID") : 1;

        String rawUser  = request.getParameter("username") != null ? request.getParameter("username").trim().toUpperCase() : "";
        String fullName = request.getParameter("fullName") != null ? request.getParameter("fullName").trim() : "";
        String email    = request.getParameter("email") != null ? request.getParameter("email").trim() : "";
        String phone    = request.getParameter("phone") != null ? request.getParameter("phone").trim() : "";

        // Sokong kedua-dua nama parameter sama ada dari borang baharu atau lama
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

        if (!rawUser.isEmpty() && !rawUser.startsWith("STAFF_") && !rawUser.startsWith("ADMIN_")) {
            rawUser = (userLevel == 3 ? "ADMIN_" : "STAFF_") + rawUser;
        }

        if (rawUser.isEmpty() || password.isEmpty()) {
            session.setAttribute("toastMsg", "Please fill in all required fields.");
            session.setAttribute("toastType", "error");
            response.sendRedirect(request.getContextPath() + "/StaffServlet");
            return;
        }

        if (userDAO.usernameExists(rawUser)) {
            session.setAttribute("toastMsg", "Username '" + rawUser + "' already exists in database.");
            session.setAttribute("toastType", "error");
            response.sendRedirect(request.getContextPath() + "/StaffServlet");
            return;
        }

        String userRole = request.getParameter("userRole");
        if (userRole == null || userRole.trim().isEmpty()) {
            userRole = (userLevel == 3) ? "ADMIN" : "STAFF";
        }

        String userContact = request.getParameter("userContact");
        if (userContact == null || userContact.trim().isEmpty()) {
            userContact = fullName;
            if (!email.isEmpty()) userContact += " | " + email;
            if (!phone.isEmpty()) userContact += " | " + phone;
        }

        User u = new User();
        u.setUsername(rawUser);
        u.setUserPass(password);
        u.setUserRole(userRole);
        u.setUserContact(userContact);
        u.setUserLevel(userLevel);
        u.setAdminID("ADMIN".equalsIgnoreCase(userRole) ? null : adminID);

        boolean added = userDAO.addUser(u);
        if (added) {
            session.setAttribute("toastMsg", "Staff account " + rawUser + " registered successfully!");
            session.setAttribute("toastType", "success");
        } else {
            session.setAttribute("toastMsg", "Failed to save staff account to database.");
            session.setAttribute("toastType", "error");
        }

        response.sendRedirect(request.getContextPath() + "/StaffServlet");
    }
}