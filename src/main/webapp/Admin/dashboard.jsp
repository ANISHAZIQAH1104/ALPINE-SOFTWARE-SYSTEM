<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*, java.time.*, java.time.format.*, java.net.URLEncoder" %>
<%!
    private String safeVal(String[] arr, int idx, String fallback) {
        if (arr != null && idx >= 0 && idx < arr.length && arr[idx] != null && !arr[idx].trim().isEmpty()) {
            return arr[idx].trim();
        }
        return fallback;
    }

    private String escHtml(String text) {
        if (text == null) return "";
        return text.replace("&", "&amp;")
                   .replace("<", "&lt;")
                   .replace(">", "&gt;")
                   .replace("\"", "&quot;")
                   .replace("'", "&#x27;");
    }
%>
<%
    String loggedUser = (String) session.getAttribute("username");
    if (loggedUser == null || loggedUser.trim().isEmpty()) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    // Pastikan sentiasa melalui DashboardServlet untuk data sebenar dari Oracle DB
    @SuppressWarnings("unchecked")
    List<String[]> srList = (List<String[]>) request.getAttribute("recentSrList");
    if (srList == null) {
        response.sendRedirect(request.getContextPath() + "/DashboardServlet");
        return;
    }

    LocalDate today = LocalDate.now();
    String todayHeader = today.format(DateTimeFormatter.ofPattern("EEEE, dd MMM yyyy", Locale.ENGLISH));

    int pendingCount  = request.getAttribute("pendingCount") != null ? (Integer) request.getAttribute("pendingCount") : 0;
    int followUpCount = request.getAttribute("followUpCount") != null ? (Integer) request.getAttribute("followUpCount") : 0;
    int inProcCount   = request.getAttribute("inProcCount") != null ? (Integer) request.getAttribute("inProcCount") : 0;
    int activeStaff   = request.getAttribute("activeStaffCount") != null ? (Integer) request.getAttribute("activeStaffCount") : 0;
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Admin Dashboard - Alpine Software Solutions</title>
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/css/companyPackage.css">
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/css/serviceRequest.css">
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/css/adminDashboard.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
</head>
<body>

    <jsp:include page="/includes/sidebar.jsp">
        <jsp:param name="activeMenu" value="dashboard" />
    </jsp:include>

    <main class="main-content">
        <div class="dash-wrapper">

            <!-- 1. SAPAAN & KONTEKS MASA -->
            <div class="dash-header">
                <div>
                    <h1 class="page-title" style="margin-bottom: 0;">HI, <%= escHtml(loggedUser) %>!</h1>
                    <p class="dash-sub">Here is today's operational overview for Alpine Software Solutions.</p>
                </div>
                <div class="dash-date-badge">
                    <i class="fa-regular fa-calendar-check" style="font-size: 15px;"></i>
                    <span><%= todayHeader %></span>
                </div>
            </div>

            <!-- 2. KPI CARDS -->
            <div class="kpi-grid">
                <a href="${pageContext.request.contextPath}/ServiceRequestServlet?status=PENDING" class="kpi-card">
                    <span style="display: block;">
                        <span class="kpi-label">Pending Requests</span>
                        <span class="kpi-num"><%= pendingCount %></span>
                    </span>
                    <span class="kpi-icon">
                        <i class="fa-solid fa-hourglass-half" style="font-size: 18px;"></i>
                    </span>
                </a>

                <a href="${pageContext.request.contextPath}/ServiceRequestServlet?status=FOLLOW+UP" class="kpi-card urgent">
                    <span style="display: block;">
                        <span class="kpi-label">Follow-Up Needed</span>
                        <span class="kpi-num"><%= followUpCount %></span>
                    </span>
                    <span class="kpi-icon">
                        <i class="fa-solid fa-rotate-right" style="font-size: 18px;"></i>
                    </span>
                </a>

                <a href="${pageContext.request.contextPath}/ServiceRequestServlet?status=IN+PROCESS" class="kpi-card">
                    <span style="display: block;">
                        <span class="kpi-label">In Process</span>
                        <span class="kpi-num"><%= inProcCount %></span>
                    </span>
                    <span class="kpi-icon">
                        <i class="fa-solid fa-gear" style="font-size: 18px;"></i>
                    </span>
                </a>

                <a href="${pageContext.request.contextPath}/StaffServlet" class="kpi-card">
                    <span style="display: block;">
                        <span class="kpi-label">Active Staff</span>
                        <span class="kpi-num"><%= activeStaff %></span>
                    </span>
                    <span class="kpi-icon">
                        <i class="fa-solid fa-users" style="font-size: 18px;"></i>
                    </span>
                </a>
            </div>

            <!-- 3. QUICK SHORTCUTS BAR -->
            <div class="shortcut-bar">
                <span class="shortcut-title">
                    <i class="fa-solid fa-bolt" style="font-size: 15px;"></i>
                    Quick Actions
                </span>
                <div class="shortcut-actions">
                    <a href="${pageContext.request.contextPath}/ServiceRequestServlet?action=addForm" class="btn-shortcut">
                        <i class="fa-solid fa-plus" style="font-size: 14px;"></i>
                        NEW SERVICE REQUEST
                    </a>
                    <a href="${pageContext.request.contextPath}/CompanyServlet?action=addForm" class="btn-shortcut secondary">
                        <i class="fa-regular fa-building" style="font-size: 15px;"></i>
                        NEW COMPANY PACKAGE
                    </a>
                </div>
            </div>

            <!-- 4. SENARAI SERVICE REQUEST TERKINI -->
            <div class="dash-section-head">
                <h2>RECENT &amp; PRIORITY SERVICE REQUESTS</h2>
                <a href="${pageContext.request.contextPath}/ServiceRequestServlet" class="btn-view-all">VIEW ALL</a>
            </div>

            <div class="sr-list-container">
                <div class="sr-grid-row sr-header-row dash-table-grid">
                    <span>COMPANY</span>
                    <span>TASK TITLE</span>
                    <span>REQUEST TYPE</span>
                    <span>DUE DATE</span>
                    <span>STATUS</span>
                    <span style="text-align: right;">ACTION</span>
                </div>

                <% if (srList.isEmpty()) { %>
                    <div style="text-align: center; padding: 28px; color: #4B5589; font-weight: 600;">
                        No service requests found in database.
                    </div>
                <% } else {
                    for (String[] sr : srList) {
                        String srIdVal      = safeVal(sr, 0, "-");
                        String titleVal     = safeVal(sr, 3, "-");
                        String reqTypeVal   = safeVal(sr, 5, "NEW REQUEST");
                        String statusVal    = safeVal(sr, 6, "PENDING");
                        String companyVal   = safeVal(sr, 7, "-");
                        String dueDateVal   = safeVal(sr, 9, safeVal(sr, 1, "-"));
                        boolean isFollowRow = "FOLLOW-UP REQUEST".equalsIgnoreCase(reqTypeVal) || "FOLLOW UP".equalsIgnoreCase(statusVal);

                        String badgeCss = "background-color: #FEF3C7; color: #B45309; border: 1px solid #F59E0B;";
                        if ("IN PROCESS".equalsIgnoreCase(statusVal)) badgeCss = "background-color: #DBEAFE; color: #1D4ED8; border: 1px solid #3B82F6;";
                        else if ("COMPLETED".equalsIgnoreCase(statusVal)) badgeCss = "background-color: #DCFCE7; color: #15803D; border: 1px solid #22C55E;";
                        else if (isFollowRow) badgeCss = "background-color: #FEE2E2; color: #B91C1C; border: 1.5px solid #EF4444;";
                %>
                <div class="sr-grid-row sr-data-row dash-table-grid">
                    <span style="font-weight: 700; color: #292678;"><%= escHtml(companyVal) %></span>
                    <span class="sr-title-cell"><%= escHtml(titleVal) %></span>
                    <span>
                        <span style="display: inline-block; background: rgba(255,255,255,0.75); color: <%= isFollowRow ? "#B91C1C" : "#292678" %>; border: 1px solid <%= isFollowRow ? "rgba(185,28,28,0.35)" : "rgba(41,38,120,0.25)" %>; padding: 3px 9px; border-radius: 10px; font-size: 10.5px; font-weight: 700; white-space: nowrap;">
                            <%= escHtml(reqTypeVal) %>
                        </span>
                    </span>
                    <span><%= escHtml(dueDateVal) %></span>
                    <span>
                        <span class="sr-status" style="<%= badgeCss %> white-space: nowrap;"><%= escHtml(statusVal) %></span>
                    </span>
                    <div style="text-align: right;">
                        <a href="${pageContext.request.contextPath}/ServiceRequestServlet?action=view&id=<%= URLEncoder.encode(srIdVal, "UTF-8") %>" class="btn-view-details">VIEW DETAILS</a>
                    </div>
                </div>
                <% } } %>
            </div>

        </div>
    </main>

</body>
</html>