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
                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round">
                        <rect x="3" y="4" width="18" height="18" rx="2" ry="2"></rect>
                        <line x1="16" y1="2" x2="16" y2="6"></line>
                        <line x1="8" y1="2" x2="8" y2="6"></line>
                        <line x1="3" y1="10" x2="21" y2="10"></line>
                        <polyline points="9 16 11 18 15 14"></polyline>
                    </svg>
                    <span><%= todayHeader %></span>
                </div>
            </div>

            <!-- 2. KPI CARDS -->
            <div class="kpi-grid">
                <a href="${pageContext.request.contextPath}/ServiceRequestServlet?status=PENDING" class="kpi-card">
                    <div>
                        <span class="kpi-label">Pending Requests</span>
                        <span class="kpi-num"><%= pendingCount %></span>
                    </div>
                    <div class="kpi-icon">
                        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round">
                            <path d="M5 22h14"></path>
                            <path d="M5 2h14"></path>
                            <path d="M17 22v-4.172a2 2 0 0 0-.586-1.414L12 12l-4.414 4.414A2 2 0 0 0 7 17.828V22"></path>
                            <path d="M7 2v4.172a2 2 0 0 0 .586 1.414L12 12l4.414-4.414A2 2 0 0 0 17 6.172V2"></path>
                        </svg>
                    </div>
                </a>

                <a href="${pageContext.request.contextPath}/ServiceRequestServlet?status=FOLLOW+UP" class="kpi-card urgent">
                    <div>
                        <span class="kpi-label">Follow-Up Needed</span>
                        <span class="kpi-num"><%= followUpCount %></span>
                    </div>
                    <div class="kpi-icon">
                        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round">
                            <polyline points="23 4 23 10 17 10"></polyline>
                            <path d="M20.49 15a9 9 0 1 1-2.12-9.36L23 10"></path>
                        </svg>
                    </div>
                </a>

                <a href="${pageContext.request.contextPath}/ServiceRequestServlet?status=IN+PROCESS" class="kpi-card">
                    <div>
                        <span class="kpi-label">In Process</span>
                        <span class="kpi-num"><%= inProcCount %></span>
                    </div>
                    <div class="kpi-icon">
                        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round">
                            <circle cx="12" cy="12" r="3"></circle>
                            <path d="M19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 0 1 0 2.83 2 2 0 0 1-2.83 0l-.06-.06a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 0 1-2 2 2 2 0 0 1-2-2v-.09A1.65 1.65 0 0 0 9 19.4a1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 0 1-2.83 0 2 2 0 0 1 0-2.83l.06-.06a1.65 1.65 0 0 0 .33-1.82 1.65 1.65 0 0 0-1.51-1H3a2 2 0 0 1-2-2 2 2 0 0 1 2-2h.09A1.65 1.65 0 0 0 4.6 9a1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 0 1 0-2.83 2 2 0 0 1 2.83 0l.06.06a1.65 1.65 0 0 0 1.82.33H9a1.65 1.65 0 0 0 1-1.51V3a2 2 0 0 1 2-2 2 2 0 0 1 2 2v.09a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 0 1 2.83 0 2 2 0 0 1 0 2.83l-.06.06a1.65 1.65 0 0 0-.33 1.82V9a1.65 1.65 0 0 0 1.51 1H21a2 2 0 0 1 2 2 2 2 0 0 1-2 2h-.09a1.65 1.65 0 0 0-1.51 1z"></path>
                        </svg>
                    </div>
                </a>

                <a href="${pageContext.request.contextPath}/StaffServlet" class="kpi-card">
                    <div>
                        <span class="kpi-label">Active Staff</span>
                        <span class="kpi-num"><%= activeStaff %></span>
                    </div>
                    <div class="kpi-icon">
                        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round">
                            <path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"></path>
                            <circle cx="9" cy="7" r="4"></circle>
                            <path d="M23 21v-2a4 4 0 0 0-3-3.87"></path>
                            <path d="M16 3.13a4 4 0 0 1 0 7.75"></path>
                        </svg>
                    </div>
                </a>
            </div>

            <!-- 3. QUICK SHORTCUTS BAR -->
            <div class="shortcut-bar">
                <span class="shortcut-title">
                    <svg width="16" height="16" viewBox="0 0 24 24" fill="currentColor">
                        <polygon points="13 2 3 14 12 14 11 22 21 10 12 10 13 2"></polygon>
                    </svg>
                    Quick Actions
                </span>
                <div class="shortcut-actions">
                    <a href="${pageContext.request.contextPath}/ServiceRequestServlet?action=addForm" class="btn-shortcut">
                        <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round">
                            <line x1="12" y1="5" x2="12" y2="19"></line>
                            <line x1="5" y1="12" x2="19" y2="12"></line>
                        </svg>
                        NEW SERVICE REQUEST
                    </a>
                    <a href="${pageContext.request.contextPath}/CompanyServlet?action=addForm" class="btn-shortcut secondary">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round">
                            <rect x="4" y="2" width="16" height="20" rx="2" ry="2"></rect>
                            <path d="M9 22v-4h6v4"></path>
                            <line x1="8" y1="6" x2="8.01" y2="6"></line>
                            <line x1="16" y1="6" x2="16.01" y2="6"></line>
                            <line x1="12" y1="6" x2="12.01" y2="6"></line>
                            <line x1="8" y1="10" x2="8.01" y2="10"></line>
                            <line x1="16" y1="10" x2="16.01" y2="10"></line>
                            <line x1="12" y1="10" x2="12.01" y2="10"></line>
                        </svg>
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