<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*" %>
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

    String loggedUser = (String) session.getAttribute("username");
    if (loggedUser == null || loggedUser.trim().isEmpty()) {
        loggedUser = "STAFF_CHAQI";
    }

  
    @SuppressWarnings("unchecked")
    List<String[]> staffList = (List<String[]>) session.getAttribute("staffAccountList");

    if (staffList == null || staffList.isEmpty()) {
        staffList = new ArrayList<>();
        staffList.add(new String[]{"USR001", "ADMIN_NATRA", "Natrah Binti Ahmad", "natra@alpinesoft.com.my", "019-2404247", "3", "ACTIVE", "admin123"});
        staffList.add(new String[]{"USR002", "STAFF_CHAQI", "Muhammad Chaqi", "chaqi@alpinesoft.com.my", "012-3456789", "1", "ACTIVE", "staff123"});
        staffList.add(new String[]{"USR003", "STAFF_MAIRA", "Nurul Humaira", "maira@alpinesoft.com.my", "013-8899001", "2", "ACTIVE", "staff123"});
        staffList.add(new String[]{"USR004", "STAFF_IMAN", "Iman Hakim", "iman@alpinesoft.com.my", "017-5544332", "2", "ACTIVE", "staff123"});
        staffList.add(new String[]{"USR005", "STAFF_ANIS", "Anis Suraya", "anis@alpinesoft.com.my", "019-7788990", "1", "ACTIVE", "staff123"});
        staffList.add(new String[]{"USR006", "STAFF_HAJAR", "Siti Hajar", "hajar@alpinesoft.com.my", "011-2233445", "2", "ACTIVE", "staff123"});
        staffList.add(new String[]{"USR007", "STAFF_ABU", "Abu Bakar", "abu@alpinesoft.com.my", "014-6677889", "1", "INACTIVE", "staff123"});
        session.setAttribute("staffAccountList", staffList);
    }

    int totalStaff  = staffList.size();
    int activeCount = 0;
    for (String[] s : staffList) {
        if ("ACTIVE".equalsIgnoreCase(safeVal(s, 6, "ACTIVE"))) activeCount++;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Staff Directory - Alpine Software Solutions</title>
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/css/companyPackage.css">
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/css/serviceRequest.css">
    <style>
       
        .sd-wrapper { max-width: 1080px; }

        .sd-header {
            margin-bottom: 22px;
        }
        .sd-subtitle { font-size: 13px; color: #5A6599; font-weight: 500; margin-top: 4px; }

     
        .sd-toolbar {
            display: flex; justify-content: space-between; align-items: center;
            flex-wrap: wrap; gap: 12px; margin-bottom: 16px;
        }
        .sd-search-box { position: relative; flex: 1; min-width: 240px; max-width: 380px; }
        .sd-search-box svg { position: absolute; left: 14px; top: 50%; transform: translateY(-50%); color: #5A6599; }
        .sd-search-box input {
            width: 100%; padding: 11px 14px 11px 40px; border-radius: 18px;
            border: 1.5px solid #C7D2FE; background-color: #FFFFFF; font-size: 13px;
            color: #1E1B4B; outline: none; box-sizing: border-box;
        }
        .sd-search-box input:focus { border-color: #292678; }

        .sd-filter-tabs { display: flex; gap: 7px; flex-wrap: wrap; }
        .sd-tab {
            background-color: #EEF2FF; color: #292678; border: 1.5px solid #C7D2FE;
            padding: 8px 14px; border-radius: 16px; font-size: 11.5px; font-weight: 700;
            cursor: pointer; transition: 0.15s ease;
        }
        .sd-tab:hover, .sd-tab.active { background-color: #292678; border-color: #292678; color: #FFFFFF; }

      
        .sd-list-container { display: flex; flex-direction: column; gap: 10px; }
        .sd-grid-row {
            display: grid; grid-template-columns: 1.8fr 1.5fr 155px 110px;
            align-items: center; gap: 14px; padding: 14px 22px; border-radius: 18px;
        }
        .sd-header-row { background-color: #A5B4FC; color: #1E1B4B; font-size: 11px; font-weight: 800; letter-spacing: 0.5px; }
        .sd-data-row { background-color: #C7D2FE; transition: 0.18s ease; border: 1.5px solid transparent; }
        .sd-data-row:hover { border-color: rgba(41, 38, 120, 0.35); transform: translateY(-1px); }
        .sd-data-row.is-me {
            background-color: #DCE4FF;
            border-color: #292678;
        }

        .sd-user-cell { display: flex; align-items: center; gap: 12px; min-width: 0; }
        .sd-avatar {
            width: 38px; height: 38px; border-radius: 50%; background-color: #292678; color: #FFFFFF;
            font-size: 14px; font-weight: 800; display: flex; align-items: center; justify-content: center; flex-shrink: 0;
        }
        .sd-fullname {
            font-size: 14px; font-weight: 800; color: #1E1B4B;
            display: flex; align-items: center; gap: 8px; flex-wrap: wrap;
        }
        .sd-you-tag {
            background-color: #292678; color: #FFFFFF; font-size: 9.5px;
            font-weight: 800; padding: 2px 8px; border-radius: 8px; letter-spacing: 0.4px;
        }
        .sd-username { font-size: 11.5px; font-weight: 700; color: #4B5589; }

        .sd-contact-cell { min-width: 0; }
        .sd-email { font-size: 12.5px; font-weight: 600; color: #1E1B4B; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
        .sd-phone { font-size: 11.5px; font-weight: 600; color: #4B5589; }

        .sd-lvl-badge { display: inline-block; padding: 4px 11px; border-radius: 10px; font-size: 11px; font-weight: 800; white-space: nowrap; }
        .sd-lvl-badge.lvl-1 { background-color: #EEF2FF; color: #292678; border: 1px solid rgba(41, 38, 120, 0.25); }
        .sd-lvl-badge.lvl-2 { background-color: #FEF3C7; color: #B45309; border: 1px solid #F59E0B; }
        .sd-lvl-badge.lvl-3 { background-color: #292678; color: #FFFFFF; }

        .sd-status-badge { display: inline-block; padding: 4px 11px; border-radius: 12px; font-size: 10.5px; font-weight: 800; }
        .sd-status-badge.active { background-color: #DCFCE7; color: #15803D; border: 1px solid #22C55E; }
        .sd-status-badge.inactive { background-color: #FEE2E2; color: #B91C1C; border: 1px solid #EF4444; }

        .sd-empty-state { background-color: #EEF2FF; color: #4B5589; text-align: center; padding: 28px; border-radius: 18px; font-size: 13px; font-weight: 600; }

        @media (max-width: 820px) {
            .sd-grid-row { grid-template-columns: 1fr; gap: 8px; }
            .sd-header-row { display: none; }
        }
    </style>
</head>
<body>

    <jsp:include page="/includes/sidebar.jsp">
        <jsp:param name="activeMenu" value="staff" />
    </jsp:include>

    <main class="main-content">
        <div class="sd-wrapper">

         
            <div class="sd-header">
                <h1 class="page-title" style="margin-bottom: 2px;">STAFF DIRECTORY</h1>
                <p class="sd-subtitle">Viewing <strong><%= activeCount %> active</strong> personnel out of <%= totalStaff %> registered team members.</p>
            </div>

          
            <div class="sd-toolbar">
                <div class="sd-search-box">
                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round">
                        <circle cx="11" cy="11" r="8"></circle>
                        <line x1="21" y1="21" x2="16.65" y2="16.65"></line>
                    </svg>
                    <input type="text" id="staffSearchInput" placeholder="Search colleague by name, ID, or email..." onkeyup="filterStaffDirectory()">
                </div>

                <div class="sd-filter-tabs">
                    <button type="button" class="sd-tab active" onclick="setLevelFilter('ALL', this)">All (<%= totalStaff %>)</button>
                    <button type="button" class="sd-tab" onclick="setLevelFilter('1', this)">Level 1</button>
                    <button type="button" class="sd-tab" onclick="setLevelFilter('2', this)">Level 2</button>
                    <button type="button" class="sd-tab" onclick="setLevelFilter('3', this)">Level 3</button>
                </div>
            </div>

        
            <div class="sd-list-container" id="staffDirectoryList">
                <div class="sd-grid-row sd-header-row">
                    <span>STAFF PROFILE</span>
                    <span>CONTACT</span>
                    <span>ASSIGN LEVEL</span>
                    <span style="text-align: right;">STATUS</span>
                </div>

                <% for (String[] s : staffList) {
                    String uId    = safeVal(s, 0, "USR001");
                    String uName  = safeVal(s, 1, "STAFF_USER");
                    String fName  = safeVal(s, 2, "Staff Member");
                    String uEmail = safeVal(s, 3, "-");
                    String uPhone = safeVal(s, 4, "-");
                    String uLevel = safeVal(s, 5, "1");
                    String uStat  = safeVal(s, 6, "ACTIVE");

                    boolean isActive = "ACTIVE".equalsIgnoreCase(uStat);
                    boolean isCurrentUser = loggedUser.equalsIgnoreCase(uName);

                    String levelBadgeText = "Level 1 • Junior";
                    String levelBadgeCss  = "lvl-1";
                    if ("2".equals(uLevel)) {
                        levelBadgeText = "Level 2 • Senior";
                        levelBadgeCss  = "lvl-2";
                    } else if ("3".equals(uLevel)) {
                        levelBadgeText = "Level 3 • Admin";
                        levelBadgeCss  = "lvl-3";
                    }
                %>
                <div class="sd-grid-row sd-data-row staff-row-item <%= isCurrentUser ? "is-me" : "" %>"
                     data-level="<%= escHtml(uLevel) %>"
                     data-search="<%= escHtml((uId + " " + uName + " " + fName + " " + uEmail).toLowerCase()) %>">

                    <div class="sd-user-cell">
                        <div class="sd-avatar"><%= escHtml(fName.substring(0, 1).toUpperCase()) %></div>
                        <div>
                            <div class="sd-fullname">
                                <span><%= escHtml(fName) %></span>
                                <% if (isCurrentUser) { %>
                                    <span class="sd-you-tag">YOU</span>
                                <% } %>
                            </div>
                            <div class="sd-username"><%= escHtml(uName) %> &bull; <span style="opacity:0.75;"><%= escHtml(uId) %></span></div>
                        </div>
                    </div>

                    <div class="sd-contact-cell">
                        <div class="sd-email"><%= escHtml(uEmail) %></div>
                        <div class="sd-phone"><%= escHtml(uPhone) %></div>
                    </div>

                    <div>
                        <span class="sd-lvl-badge <%= levelBadgeCss %>"><%= levelBadgeText %></span>
                    </div>

                    <div style="text-align: right;">
                        <span class="sd-status-badge <%= isActive ? "active" : "inactive" %>">
                            <%= escHtml(uStat) %>
                        </span>
                    </div>
                </div>
                <% } %>

                <div id="staffEmptyState" class="sd-empty-state" style="display: none;">
                    No staff accounts match your current search or level filter.
                </div>
            </div>

        </div>
    </main>

    <script>
        let currentLevelFilter = "ALL";

        function setLevelFilter(lvl, btnEl) {
            currentLevelFilter = lvl;
            document.querySelectorAll(".sd-tab").forEach(b => b.classList.remove("active"));
            btnEl.classList.add("active");
            filterStaffDirectory();
        }

        function filterStaffDirectory() {
            const query = document.getElementById("staffSearchInput").value.trim().toLowerCase();
            const rows  = document.querySelectorAll(".staff-row-item");
            let visibleCount = 0;

            rows.forEach(row => {
                const rowLvl  = row.getAttribute("data-level");
                const rowText = row.getAttribute("data-search");

                const matchLevel = (currentLevelFilter === "ALL") || (rowLvl === currentLevelFilter);
                const matchText  = !query || rowText.includes(query);

                if (matchLevel && matchText) {
                    row.style.display = "grid";
                    visibleCount++;
                } else {
                    row.style.display = "none";
                }
            });

            document.getElementById("staffEmptyState").style.display = (visibleCount === 0) ? "block" : "none";
        }
    </script>

</body>
</html>