package controller;

import dao.UserDAO;
import model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/AuthServlet")
public class AuthServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String username = request.getParameter("username");
        String password = request.getParameter("password");

        User user = userDAO.authenticate(username, password);

        if (user != null) {
            String role = (user.getUserRole() != null) ? user.getUserRole().trim().toUpperCase() : "STAFF";
            boolean isAdmin = "ADMIN".equals(role);
            int level = isAdmin ? 3 : user.getUserLevel();

            // Selaraskan objek user supaya ADMIN sentiasa dianggap Level 3 tanpa mengira userID
            user.setUserRole(role);
            user.setUserLevel(level);

            HttpSession session = request.getSession(true);
            session.setAttribute("loggedUser", user);
            session.setAttribute("userID", user.getUserID());
            session.setAttribute("username", user.getUsername());
            session.setAttribute("userRole", role);
            session.setAttribute("role", role);
            session.setAttribute("userLevel", level);

            response.sendRedirect(request.getContextPath() + "/DashboardServlet");
        } else {
            request.setAttribute("errorMsg", "Invalid username or password!");
            request.getRequestDispatcher("/login.jsp").forward(request, response);
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        if ("logout".equalsIgnoreCase(action)) {
            HttpSession session = request.getSession(false);
            if (session != null) {
                session.invalidate();
            }
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        response.sendRedirect(request.getContextPath() + "/login.jsp");
    }

    public static boolean isAdminLevel3(HttpSession session) {
        if (session == null) return false;

        Object roleObj = session.getAttribute("userRole") != null
                ? session.getAttribute("userRole")
                : session.getAttribute("role");
        Object lvlObj = session.getAttribute("userLevel");

        String role = (roleObj != null) ? roleObj.toString().trim() : "";
        if ("ADMIN".equalsIgnoreCase(role)) {
            return true;
        }

        int level = 0;
        if (lvlObj instanceof Integer) {
            level = (Integer) lvlObj;
        } else if (lvlObj != null) {
            try {
                level = Integer.parseInt(lvlObj.toString().trim());
            } catch (NumberFormatException ignored) {}
        }

        return level == 3;
    }
}