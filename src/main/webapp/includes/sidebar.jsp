<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="controller.AuthServlet" %>
<%
    String loggedUser = (session != null) ? (String) session.getAttribute("username") : null;
    if (loggedUser == null || loggedUser.trim().isEmpty()) {
        if (!response.isCommitted()) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
        } else {
%>
            <script>window.location.replace('<%= request.getContextPath() %>/login.jsp');</script>
<%
        }
        return;
    }

    String activeMenu = request.getParameter("activeMenu");
    if (activeMenu == null) activeMenu = "";

    boolean isAdminLvl3 = AuthServlet.isAdminLevel3(session);
    String roleLabel = isAdminLvl3 ? "Administrator" : "Staff Account";
%>
<aside class="sidebar">
    <div>
        <div class="logo-box" style="text-align: center; padding: 20px 10px;">
            <img src="${pageContext.request.contextPath}/images/ALPINE%20LOGO.png" 
                 alt="Alpine Software Solutions" 
                 style="max-width: 170px; width: 100%; height: auto; display: inline-block;">
        </div>

        <ul class="nav-menu">
            <li>
                <a href="${pageContext.request.contextPath}/DashboardServlet" 
                   class="<%= "dashboard".equals(activeMenu) ? "active" : "" %>">DASHBOARD</a>
            </li>
            <li>
                <a href="${pageContext.request.contextPath}/CompanyServlet" 
                   class="<%= "company".equals(activeMenu) ? "active" : "" %>">COMPANY<br>MANAGEMENT</a>
            </li>
            <li>
                <a href="${pageContext.request.contextPath}/ServiceRequestServlet" 
                   class="<%= "service".equals(activeMenu) ? "active" : "" %>">SERVICE<br>REQUEST</a>
            </li>
            <li>
                <a href="${pageContext.request.contextPath}/CategoryServlet" 
                   class="<%= "category".equals(activeMenu) ? "active" : "" %>">CATEGORY</a>
            </li>
            <li>
                <a href="${pageContext.request.contextPath}/PackageServlet" 
                   class="<%= "package".equals(activeMenu) ? "active" : "" %>">PACKAGE</a>
            </li>
            <li>
                <a href="${pageContext.request.contextPath}/StaffServlet" 
                   class="<%= "staff".equals(activeMenu) ? "active" : "" %>">STAFF</a>
            </li>
        </ul>
    </div>

    <!-- BUTANG PROFIL & LOGOUT -->
    <div class="sidebar-footer" style="padding: 14px 16px; display: flex; flex-direction: column; gap: 8px;">
        <a href="${pageContext.request.contextPath}/ProfileServlet" 
           title="View My Profile"
           style="display: flex; align-items: center; gap: 12px; background-color: rgba(255, 255, 255, 0.14); border: 1.5px solid rgba(255, 255, 255, 0.25); border-radius: 16px; padding: 11px 14px; text-decoration: none; color: #FFFFFF; transition: all 0.2s ease;"
           onmouseover="this.style.backgroundColor='rgba(255, 255, 255, 0.24)'; this.style.transform='translateY(-1px)';"
           onmouseout="this.style.backgroundColor='rgba(255, 255, 255, 0.14)'; this.style.transform='translateY(0)';">
            
            <span style="width: 38px; height: 38px; border-radius: 50%; background-color: #C7D2FE; color: #292678; display: flex; align-items: center; justify-content: center; flex-shrink: 0;">
                <i class="fa-solid fa-user" style="font-size: 16px;"></i>
            </span>

            <span style="display: block; overflow: hidden; text-align: left; line-height: 1.25;">
                <span style="display: block; font-size: 12.5px; font-weight: 700; color: #FFFFFF; white-space: nowrap; overflow: hidden; text-overflow: ellipsis;">
                    <%= loggedUser %>
                </span>
                <span style="display: block; font-size: 10.5px; font-weight: 500; color: #C7D2FE;">
                    <%= roleLabel %> &bull; Profile
                </span>
            </span>
        </a>

        <a href="${pageContext.request.contextPath}/AuthServlet?action=logout"
           style="text-align: center; font-size: 11.5px; font-weight: 600; color: #FCA5A5; text-decoration: none; padding: 6px; border-radius: 10px; background-color: rgba(239, 68, 68, 0.15);">
            Sign Out
        </a>
    </div>
</aside>