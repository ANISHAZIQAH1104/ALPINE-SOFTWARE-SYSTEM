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
    String loggedStaff = (String) session.getAttribute("username");
    if (loggedStaff == null || loggedStaff.trim().isEmpty()) {
        loggedStaff = "STAFF_CHAQI";
    }

    
    LocalDate today = LocalDate.now();
    String todayDisplay = today.format(DateTimeFormatter.ofPattern("dd/MM/yyyy"));
    String todayHeader  = today.format(DateTimeFormatter.ofPattern("EEEE, dd MMM yyyy", Locale.ENGLISH));

    @SuppressWarnings("unchecked")
    List<String[]> srList = (List<String[]>) session.getAttribute("serviceRequestList");

    // dummy data
    if (srList == null || srList.isEmpty() || srList.get(0) == null || srList.get(0).length < 20) {
        srList = new ArrayList<>();
        srList.add(new String[]{"SR001", todayDisplay, today.toString(), "INSTALLATION SQL ACCOUNTING", "STAFF_CHAQI", "NEW REQUEST", "IN PROCESS", "ABC Sdn Bhd", "New installation for 5 user terminals at client HQ.", todayDisplay, "", "", "SQL ACCOUNT", "ACC001 - admin_abc", "019-2404247", "client_floorplan.pdf", "Medium", "", "", ""});
        srList.add(new String[]{"SR008", todayDisplay, today.toString(), "INSTALLATION SQL ACCOUNTING", "STAFF_CHAQI", "FOLLOW-UP REQUEST", "FOLLOW UP", "ABC Sdn Bhd", "New installation for 5 user terminals at client HQ.", todayDisplay, "", "", "SQL ACCOUNT", "ACC001 - admin_abc", "019-2404247", "sst_mapping_note.pdf", "High", "SR001", "1", "Client requested additional SST tax mapping and receipt printer setup."});
        srList.add(new String[]{"SR009", "20/07/2026", "2026-07-20", "DATABASE MIGRATION", "STAFF_CHAQI", "NEW REQUEST", "PENDING", "TechNova Sdn Bhd", "Backup and migrate SQL Accounting database to new server.", "28/11/2026", "", "", "SQL ACCOUNT", "ACC002 - finance_abc", "012-3456789", "server_specs.pdf", "Low", "", "", ""});
        srList.add(new String[]{"SR002", "20/07/2026", "2026-07-20", "INSTALLATION SQL ACCOUNTING", "STAFF_MAIRA", "NEW REQUEST", "PENDING", "TechNova Sdn Bhd", "Setup SQL Accounting server and client workstation.", "21/07/2026", "", "", "SQL ACCOUNT", "ACC002 - finance_abc", "012-3456789", "network_layout.pdf", "High", "", "", ""});
        srList.add(new String[]{"SR005", "16/07/2026", "2026-07-16", "USER TRAINING & SETUP", "STAFF_CHAQI", "NEW REQUEST", "COMPLETED", "Sinaran Global", "Module setup and user training.", "16/07/2026", "training_signoff.pdf", "Training completed for 4 staff.", "SQL ACCOUNT", "ACC002 - finance_abc", "019-7788990", "No file attached", "Medium", "", "", ""});
        session.setAttribute("serviceRequestList", srList);
    }

    
    List<String[]> myTasks = new ArrayList<>();
    int dueTodayCount  = 0;
    int followUpCount  = 0;
    int inProcessCount = 0;
    int completedCount = 0;

    for (String[] sr : srList) {
        String assignedStaff = safeVal(sr, 4, "");
        if (loggedStaff.equalsIgnoreCase(assignedStaff)) {
            myTasks.add(sr);
            String statusVal  = safeVal(sr, 6, "PENDING").toUpperCase();
            String dueDateVal = safeVal(sr, 9, safeVal(sr, 1, ""));

            if ("COMPLETED".equals(statusVal)) {
                completedCount++;
            } else {
                if (todayDisplay.equals(dueDateVal)) {
                    dueTodayCount++;
                }
                if ("FOLLOW UP".equals(statusVal) || "FOLLOW-UP".equals(statusVal)) {
                    followUpCount++;
                }
                if ("IN PROCESS".equals(statusVal) || "PENDING".equals(statusVal)) {
                    inProcessCount++;
                }
            }
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Staff Dashboard - Alpine Software Solutions</title>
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

         
            <div class="dash-header">
                <div>
                    <h1 class="page-title" style="margin-bottom: 0;">HI, <%= escHtml(loggedStaff) %>!</h1>
                    <p class="dash-sub">Here are your daily tasks and active service requests for today.</p>
                </div>
                <div class="dash-date-badge">
                    <i class="fa-regular fa-calendar-check"></i>
                    <span><%= todayHeader %></span>
                </div>
            </div>

         
            <div class="kpi-grid">
                <div class="kpi-card" onclick="filterDailyTasks('TODAY')" style="cursor: pointer;" title="Click to filter tasks due today">
                    <div>
                        <span class="kpi-label">Due Today</span>
                        <span class="kpi-num"><%= dueTodayCount %></span>
                    </div>
                    <div class="kpi-icon"><i class="fa-solid fa-calendar-day"></i></div>
                </div>

                <div class="kpi-card urgent" onclick="filterDailyTasks('FOLLOWUP')" style="cursor: pointer;" title="Click to filter follow-up tasks">
                    <div>
                        <span class="kpi-label">Follow-Up Needed</span>
                        <span class="kpi-num"><%= followUpCount %></span>
                    </div>
                    <div class="kpi-icon"><i class="fa-solid fa-rotate-right"></i></div>
                </div>

                <div class="kpi-card" onclick="filterDailyTasks('ACTIVE')" style="cursor: pointer;" title="Click to view all active tasks">
                    <div>
                        <span class="kpi-label">Active Tasks</span>
                        <span class="kpi-num"><%= inProcessCount %></span>
                    </div>
                    <div class="kpi-icon"><i class="fa-solid fa-list-check"></i></div>
                </div>

                <a href="${pageContext.request.contextPath}/Staff/serviceRequest.jsp" class="kpi-card" title="View all completed history">
                    <div>
                        <span class="kpi-label">Completed</span>
                        <span class="kpi-num"><%= completedCount %></span>
                    </div>
                    <div class="kpi-icon"><i class="fa-solid fa-circle-check"></i></div>
                </a>
            </div>

          
            <div class="shortcut-bar">
                <span class="shortcut-title">
                    <i class="fa-solid fa-clock"></i> Daily Task Schedule (<%= todayDisplay %>)
                </span>
                <div class="shortcut-actions">
                    <button type="button" id="btn-filter-active" class="btn-shortcut" onclick="filterDailyTasks('ACTIVE')" style="border: none; cursor: pointer;">
                        <i class="fa-solid fa-layer-group"></i> ALL ACTIVE TASKS
                    </button>
                    <button type="button" id="btn-filter-today" class="btn-shortcut secondary" onclick="filterDailyTasks('TODAY')" style="cursor: pointer;">
                        <i class="fa-solid fa-calendar-day"></i> DUE TODAY ONLY
                    </button>
                </div>
            </div>

       
            <div class="dash-section-head">
                <h2 id="dailyTableTitle">MY RECENT &amp; DAILY SERVICE REQUESTS</h2>
                <a href="${pageContext.request.contextPath}/Staff/serviceRequest.jsp" class="btn-view-all">VIEW ALL</a>
            </div>

            <div class="sr-list-container" id="staffDailyList">
                <div class="sr-grid-row sr-header-row dash-table-grid">
                    <span>COMPANY</span>
                    <span>TASK TITLE</span>
                    <span>REQUEST TYPE</span>
                    <span>DUE DATE</span>
                    <span>STATUS</span>
                    <span style="text-align: right;">ACTION</span>
                </div>

                <%
                    int activeShown = 0;
                    for (String[] sr : myTasks) {
                        String srIdVal      = safeVal(sr, 0, "SR001");
                        String titleVal     = safeVal(sr, 3, "INSTALLATION SQL ACCOUNTING");
                        String reqTypeVal   = safeVal(sr, 5, "NEW REQUEST");
                        String statusVal    = safeVal(sr, 6, "PENDING");
                        String companyVal   = safeVal(sr, 7, "ABC Sdn Bhd");
                        String dueDateVal   = safeVal(sr, 9, safeVal(sr, 1, todayDisplay));

                        boolean isCompleted = "COMPLETED".equalsIgnoreCase(statusVal);
                        if (isCompleted) continue; // Paparkan tugasan harian yang masih aktif sahaja di dashboard

                        activeShown++;
                        boolean isDueToday  = todayDisplay.equals(dueDateVal);
                        boolean isFollowRow = "FOLLOW-UP REQUEST".equalsIgnoreCase(reqTypeVal) || "FOLLOW UP".equalsIgnoreCase(statusVal);

                        String badgeCss = "background-color: #FEF3C7; color: #B45309; border: 1px solid #F59E0B;";
                        if ("IN PROCESS".equalsIgnoreCase(statusVal)) badgeCss = "background-color: #DBEAFE; color: #1D4ED8; border: 1px solid #3B82F6;";
                        else if (isFollowRow) badgeCss = "background-color: #FEE2E2; color: #B91C1C; border: 1.5px solid #EF4444;";

                        String encodedId = URLEncoder.encode(srIdVal, "UTF-8");
                %>
                <div class="sr-grid-row sr-data-row dash-table-grid staff-daily-row"
                     data-duetoday="<%= isDueToday %>"
                     data-followup="<%= isFollowRow %>">
                    <span style="font-weight: 700; color: #292678;"><%= escHtml(companyVal) %></span>
                    <span class="sr-title-cell"><%= escHtml(titleVal) %></span>
                    <span>
                        <span style="display: inline-block; background: rgba(255,255,255,0.75); color: <%= isFollowRow ? "#B91C1C" : "#292678" %>; border: 1px solid <%= isFollowRow ? "rgba(185,28,28,0.35)" : "rgba(41,38,120,0.25)" %>; padding: 3px 9px; border-radius: 10px; font-size: 10.5px; font-weight: 700; white-space: nowrap;">
                            <%= escHtml(reqTypeVal) %>
                        </span>
                    </span>
                    <span style="font-weight: 700; color: <%= isDueToday ? "#DC2626" : "#1F2937" %>;">
                        <%= escHtml(dueDateVal) %>
                    </span>
                    <span>
                        <span class="sr-status" style="<%= badgeCss %> white-space: nowrap;"><%= escHtml(statusVal) %></span>
                    </span>
                    <div style="text-align: right;">
                        <a href="${pageContext.request.contextPath}/Staff/viewServiceRequest.jsp?id=<%= encodedId %>" class="btn-view-details">UPDATE</a>
                    </div>
                </div>
                <% } %>

                <div class="sr-empty-msg" id="dailyEmptyMsg" style="display: <%= (activeShown == 0) ? "block" : "none" %>;">
                    No active tasks scheduled for this filter today.
                </div>
            </div>

        </div>
    </main>

    <script>
        function filterDailyTasks(mode) {
            const rows = document.querySelectorAll(".staff-daily-row");
            const btnActive = document.getElementById("btn-filter-active");
            const btnToday  = document.getElementById("btn-filter-today");
            const titleEl   = document.getElementById("dailyTableTitle");

        
            if (mode === "TODAY") {
                btnToday.classList.remove("secondary");
                btnActive.classList.add("secondary");
                titleEl.textContent = "TASKS DUE TODAY (<%= todayDisplay %>)";
            } else if (mode === "FOLLOWUP") {
                btnToday.classList.add("secondary");
                btnActive.classList.add("secondary");
                titleEl.textContent = "PRIORITY FOLLOW-UP TASKS";
            } else {
                btnActive.classList.remove("secondary");
                btnToday.classList.add("secondary");
                titleEl.textContent = "MY RECENT & DAILY SERVICE REQUESTS";
            }

            let count = 0;
            rows.forEach(row => {
                const isToday    = row.getAttribute("data-duetoday") === "true";
                const isFollowUp = row.getAttribute("data-followup") === "true";

                let show = true;
                if (mode === "TODAY") show = isToday;
                else if (mode === "FOLLOWUP") show = isFollowUp;

                row.style.display = show ? "grid" : "none";
                if (show) count++;
            });

            document.getElementById("dailyEmptyMsg").style.display = (count === 0) ? "block" : "none";
        }
    </script>

</body>
</html>