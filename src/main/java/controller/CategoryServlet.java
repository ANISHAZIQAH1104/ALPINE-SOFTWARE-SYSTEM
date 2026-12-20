package controller;

import dao.CategoryDAO;
import model.Category;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.List;

@WebServlet(urlPatterns = {"/CategoryServlet", "/CategoryStaffServlet"})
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

        List<Category> categoryList = categoryDAO.getAllCategories();
        String nextId = categoryDAO.generateCategoryID();

        request.setAttribute("categoryList", categoryList);
        request.setAttribute("nextCategoryId", nextId);

        boolean canManage = AuthServlet.isAdminLevel3(session)
                && !request.getServletPath().equalsIgnoreCase("/CategoryStaffServlet");

        String target = canManage
                ? resolveJspPath(request, "/Admin/category.jsp", "/admin/category.jsp")
                : resolveJspPath(request, "/Staff/category.jsp", "/staff/category.jsp");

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
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Only Level 3 Admin can modify categories.");
            return;
        }

        String action = request.getParameter("action");

        if ("add".equals(action)) {
            String name = request.getParameter("categoryName");
            String desc = request.getParameter("categoryDesc");

            if (name != null && !name.trim().isEmpty()) {
                Category c = new Category();
                c.setCategoryName(name.trim());
                c.setCategoryDescription(desc != null ? desc.trim() : "");

                if (categoryDAO.addCategory(c)) {
                    session.setAttribute("successMessage", "Category added successfully!");
                }
            }

        } else if ("edit".equals(action)) {
            String idParam = request.getParameter("categoryId");
            String name = request.getParameter("categoryName");
            String desc = request.getParameter("categoryDesc");

            if (idParam != null && !idParam.trim().isEmpty() && name != null && !name.trim().isEmpty()) {
                Category c = new Category();
                c.setCategoryID(idParam.trim());
                c.setCategoryName(name.trim());
                c.setCategoryDescription(desc != null ? desc.trim() : "");

                if (categoryDAO.updateCategory(c)) {
                    session.setAttribute("successMessage", "Category updated successfully!");
                }
            }

        } else if ("delete".equals(action)) {
            String idParam = request.getParameter("categoryId");
            if (idParam != null && !idParam.trim().isEmpty()) {
                if (categoryDAO.deleteCategory(idParam.trim())) {
                    session.setAttribute("successMessage", "Category deleted successfully!");
                }
            }
        }

        response.sendRedirect(request.getContextPath() + "/CategoryServlet");
    }

    private String resolveJspPath(HttpServletRequest request, String primaryPath, String fallbackPath) {
        try {
            if (getServletContext().getResource(primaryPath) != null) {
                return primaryPath;
            }
            if (getServletContext().getResource(fallbackPath) != null) {
                return fallbackPath;
            }
        } catch (Exception ignored) {
        }
        return primaryPath;
    }
}