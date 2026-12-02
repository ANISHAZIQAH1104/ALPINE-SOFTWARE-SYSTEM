package controller; // Tukar baris ini jika anda letak dalam package lain (contoh: servlet)

import java.io.IOException;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;

@WebFilter("/*")
public class DevBypassFilter implements Filter {

    // Tukar kepada false apabila mahu aktifkan semula skrin login
    private static final boolean BYPASS_LOGIN = true;

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        
        if (BYPASS_LOGIN && request instanceof HttpServletRequest) {
            HttpServletRequest req = (HttpServletRequest) request;
            HttpSession session = req.getSession(true);

            if (session.getAttribute("username") == null) {
                session.setAttribute("username", "admin_natra");
                session.setAttribute("role", "ADMIN"); // Tukar ke "STAFF" jika mahu uji paparan Staff
                session.setAttribute("userID", 1);
            }
        }
        chain.doFilter(request, response);
    }

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {}

    @Override
    public void destroy() {}
}