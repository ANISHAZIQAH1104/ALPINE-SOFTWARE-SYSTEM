package controller;

import dao.CategoryDAO;
import model.Category;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet("/CategoryServlet")
public class CategoryServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final CategoryDAO categoryDAO = new CategoryDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("username") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        request.setAttribute("categoryList", categoryDAO.getAllCategories());
        String role = (String) session.getAttribute("role");
        String target = "STAFF".equalsIgnoreCase(role) ? "/Staff/category.jsp" : "/Admin/category.jsp";
        request.getRequestDispatcher(target).forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");
        if ("add".equals(action)) {
            Category c = new Category();
            c.setCategoryName(request.getParameter("categoryName"));
            c.setCategoryDesc(request.getParameter("categoryDesc"));
            categoryDAO.addCategory(c);
        } else if ("delete".equals(action)) {
            categoryDAO.deleteCategory(Integer.parseInt(request.getParameter("categoryID")));
        }
        response.sendRedirect(request.getContextPath() + "/CategoryServlet");
    }
}