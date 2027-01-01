<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*, java.net.URLEncoder, java.lang.reflect.Method" %>
<%!
    private String safeVal(String[] arr, int idx, String fallback) {
        if (arr != null && idx >= 0 && idx < arr.length && arr[idx] != null && !arr[idx].trim().isEmpty()) {
            return arr[idx].trim();
        }
        return fallback;
    }

    private String getProp(Object obj, String... methodNames) {
        if (obj == null) return "";
        for (String name : methodNames) {
            try {
                Method m = obj.getClass().getMethod(name);
                Object res = m.invoke(obj);
                if (res != null && !res.toString().trim().isEmpty()) {
                    return res.toString().trim();
                }
            } catch (Exception ignore) { }
        }
        return "";
    }

    private String formatDate(String rawDate) {
        if (rawDate == null || rawDate.trim().isEmpty()) return "-";
        String iso = rawDate.length() >= 10 ? rawDate.substring(0, 10) : rawDate;
        if (iso.contains("-")) {
            String[] p = iso.split("-");
            if (p.length == 3) return p[2] + "/" + p[1] + "/" + p[0];
        }
        return iso;
    }

    private String toIsoDate(String rawDate) {
        if (rawDate == null || rawDate.trim().isEmpty()) return "";
        String d = rawDate.trim();
        if (d.length() >= 10 && d.charAt(4) == '-') {
            return d.substring(0, 10);
        }
        if (d.contains("/")) {
            String[] p = d.split("/");
            if (p.length == 3) return p[2] + "-" + p[1] + "-" + p[0];
        }
        return "";
    }

    private String safeSessionStr(HttpSession session, String... keys) {
        if (session == null) return "";
        for (String key : keys) {
            Object val = session.getAttribute(key);
            if (val != null && !val.toString().trim().isEmpty()) {
                return val.toString().trim();
            }
        }
        return "";
    }

    private boolean isAssignedToStaff(String assignedVal, List<String> staffIdentifiers) {
        if (assignedVal == null || assignedVal.trim().isEmpty() || "-".equals(assignedVal.trim())) return false;
        String cleanAssigned = assignedVal.trim().toLowerCase();

        for (String id : staffIdentifiers) {
            if (id == null || id.trim().isEmpty()) continue;
            String cleanId = id.trim().toLowerCase();
            if (cleanAssigned.equals(cleanId)) return true;
            if (cleanId.length() >= 3 && (cleanAssigned.contains(cleanId) || cleanId.contains(cleanAssigned))) {
                return true;
            }
        }
        return false;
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
    request.setCharacterEncoding("UTF-8");

    String loggedStaff = safeSessionStr(session, "username", "staffName", "fullName", "name");
    if (loggedStaff.isEmpty()) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    // Kumpulkan semua identifier staf daripada session
    List<String> staffIdentifiers = new ArrayList<>();
    for (String key : new String[]{"username", "userID", "userId", "staffId", "staffID", "staffName", "fullName", "name"}) {
        Object val = session.getAttribute(key);
        if (val != null) {
            String s = val.toString().trim();
            if (!s.isEmpty() && !staffIdentifiers.contains(s)) {
                staffIdentifiers.add(s);
            }
        }
    }

    // Ambil data sebenar dari ServiceRequestServlet ("requestList") tanpa redirect loop
    @SuppressWarnings("unchecked")
    List<?> srList = (List<?>) request.getAttribute("requestList");
    if (srList == null) {
        @SuppressWarnings("unchecked")
        List<?> altList = (List<?>) request.getAttribute("serviceRequestList");
        srList = (altList != null) ? altList : new ArrayList<>();
    }

    String toastMsg = request.getParameter("msg");
    if (toastMsg == null || toastMsg.trim().isEmpty()) {
        toastMsg = (String) request.getAttribute("toastMsg");
    }
    if (toastMsg == null || toastMsg.trim().isEmpty()) {
        toastMsg = (String) session.getAttribute("toastMsg");
        session.removeAttribute("toastMsg");
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>My Service Request - Alpine Software Solutions</title>
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/css/companyPackage.css">
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/css/serviceRequest.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        /* HCI Success Feedback Modal */
        .hci-success-overlay {
            position: fixed; inset: 0; background: rgba(15, 23, 42, 0.55);
            z-index: 99999; display: flex; align-items: center; justify-content: center; padding: 16px;
        }
        .hci-success-box {
            background: #FFFFFF; border-radius: 24px; max-width: 420px; width: 100%;
            padding: 32px 28px; text-align: center; box-shadow: 0 24px 48px rgba(15, 23, 42, 0.28);
        }
        .hci-success-icon {
            width: 72px; height: 72px; margin: 0 auto 18px; border-radius: 50%;
            background: #DCFCE7; color: #16A34A; display: flex; align-items: center;
            justify-content: center; font-size: 36px;
        }
        .hci-success-title {
            margin: 0 0 8px; font-size: 22px; font-weight: 800; color: #1E1B4B;
        }
        .hci-success-msg {
            margin: 0 0 24px; font-size: 14px; font-weight: 600; color: #475569; line-height: 1.5;
        }
        .hci-success-btn {
            background: #292678; color: #FFFFFF; border: none; padding: 12px 42px;
            border-radius: 14px; font-size: 14px; font-weight: 800; cursor: pointer; letter-spacing: 0.5px;
        }
        .hci-success-btn:hover { background: #1B1854; }

        /* Loading Indicator Overlay */
        .hci-loading-overlay {
            position: fixed; inset: 0; background: rgba(15, 23, 42, 0.45);
            backdrop-filter: blur(2px); z-index: 100000;
            display: none; align-items: center; justify-content: center; flex-direction: column; gap: 14px;
        }
        .hci-loading-overlay.show { display: flex; }
        .hci-loading-card {
            background: #FFFFFF; border-radius: 20px; padding: 26px 34px;
            text-align: center; box-shadow: 0 20px 40px rgba(15, 23, 42, 0.25);
        }
        .hci-spinner {
            width: 44px; height: 44px; margin: 0 auto 12px;
            border: 4px solid #E0E7FF; border-top-color: #292678;
            border-radius: 50%; animation: hciSpin 0.8s linear infinite;
        }
        @keyframes hciSpin {
            to { transform: rotate(360deg); }
        }
        .hci-loading-text {
            font-size: 14px; font-weight: 700; color: #1E1B4B; margin: 0;
        }
    </style>
</head>
<body>

    <jsp:include page="/includes/sidebar.jsp">
        <jsp:param name="activeMenu" value="service" />
    </jsp:include>

    <main class="main-content">

        <div style="max-width: 1050px; display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 12px; margin-bottom: 18px;">
            <h1 class="page-title" style="margin-bottom: 0;">MY SERVICE REQUEST</h1>
            <div style="background-color: #C7D2FE; color: #292678; padding: 8px 18px; border-radius: 20px; font-size: 12.5px; font-weight: 700; display: inline-flex; align-items: center; gap: 8px;">
                <i class="fa-solid fa-user-check"></i>
                <span>Logged in as: <%= escHtml(loggedStaff) %></span>
            </div>
        </div>

        <div class="sr-top-bar">
            <div class="sr-filters-area">
                <div class="sr-filter-row">
                    <div class="sr-pill" style="background-color: #292678; color: #FFFFFF;">
                        <i class="fa-solid fa-list-check" style="color: #FFFFFF;"></i>
                        <select id="viewScopeFilter" onchange="filterStaffRequests()" style="color: #FFFFFF; font-weight: 700;">
                            <option value="MINE" style="color: #000000;" selected>VIEW: MY ASSIGNED TASKS ONLY</option>
                            <option value="ALL" style="color: #000000;">VIEW: ALL SERVICE REQUESTS</option>
                        </select>
                    </div>

                    <div class="sr-pill">
                        <i class="fa-solid fa-filter"></i>
                        <select id="statusFilter" onchange="filterStaffRequests()">
                            <option value="ALL">FILTER SERVICE REQUEST (ALL STATUS)</option>
                            <option value="PENDING">PENDING</option>
                            <option value="IN PROCESS">IN PROCESS</option>
                            <option value="FOLLOW UP">FOLLOW UP</option>
                            <option value="COMPLETED">COMPLETED</option>
                        </select>
                    </div>

                    <button type="button" id="resetFilterBtn" onclick="resetStaffFilters()"
                            style="display: none; align-items: center; gap: 6px; background: transparent; border: 1.5px solid #292678; color: #292678; padding: 7px 16px; border-radius: 20px; font-size: 11.5px; font-weight: 700; cursor: pointer;">
                        <i class="fa-solid fa-rotate-left"></i> RESET FILTER
                    </button>
                </div>

                <div class="sr-filter-row">
                    <div class="sr-pill">
                        <span>FILTER DATE</span>
                        <input type="date" id="startDateFilter" onchange="filterStaffRequests()" title="Start Date">
                        <span>to</span>
                        <input type="date" id="endDateFilter" onchange="filterStaffRequests()" title="End Date">
                    </div>

                    <div class="sr-pill sr-search-pill">
                        <i class="fa-solid fa-magnifying-glass"></i>
                        <input type="text" id="searchInput" onkeyup="filterStaffRequests()" placeholder="Search title, assigned from, due date, or request type...">
                    </div>
                </div>
            </div>
        </div>

        <div class="sr-list-container" id="staffRequestList">
            <div class="sr-grid-row sr-header-row" style="grid-template-columns: 105px 1.6fr 125px 110px 1.1fr 120px 140px;">
                <span>DATE</span>
                <span>TITLE</span>
                <span>ASSIGNED FROM</span>
                <span>DUE DATE</span>
                <span>REQUEST TYPE</span>
                <span>STATUS</span>
                <span style="text-align: right;">ACTION</span>
            </div>

            <% for (Object obj : srList) {
                String srIdVal, reqDateDisplay, reqDateIso, titleVal, assignedStaff, assignedFrom, reqTypeVal, statusVal, dueDateVal;

                if (obj instanceof String[]) {
                    String[] sr    = (String[]) obj;
                    srIdVal        = safeVal(sr, 0, "-");
                    reqDateDisplay = safeVal(sr, 1, "-");
                    reqDateIso     = safeVal(sr, 2, "");
                    titleVal       = safeVal(sr, 3, "-");
                    assignedStaff  = safeVal(sr, 4, "-");
                    reqTypeVal     = safeVal(sr, 5, "NEW REQUEST");
                    statusVal      = safeVal(sr, 6, "PENDING");
                    dueDateVal     = safeVal(sr, 9, reqDateDisplay);
                    assignedFrom   = safeVal(sr, 10, "-");
                } else {
                    srIdVal        = getProp(obj, "getRequestID", "getRequestId", "getSrId", "getId");
                    if (srIdVal.isEmpty()) srIdVal = "-";

                    String rawDate = getProp(obj, "getAssignedDate", "getRequestDate", "getDateRequested", "getCreatedDate");
                    reqDateDisplay = rawDate.isEmpty() ? "-" : formatDate(rawDate);
                    reqDateIso     = toIsoDate(rawDate);

                    titleVal       = getProp(obj, "getRequestTitle", "getTitle", "getSubject");
                    if (titleVal.isEmpty()) titleVal = "-";

                    assignedStaff  = getProp(obj, "getAssignedTo", "getAssignedStaff", "getStaffName", "getStaffID");
                    if (assignedStaff.isEmpty()) assignedStaff = "-";

                    assignedFrom   = getProp(obj, "getAssignedByName", "getAssignedBy", "getCreatedBy");
                    if (assignedFrom.isEmpty()) assignedFrom = "-";

                    reqTypeVal     = getProp(obj, "getRequestType", "getType");
                    if (reqTypeVal.isEmpty()) reqTypeVal = "NEW REQUEST";

                    statusVal      = getProp(obj, "getAssignStatus", "getRequestStatus", "getStatus");
                    if (statusVal.isEmpty()) statusVal = "PENDING";

                    String rawDue  = getProp(obj, "getPreferredCompletionDate", "getDueDate", "getTargetDate");
                    dueDateVal     = rawDue.isEmpty() ? reqDateDisplay : formatDate(rawDue);
                }

                boolean isMine        = isAssignedToStaff(assignedStaff, staffIdentifiers);
                boolean isFollowRow   = reqTypeVal.toUpperCase().contains("FOLLOW")
                                      || "FOLLOW UP".equalsIgnoreCase(statusVal)
                                      || "FOLLOW-UP".equalsIgnoreCase(statusVal);

                String badgeClass     = "status-pending";
                String inlineBadgeCss = "background-color: #FEF3C7; color: #B45309; border: 1px solid #F59E0B;";

                if ("IN PROCESS".equalsIgnoreCase(statusVal)) {
                    badgeClass     = "status-process";
                    inlineBadgeCss = "background-color: #DBEAFE; color: #1D4ED8; border: 1px solid #3B82F6;";
                } else if ("COMPLETED".equalsIgnoreCase(statusVal)) {
                    badgeClass     = "status-completed";
                    inlineBadgeCss = "background-color: #DCFCE7; color: #15803D; border: 1px solid #22C55E;";
                } else if (isFollowRow) {
                    badgeClass     = "status-followup";
                    inlineBadgeCss = "background-color: #FEE2E2; color: #B91C1C; border: 1.5px solid #EF4444;";
                }

                String encodedId = URLEncoder.encode(srIdVal, "UTF-8");
                String actionUrl = request.getContextPath()
                                 + "/ServiceRequestServlet?action=view&id=" + encodedId
                                 + "&mode=" + (isMine ? "edit" : "readonly");
            %>
            <div class="sr-grid-row sr-data-row"
                 style="grid-template-columns: 105px 1.6fr 125px 110px 1.1fr 120px 140px;"
                 data-id="<%= escHtml(srIdVal) %>"
                 data-date="<%= escHtml(reqDateIso) %>"
                 data-status="<%= escHtml(statusVal.toUpperCase()) %>"
                 data-mine="<%= isMine %>">
                <span><%= escHtml(reqDateDisplay) %></span>
                <span class="sr-title-cell"><%= escHtml(titleVal) %></span>
                <span style="font-size: 12px; font-weight: <%= isMine ? "700" : "500" %>; color: <%= isMine ? "#292678" : "#6B7280" %>;">
                    <%= escHtml(assignedFrom) %>
                </span>
                <span style="font-weight: 600; color: #292678;"><%= escHtml(dueDateVal) %></span>

                <span>
                    <% if (isFollowRow) { %>
                        <span style="display: inline-block; background-color: rgba(255, 255, 255, 0.78); color: #B91C1C; border: 1px solid rgba(185, 28, 28, 0.35); padding: 4px 10px; border-radius: 12px; font-size: 11px; font-weight: 700; white-space: nowrap;">
                            <%= escHtml(reqTypeVal) %>
                        </span>
                    <% } else { %>
                        <span style="display: inline-block; background-color: rgba(255, 255, 255, 0.65); color: #292678; border: 1px solid rgba(41, 38, 120, 0.25); padding: 4px 10px; border-radius: 12px; font-size: 11px; font-weight: 600; white-space: nowrap;">
                            <%= escHtml(reqTypeVal) %>
                        </span>
                    <% } %>
                </span>

                <span>
                    <span class="sr-status <%= badgeClass %>" style="<%= inlineBadgeCss %> white-space: nowrap;">
                        <%= escHtml(statusVal) %>
                    </span>
                </span>

                <div style="text-align: right;">
                    <% if (isMine) { %>
                        <a href="<%= actionUrl %>" class="btn-view-details" style="background-color: #292678; color: #FFFFFF;" onclick="showLoading('Opening request details...')">
                            <i class="fa-solid fa-pen-to-square"></i> UPDATE
                        </a>
                    <% } else { %>
                        <a href="<%= actionUrl %>" class="btn-view-details" style="background-color: #E5E7EB; color: #374151;" onclick="showLoading('Loading request details...')">
                            <i class="fa-solid fa-eye"></i> VIEW ONLY
                        </a>
                    <% } %>
                </div>
            </div>
            <% } %>

            <div class="sr-empty-msg" id="emptyMessage">
                No service requests match your current filter criteria.
            </div>
        </div>
    </main>

    <!-- LOADING INDICATOR OVERLAY -->
    <div id="hciLoadingOverlay" class="hci-loading-overlay">
        <div class="hci-loading-card">
            <div class="hci-spinner"></div>
            <p class="hci-loading-text" id="hciLoadingText">Please wait...</p>
        </div>
    </div>

    <!-- POP-UP SUCCESS FEEDBACK BESAR (HCI) -->
    <% if (toastMsg != null && !toastMsg.trim().isEmpty()) { %>
    <div id="hciSuccessModal" class="hci-success-overlay">
        <div class="hci-success-box">
            <div class="hci-success-icon">
                <i class="fa-solid fa-check"></i>
            </div>
            <h2 class="hci-success-title">SUCCESS!</h2>
            <p class="hci-success-msg"><%= escHtml(toastMsg) %></p>
            <button type="button" class="hci-success-btn" onclick="closeSuccessModal()">OK</button>
        </div>
    </div>
    <% } %>

    <script>
        function showLoading(msg) {
            const overlay = document.getElementById("hciLoadingOverlay");
            const textEl  = document.getElementById("hciLoadingText");
            if (textEl && msg) textEl.textContent = msg;
            if (overlay) overlay.classList.add("show");
        }

        function closeSuccessModal() {
            const modal = document.getElementById("hciSuccessModal");
            if (modal) modal.style.display = "none";
        }

        function resetStaffFilters() {
            document.getElementById("viewScopeFilter").value = "MINE";
            document.getElementById("statusFilter").value = "ALL";
            document.getElementById("startDateFilter").value = "";
            document.getElementById("endDateFilter").value = "";
            document.getElementById("searchInput").value = "";
            filterStaffRequests();
        }

        function filterStaffRequests() {
            const scopeVal  = document.getElementById("viewScopeFilter").value;
            const statusVal = document.getElementById("statusFilter").value.toUpperCase();
            const startDate = document.getElementById("startDateFilter").value;
            const endDate   = document.getElementById("endDateFilter").value;
            const searchVal = document.getElementById("searchInput").value.toLowerCase().trim();

            const hasActiveFilter = (scopeVal !== "MINE" || statusVal !== "ALL" || startDate !== "" || endDate !== "" || searchVal !== "");
            document.getElementById("resetFilterBtn").style.display = hasActiveFilter ? "inline-flex" : "none";

            const rows = document.querySelectorAll(".sr-data-row");
            let visibleCount = 0;

            rows.forEach(row => {
                const rowId     = (row.getAttribute("data-id") || "").toLowerCase();
                const rowStatus = row.getAttribute("data-status") || "";
                const rowDate   = row.getAttribute("data-date") || "";
                const isMine    = row.getAttribute("data-mine") === "true";
                const rowText   = row.innerText.toLowerCase();

                const matchScope  = (scopeVal === "ALL" || isMine);
                const matchStatus = (statusVal === "ALL" || rowStatus === statusVal);
                const matchSearch = (rowText.includes(searchVal) || rowId.includes(searchVal));
                const matchStart  = (!startDate || (rowDate && rowDate >= startDate));
                const matchEnd    = (!endDate || (rowDate && rowDate <= endDate));

                if (matchScope && matchStatus && matchSearch && matchStart && matchEnd) {
                    row.style.display = "grid";
                    visibleCount++;
                } else {
                    row.style.display = "none";
                }
            });

            document.getElementById("emptyMessage").style.display = (visibleCount === 0) ? "block" : "none";
        }

        window.addEventListener("DOMContentLoaded", filterStaffRequests);
    </script>

</body>
</html>