<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*, java.net.URLEncoder" %>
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
    request.setCharacterEncoding("UTF-8");

    String loggedStaff = (String) session.getAttribute("username");
    if (loggedStaff == null || loggedStaff.trim().isEmpty()) {
        loggedStaff = "STAFF_CHAQI";
    }

 	//dummy data
    @SuppressWarnings("unchecked")
    List<String[]> srList = (List<String[]>) session.getAttribute("serviceRequestList");

    boolean needsReset = (srList == null || srList.isEmpty() || srList.get(0) == null || srList.get(0).length < 20);
    if (needsReset) {
        srList = new ArrayList<>();
        srList.add(new String[]{"SR001", "21/07/2026", "2026-07-21", "INSTALLATION SQL ACCOUNTING", "STAFF_CHAQI", "NEW REQUEST", "IN PROCESS", "ABC Sdn Bhd", "New installation for 5 user terminals at client HQ.", "21/07/2026", "", "", "SQL ACCOUNT", "ACC001 - admin_abc", "019-2404247", "client_floorplan.pdf", "Medium", "", "", ""});
        srList.add(new String[]{"SR008", "22/07/2026", "2026-07-22", "INSTALLATION SQL ACCOUNTING", "STAFF_CHAQI", "FOLLOW-UP REQUEST", "FOLLOW UP", "ABC Sdn Bhd", "New installation for 5 user terminals at client HQ.", "24/07/2026", "", "", "SQL ACCOUNT", "ACC001 - admin_abc", "019-2404247", "sst_mapping_note.pdf", "High", "SR001", "1", "Client requested additional SST tax mapping and receipt printer setup."});
        srList.add(new String[]{"SR002", "20/07/2026", "2026-07-20", "INSTALLATION SQL ACCOUNTING", "STAFF_MAIRA", "NEW REQUEST", "PENDING", "TechNova Sdn Bhd", "Setup SQL Accounting server and client workstation.", "21/07/2026", "", "", "SQL ACCOUNT", "ACC002 - finance_abc", "012-3456789", "network_layout.pdf", "High", "", "", ""});
        srList.add(new String[]{"SR003", "16/07/2026", "2026-07-16", "INSTALLATION SQL ACCOUNTING", "STAFF_IMAN", "NEW REQUEST", "IN PROCESS", "Maju Jaya Trading", "Database migration and module activation.", "17/07/2026", "", "", "SQL PAYROLL", "ACC003 - hq_user01", "013-8899001", "db_backup.zip", "Medium", "", "", ""});
        srList.add(new String[]{"SR004", "16/07/2026", "2026-07-16", "INSTALLATION SQL ACCOUNTING", "STAFF_ANIS", "NEW REQUEST", "PENDING", "Bintang Enterprise", "Initial installation and user account setup.", "18/07/2026", "", "", "SQL ACCOUNT", "ACC001 - admin_abc", "017-5544332", "No file attached", "Low", "", "", ""});
        srList.add(new String[]{"SR005", "16/07/2026", "2026-07-16", "INSTALLATION SQL ACCOUNTING", "STAFF_HAJAR", "NEW REQUEST", "COMPLETED", "Sinaran Global", "Module setup and user training.", "16/07/2026", "training_signoff.pdf", "Training completed for 4 staff.", "SQL ACCOUNT", "ACC002 - finance_abc", "019-7788990", "No file attached", "Medium", "", "", ""});
        srList.add(new String[]{"SR006", "15/07/2026", "2026-07-15", "INSTALLATION SQL ACCOUNTING", "ADMIN_NATRA", "FOLLOW-UP REQUEST", "FOLLOW UP", "ABC Sdn Bhd", "Follow-up SST tax code configuration & printer alignment.", "20/07/2026", "", "", "SQL ACCOUNT", "ACC001 - admin_abc", "019-2404247", "sst_error_screen.png", "High", "SR001", "1", "Client requested additional SST tax mapping after initial setup."});
        srList.add(new String[]{"SR007", "10/07/2026", "2026-07-10", "INSTALLATION SQL ACCOUNTING", "STAFF_ABU", "NEW REQUEST", "COMPLETED", "Kencana Logistics", "Installed SQL Accounting & backup scheduler.", "12/07/2026", "install_proof.jpg", "All terminals tested.", "Alpine Inventory System", "ACC003 - hq_user01", "011-2233445", "No file attached", "Medium", "", "", ""});
        session.setAttribute("serviceRequestList", srList);
    }

    String toastMsg = null;

    
    if ("POST".equalsIgnoreCase(request.getMethod()) && "staffUpdateSR".equals(request.getParameter("action"))) {
        String targetId  = request.getParameter("srId");
        String updStatus = request.getParameter("status");
        String updRemark = request.getParameter("completionRemark");
        String updProof  = request.getParameter("proofFileName");

        for (int i = 0; i < srList.size(); i++) {
            String[] item = Arrays.copyOf(srList.get(i), 20);
            if (targetId != null && targetId.equals(item[0])) {
                if (updStatus != null && !updStatus.trim().isEmpty()) item[6] = updStatus.trim();
                if (updProof != null && !updProof.trim().isEmpty()) item[10] = updProof.trim();
                if (updRemark != null && !updRemark.trim().isEmpty()) item[11] = updRemark.trim();
                srList.set(i, item);
                toastMsg = "Task " + targetId + " status updated to " + item[6] + ".";
                break;
            }
        }
        session.setAttribute("serviceRequestList", srList);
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
</head>
<body>

    <jsp:include page="/includes/sidebar.jsp">
        <jsp:param name="activeMenu" value="service" />
    </jsp:include>

    <main class="main-content">

        <!-- Header & Penunjuk Staf Semasa -->
        <div style="max-width: 1050px; display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 12px; margin-bottom: 18px;">
            <h1 class="page-title" style="margin-bottom: 0;">MY SERVICE REQUEST</h1>
            <div style="background-color: #C7D2FE; color: #292678; padding: 8px 18px; border-radius: 20px; font-size: 12.5px; font-weight: 700; display: inline-flex; align-items: center; gap: 8px;">
                <i class="fa-solid fa-user-check"></i>
                <span>Logged in as: <%= escHtml(loggedStaff) %></span>
            </div>
        </div>

        <% if (toastMsg != null) { %>
            <div style="max-width: 1050px; background-color: #DCFCE7; border: 1.5px solid #22C55E; color: #15803D; padding: 12px 20px; border-radius: 16px; font-size: 13px; font-weight: 600; margin-bottom: 18px; display: flex; align-items: center; gap: 10px;">
                <i class="fa-solid fa-circle-check" style="font-size: 16px;"></i>
                <span><%= escHtml(toastMsg) %></span>
            </div>
        <% } %>

     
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
                        <input type="text" id="searchInput" onkeyup="filterStaffRequests()" placeholder="Search title, due date, or request type...">
                    </div>
                </div>
            </div>
        </div>

      
        <div class="sr-list-container" id="staffRequestList">
            <div class="sr-grid-row sr-header-row" style="grid-template-columns: 110px 1.8fr 120px 1.2fr 130px 125px;">
                <span>DATE</span>
                <span>TITLE</span>
                <span>DUE DATE</span>
                <span>REQUEST TYPE</span>
                <span>STATUS</span>
                <span style="text-align: right;">ACTION</span>
            </div>

            <% for (String[] sr : srList) {
                String srIdVal        = safeVal(sr, 0, "SR001");
                String reqTypeVal     = safeVal(sr, 5, "NEW REQUEST");
                String statusVal      = safeVal(sr, 6, "PENDING");
                String dueDateVal     = safeVal(sr, 9, safeVal(sr, 1, "21/07/2026"));
                boolean isFollowRow   = "FOLLOW-UP REQUEST".equalsIgnoreCase(reqTypeVal) || "FOLLOW UP".equalsIgnoreCase(statusVal);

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

                String encodedId      = URLEncoder.encode(srIdVal, "UTF-8");
            %>
            <div class="sr-grid-row sr-data-row"
                 style="grid-template-columns: 110px 1.8fr 120px 1.2fr 130px 125px;"
                 data-id="<%= escHtml(srIdVal) %>"
                 data-date="<%= escHtml(safeVal(sr, 2, "2026-07-21")) %>"
                 data-status="<%= escHtml(statusVal.toUpperCase()) %>"
                 data-staff="<%= escHtml(safeVal(sr, 4, "STAFF_CHAQI")) %>">
                <span><%= escHtml(safeVal(sr, 1, "21/07/2026")) %></span>
                <span class="sr-title-cell"><%= escHtml(safeVal(sr, 3, "INSTALLATION SQL ACCOUNTING")) %></span>
                <span style="font-weight: 600; color: #292678;"><%= escHtml(dueDateVal) %></span>

            
                <span>
                    <% if (isFollowRow) { %>
                        <span style="display: inline-block; background-color: rgba(255, 255, 255, 0.78); color: #B91C1C; border: 1px solid rgba(185, 28, 28, 0.35); padding: 4px 10px; border-radius: 12px; font-size: 11px; font-weight: 700; white-space: nowrap;">
                            FOLLOW-UP REQUEST
                        </span>
                    <% } else { %>
                        <span style="display: inline-block; background-color: rgba(255, 255, 255, 0.65); color: #292678; border: 1px solid rgba(41, 38, 120, 0.25); padding: 4px 10px; border-radius: 12px; font-size: 11px; font-weight: 600; white-space: nowrap;">
                            NEW REQUEST
                        </span>
                    <% } %>
                </span>

             
                <span>
                    <span class="sr-status <%= badgeClass %>" style="<%= inlineBadgeCss %> white-space: nowrap;">
                        <%= escHtml(statusVal) %>
                    </span>
                </span>

                <div style="text-align: right;">
                    <a href="${pageContext.request.contextPath}/Staff/viewServiceRequest.jsp?id=<%= encodedId %>" class="btn-view-details">VIEW DETAILS</a>
                </div>
            </div>
            <% } %>

            <div class="sr-empty-msg" id="emptyMessage">
                No assigned service requests match your current filter criteria.
            </div>
        </div>
    </main>

    <script>
        const currentStaffUser = "<%= escHtml(loggedStaff) %>";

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
                const rowStaff  = row.getAttribute("data-staff") || "";
                const rowText   = row.innerText.toLowerCase();

                const matchScope  = (scopeVal === "ALL" || rowStaff.toUpperCase() === currentStaffUser.toUpperCase());
                const matchStatus = (statusVal === "ALL" || rowStatus === statusVal);
                const matchSearch = (rowText.includes(searchVal) || rowId.includes(searchVal));
                const matchStart  = (!startDate || rowDate >= startDate);
                const matchEnd    = (!endDate || rowDate <= endDate);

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