package controller;

import dao.UserDAO;
import model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet("/ProfileServlet")
public class ProfileServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("username") == null || session.getAttribute("userID") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String userID = String.valueOf(session.getAttribute("userID"));
        User user = userDAO.getUserById(userID);
        if (user == null) {
            session.invalidate();
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        request.setAttribute("userProfile", user);

        String target = AuthServlet.isAdminLevel3(session)
                ? "/Admin/profile.jsp"
                : "/Staff/profile.jsp";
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

        String userID = String.valueOf(session.getAttribute("userID"));
        User currentUser = userDAO.getUserById(userID);
        if (currentUser == null) {
            session.invalidate();
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String action = request.getParameter("action");

        if ("changePassword".equals(action)) {
            String currentPw = request.getParameter("currentPassword");
            String newPw     = request.getParameter("userPass");
            String confirmPw = request.getParameter("confirmPassword");

            if (currentPw == null || !currentPw.equals(currentUser.getUserPass())) {
                request.setAttribute("errorMsg", "Current password is incorrect.");
                request.setAttribute("userProfile", currentUser);
                String target = AuthServlet.isAdminLevel3(session) ? "/Admin/profile.jsp" : "/Staff/profile.jsp";
                request.getRequestDispatcher(target).forward(request, response);
                return;
            }
            if (newPw == null || newPw.trim().length() < 6 || !newPw.equals(confirmPw)) {
                request.setAttribute("errorMsg", "New passwords do not match or are shorter than 6 characters.");
                request.setAttribute("userProfile", currentUser);
                String target = AuthServlet.isAdminLevel3(session) ? "/Admin/profile.jsp" : "/Staff/profile.jsp";
                request.getRequestDispatcher(target).forward(request, response);
                return;
            }

            userDAO.updateProfile(userID, currentUser.getUserContact(), currentUser.getUserEmail(), newPw);
            response.sendRedirect(request.getContextPath() + "/ProfileServlet?updated=1&tab=security");
            return;
        }

        // Default / updateProfile: kemas kini nombor telefon & emel, kekalkan kata laluan sedia ada
        String userContact = request.getParameter("userContact") != null
                ? request.getParameter("userContact").trim()
                : currentUser.getUserContact();
        String userEmail = request.getParameter("email") != null
                ? request.getParameter("email").trim()
                : currentUser.getUserEmail();
        String userPass = currentUser.getUserPass();

        userDAO.updateProfile(userID, userContact, userEmail, userPass);
        response.sendRedirect(request.getContextPath() + "/ProfileServlet?updated=1");
    }
}