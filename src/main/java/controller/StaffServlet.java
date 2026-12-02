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
        Integer adminID = (session != null && session.getAttribute("userID") != null) ? (Integer) session.getAttribute("userID") : 1;

        User u = new User();
        u.setUsername(request.getParameter("username"));
        u.setUserPass(request.getParameter("userPass"));
        u.setUserRole(request.getParameter("userRole"));
        u.setUserContact(request.getParameter("userContact"));
        u.setUserLevel(Integer.parseInt(request.getParameter("userLevel")));
        u.setAdminID("Admin".equalsIgnoreCase(u.getUserRole()) ? null : adminID);

        userDAO.addUser(u);
        response.sendRedirect(request.getContextPath() + "/StaffServlet");
    }
}