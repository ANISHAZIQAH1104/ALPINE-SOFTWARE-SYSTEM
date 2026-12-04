package controller;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebFilter(urlPatterns = {"/Admin/*", "/Staff/*"})
public class AuthFilter implements Filter {

    @Override
    public void doFilter(ServletRequest req, ServletResponse res, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest request = (HttpServletRequest) req;
        HttpServletResponse response = (HttpServletResponse) res;
        HttpSession session = request.getSession(false);

        // 1. Jika tiada sesi atau belum log masuk (contohnya selepas redeploy), terus ke login.jsp
        if (session == null || session.getAttribute("username") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        // 2. Jika cuba buka folder /Admin/* tetapi bukan Admin Level 3, halang akses
        String uri = request.getRequestURI();
        if (uri.contains("/Admin/") && !AuthServlet.isAdminLevel3(session)) {
            response.sendRedirect(request.getContextPath() + "/Staff/dashboard.jsp");
            return;
        }

        chain.doFilter(req, res);
    }
}