<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="controller.AuthServlet" %>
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
    String loggedUser = (session != null) ? (String) session.getAttribute("username") : null;
    if (loggedUser == null || loggedUser.trim().isEmpty()) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    if (!AuthServlet.isAdminLevel3(session)) {
        response.sendRedirect(request.getContextPath() + "/DashboardServlet");
        return;
    }

    // Pastikan sentiasa melalui DashboardServlet untuk data sebenar dari DB
    Object rawListObj = request.getAttribute("recentSrList");
    if (rawListObj == null) {
        response.sendRedirect(request.getContextPath() + "/DashboardServlet");
        return;
    }

    List<String[]> srList = new ArrayList<>();
    if (rawListObj instanceof List<?>) {
        for (Object item : (List<?>) rawListObj) {
            if (item instanceof String[]) {
                srList.add((String[]) item);
            }
        }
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
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/css/companyPackage.css?v=<%= System.currentTimeMillis() %>">
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/css/serviceRequest.css?v=<%= System.currentTimeMillis() %>">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        .dash-wrapper { max-width: 1080px; }

        .dash-header {
            display: flex; justify-content: space-between; align-items: center;
            flex-wrap: wrap; gap: 14px; margin-bottom: 24px;
        }
        .dash-subtitle { font-size: 13px; color: #5A6599; font-weight: 600; margin-top: 4px; }
        .dash-date-pill {
            background-color: #EEF2FF; color: #292678; border: 1.5px solid #C7D2FE;
            padding: 9px 16px; border-radius: 16px; font-size: 12px; font-weight: 700;
            display: inline-flex; align-items: center; gap: 8px;
        }

        /* Kad Statistik Utama */
        .dash-kpi-grid {
            display: grid; grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
            gap: 16px; margin-bottom: 26px;
        }
        .dash-kpi-card {
            background-color: #FFFFFF; border: 1.5px solid #C7D2FE; border-radius: 20px;
            padding: 18px 20px; display: flex; align-items: center; justify-content: space-between;
            transition: 0.18s ease; text-decoration: none; color: inherit;
        }
        .dash-kpi-card:hover { transform: translateY(-2px); border-color: #292678; }
        .dash-kpi-label { font-size: 11.5px; font-weight: 800; color: #5A6599; letter-spacing: 0.4px; }
        .dash-kpi-value { font-size: 28px; font-weight: 900; color: #1E1B4B; margin-top: 4px; }
        .dash-kpi-icon {
            width: 46px; height: 46px; border-radius: 14px;
            display: flex; align-items: center; justify-content: center; font-size: 18px;
        }
        .kpi-pending .dash-kpi-icon  { background-color: #FEF3C7; color: #B45309; }
        .kpi-followup .dash-kpi-icon { background-color: #FEE2E2; color: #B91C1C; }
        .kpi-process .dash-kpi-icon  { background-color: #DBEAFE; color: #1D4ED8; }
        .kpi-staff .dash-kpi-icon    { background-color: #DCFCE7; color: #15803D; }

        /* Tindakan Pantas */
        .dash-quick-bar {
            display: flex; flex-wrap: wrap; gap: 10px; margin-bottom: 26px;
        }
        .dash-quick-btn {
            background-color: #292678; color: #FFFFFF; padding: 10px 18px; border-radius: 16px;
            font-size: 12px; font-weight: 700; text-decoration: none;
            display: inline-flex; align-items: center; gap: 8px; transition: 0.15s ease;
        }
        .dash-quick-btn:hover { background-color: #1E1B4B; }
        .dash-quick-btn.secondary {
            background-color: #EEF2FF; color: #292678; border: 1.5px solid #C7D2FE;
        }
        .dash-quick-btn.secondary:hover { border-color: #292678; }

        /* Jadual Permintaan Terkini */
        .dash-section-head {
            display: flex; justify-content: space-between; align-items: center; margin-bottom: 12px;
        }
        .dash-section-title { font-size: 15px; font-weight: 800; color: #1E1B4B; }
        .dash-view-all { font-size: 12px; font-weight: 700; color: #292678; text-decoration: none; }
        .dash-view-all:hover { text-decoration: underline; }

        .dash-table-wrap { display: flex; flex-direction: column; gap: 10px; }
        .dash-grid-row {
            display: grid; grid-template-columns: 90px 110px 1.8fr 1.2fr 130px 115px;
            align-items: center; gap: 12px; padding: 13px 20px; border-radius: 16px;
        }
        .dash-header-row {
            background-color: #A5B4FC; color: #1E1B4B; font-size: 11px; font-weight: 800; letter-spacing: 0.4px;
        }
        .dash-data-row {
            background-color: #C7D2FE; font-size: 13px; font-weight: 600; color: #1E1B4B;
        }
        .dash-badge {
            display: inline-block; padding: 4px 10px; border-radius: 10px;
            font-size: 10.5px; font-weight: 800; white-space: nowrap;
        }
        .dash-empty {
            background-color: #EEF2FF; color: #4B5589; text-align: center;
            padding: 26px; border-radius: 16px; font-size: 13px; font-weight: 600;
        }
    </style>
</head>
<body>

    <jsp:include page="/includes/sidebar.jsp">
        <jsp:param name="activeMenu" value="dashboard" />
    </jsp:include>

    <main class="main-content">
        <div class="dash-wrapper">

            <div class="dash-header">
                <div>
                    <h1 class="page-title" style="margin-bottom: 2px;">ADMIN DASHBOARD</h1>
                    <p class="dash-subtitle">Welcome back, <strong><%= escHtml(loggedUser) %></strong> &bull; Level 3 Administrator</p>
                </div>
                <div class="dash-date-pill">
                    <i class="fa-regular fa-calendar"></i>
                    <span><%= escHtml(todayHeader) %></span>
                </div>
            </div>

            <!-- KAD STATISTIK -->
            <div class="dash-kpi-grid">
                <a href="${pageContext.request.contextPath}/ServiceRequestServlet" class="dash-kpi-card kpi-pending">
                    <div>
                        <div class="dash-kpi-label">PENDING REQUESTS</div>
                        <div class="dash-kpi-value"><%= pendingCount %></div>
                    </div>
                    <div class="dash-kpi-icon"><i class="fa-solid fa-clock"></i></div>
                </a>

                <a href="${pageContext.request.contextPath}/ServiceRequestServlet" class="dash-kpi-card kpi-followup">
                    <div>
                        <div class="dash-kpi-label">FOLLOW-UP NEEDED</div>
                        <div class="dash-kpi-value"><%= followUpCount %></div>
                    </div>
                    <div class="dash-kpi-icon"><i class="fa-solid fa-rotate-right"></i></div>
                </a>

                <a href="${pageContext.request.contextPath}/ServiceRequestServlet" class="dash-kpi-card kpi-process">
                    <div>
                        <div class="dash-kpi-label">IN PROCESS</div>
                        <div class="dash-kpi-value"><%= inProcCount %></div>
                    </div>
                    <div class="dash-kpi-icon"><i class="fa-solid fa-spinner"></i></div>
                </a>

                <a href="${pageContext.request.contextPath}/StaffServlet" class="dash-kpi-card kpi-staff">
                    <div>
                        <div class="dash-kpi-label">ACTIVE PERSONNEL</div>
                        <div class="dash-kpi-value"><%= activeStaff %></div>
                    </div>
                    <div class="dash-kpi-icon"><i class="fa-solid fa-users"></i></div>
                </a>
            </div>

            <!-- PAUTAN TINDAKAN PANTAS -->
            <div class="dash-quick-bar">
                <a href="${pageContext.request.contextPath}/ServiceRequestServlet?action=newForm" class="dash-quick-btn">
                    <i class="fa-solid fa-plus"></i> NEW SERVICE REQUEST
                </a>
                <a href="${pageContext.request.contextPath}/CategoryServlet" class="dash-quick-btn secondary">
                    <i class="fa-solid fa-layer-group"></i> MANAGE CATEGORIES
                </a>
                <a href="${pageContext.request.contextPath}/PackageServlet" class="dash-quick-btn secondary">
                    <i class="fa-solid fa-box-open"></i> MANAGE PACKAGES
                </a>
                <a href="${pageContext.request.contextPath}/StaffServlet" class="dash-quick-btn secondary">
                    <i class="fa-solid fa-user-gear"></i> MANAGE STAFF
                </a>
            </div>

            <!-- SENARAI SERVICE REQUEST TERKINI -->
            <div class="dash-section-head">
                <span class="dash-section-title">RECENT SERVICE REQUESTS</span>
                <a href="${pageContext.request.contextPath}/ServiceRequestServlet" class="dash-view-all">
                    View All Requests &rarr;
                </a>
            </div>

            <div class="dash-table-wrap">
                <div class="dash-grid-row dash-header-row">
                    <span>REQ ID</span>
                    <span>DATE</span>
                    <span>TITLE</span>
                    <span>ASSIGNED TO</span>
                    <span>STATUS</span>
                    <span style="text-align: right;">ACTION</span>
                </div>

                <% if (srList.isEmpty()) { %>
                    <div class="dash-empty">
                        No recent service requests found in the database.
                    </div>
                <% } else {
                    for (String[] row : srList) {
                        String rawId   = safeVal(row, 0, "0");
                        String dispId  = rawId.matches("\\d+") ? String.format("SR%03d", Integer.parseInt(rawId)) : rawId;
                        String title   = safeVal(row, 1, "-");
                        String staff   = safeVal(row, 2, "-");
                        String status  = safeVal(row, 3, "PENDING").toUpperCase();
                        String dtRaw   = safeVal(row, 4, "-");
                        String dtDisp  = dtRaw.length() >= 10 ? dtRaw.substring(0, 10) : dtRaw;

                        String badgeCss = "background-color:#FEF3C7; color:#B45309; border:1px solid #F59E0B;";
                        if ("IN PROCESS".equals(status)) {
                            badgeCss = "background-color:#DBEAFE; color:#1D4ED8; border:1px solid #3B82F6;";
                        } else if ("COMPLETED".equals(status)) {
                            badgeCss = "background-color:#DCFCE7; color:#15803D; border:1px solid #22C55E;";
                        } else if (status.contains("FOLLOW")) {
                            badgeCss = "background-color:#FEE2E2; color:#B91C1C; border:1px solid #EF4444;";
                        }
                %>
                <div class="dash-grid-row dash-data-row">
                    <span style="font-weight: 800;"><%= escHtml(dispId) %></span>
                    <span><%= escHtml(dtDisp) %></span>
                    <span style="white-space: nowrap; overflow: hidden; text-overflow: ellipsis;"><%= escHtml(title) %></span>
                    <span><%= escHtml(staff) %></span>
                    <span><span class="dash-badge" style="<%= badgeCss %>"><%= escHtml(status) %></span></span>
                    <div style="text-align: right;">
                        <a href="${pageContext.request.contextPath}/ServiceRequestServlet?action=view&id=<%= URLEncoder.encode(rawId, "UTF-8") %>" class="btn-view-details">
                            VIEW
                        </a>
                    </div>
                </div>
                <% } } %>
            </div>

        </div>
    </main>

</body>
</html>