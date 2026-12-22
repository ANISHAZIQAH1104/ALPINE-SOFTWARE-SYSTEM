<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*, java.time.*, java.time.format.*, java.net.URLEncoder" %>
<%!
    private String safeVal(String[] arr, int idx, String fallback) {
        if (arr != null && idx >= 0 && idx < arr.length && arr[idx] != null && !arr[idx].trim().isEmpty()) {
            return arr[idx].trim();
        }
        return fallback;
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
        if (assignedVal == null || assignedVal.trim().isEmpty()) return false;
        String cleanAssigned = assignedVal.trim().toLowerCase();

        for (String id : staffIdentifiers) {
            if (id == null || id.trim().isEmpty()) continue;
            String cleanId = id.trim().toLowerCase();

            // 1. Padanan tepat (username / staffId / nama penuh)
            if (cleanAssigned.equals(cleanId)) return true;

            // 2. Padanan separa (contoh: assignedVal = "STF001 - Ali" atau "Ali bin Abu" vs username "Ali")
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
    String loggedStaff = safeSessionStr(session, "username", "staffName", "fullName", "name");
    if (loggedStaff.isEmpty()) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    // Kumpulkan semua identifier staf daripada session supaya padanan tidak gagal
    List<String> staffIdentifiers = new ArrayList<>();
    for (String key : new String[]{"username", "staffId", "staffID", "userId", "staffName", "fullName", "name"}) {
        Object val = session.getAttribute(key);
        if (val != null) {
            String s = val.toString().trim();
            if (!s.isEmpty() && !staffIdentifiers.contains(s)) {
                staffIdentifiers.add(s);
            }
        }
    }

    // Pastikan sentiasa melalui DashboardServlet supaya data pangkalan data terkini dimuatkan
    @SuppressWarnings("unchecked")
    List<String[]> srList = (List<String[]>) request.getAttribute("serviceRequestList");
    if (srList == null) {
        @SuppressWarnings("unchecked")
        List<String[]> altList = (List<String[]>) request.getAttribute("recentSrList");
        if (altList == null) {
            response.sendRedirect(request.getContextPath() + "/DashboardServlet");
            return;
        }
        srList = altList;
    }

    LocalDate today = LocalDate.now();
    String todayDisplay = today.format(DateTimeFormatter.ofPattern("dd/MM/yyyy"));
    String todayIso     = today.format(DateTimeFormatter.ofPattern("yyyy-MM-dd"));
    String todayHeader  = today.format(DateTimeFormatter.ofPattern("EEEE, dd MMM yyyy", Locale.ENGLISH));

    List<String[]> myTasks = new ArrayList<>();
    int dueTodayCount  = 0;
    int followUpCount  = 0;
    int activeCount    = 0;
    int completedCount = 0;

    for (String[] sr : srList) {
        String assignedStaff = safeVal(sr, 4, "");
        if (isAssignedToStaff(assignedStaff, staffIdentifiers)) {
            myTasks.add(sr);
            String reqTypeVal = safeVal(sr, 5, "NEW REQUEST").toUpperCase();
            String statusVal  = safeVal(sr, 6, "PENDING").toUpperCase();
            String dueDateVal = safeVal(sr, 9, safeVal(sr, 1, ""));

            if ("COMPLETED".equals(statusVal)) {
                completedCount++;
            } else {
                // Semua task yang belum COMPLETED dikira sebagai Active Tasks
                activeCount++;

                if (todayDisplay.equals(dueDateVal) || todayIso.equals(dueDateVal)) {
                    dueTodayCount++;
                }
                if ("FOLLOW UP".equals(statusVal) || "FOLLOW-UP".equals(statusVal) || reqTypeVal.contains("FOLLOW")) {
                    followUpCount++;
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
                        <span class="kpi-num"><%= activeCount %></span>
                    </div>
                    <div class="kpi-icon"><i class="fa-solid fa-list-check"></i></div>
                </div>

                <a href="${pageContext.request.contextPath}/ServiceRequestServlet" class="kpi-card" title="View all completed history">
                    <span style="display: block;">
                        <span class="kpi-label">Completed</span>
                        <span class="kpi-num"><%= completedCount %></span>
                    </span>
                    <span class="kpi-icon"><i class="fa-solid fa-circle-check"></i></span>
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
                <a href="${pageContext.request.contextPath}/ServiceRequestServlet" class="btn-view-all">VIEW ALL</a>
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
                        String srIdVal      = safeVal(sr, 0, "-");
                        String titleVal     = safeVal(sr, 3, "-");
                        String reqTypeVal   = safeVal(sr, 5, "NEW REQUEST");
                        String statusVal    = safeVal(sr, 6, "PENDING");
                        String companyVal   = safeVal(sr, 7, "-");
                        String dueDateVal   = safeVal(sr, 9, safeVal(sr, 1, todayDisplay));

                        boolean isCompleted = "COMPLETED".equalsIgnoreCase(statusVal);
                        if (isCompleted) continue;

                        activeShown++;
                        boolean isDueToday  = todayDisplay.equals(dueDateVal) || todayIso.equals(dueDateVal);
                        boolean isFollowRow = reqTypeVal.toUpperCase().contains("FOLLOW")
                                           || "FOLLOW UP".equalsIgnoreCase(statusVal)
                                           || "FOLLOW-UP".equalsIgnoreCase(statusVal);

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
                        <a href="${pageContext.request.contextPath}/ServiceRequestServlet?action=view&id=<%= encodedId %>" class="btn-view-details">VIEW DETAILS</a>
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