<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*, model.User" %>
<%!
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
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    @SuppressWarnings("unchecked")
    List<User> staffList = (List<User>) request.getAttribute("staffList");
    if (staffList == null) {
        response.sendRedirect(request.getContextPath() + "/StaffServlet");
        return;
    }

    int totalStaff  = staffList.size();
    int activeCount = 0;
    for (User u : staffList) {
        String st = (u.getUserStatus() != null && !u.getUserStatus().trim().isEmpty())
                    ? u.getUserStatus().trim()
                    : "ACTIVE";
        if ("ACTIVE".equalsIgnoreCase(st)) {
            activeCount++;
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Staff Directory - Alpine Software Solutions</title>
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/css/companyPackage.css?v=<%= System.currentTimeMillis() %>">
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/css/serviceRequest.css?v=<%= System.currentTimeMillis() %>">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        .sm-wrapper { max-width: 1080px; }

        .sm-header {
            display: flex; justify-content: space-between; align-items: center;
            flex-wrap: wrap; gap: 16px; margin-bottom: 22px;
        }
        .sm-subtitle { font-size: 13px; color: #5A6599; font-weight: 500; margin-top: 4px; }

        .sm-toolbar {
            display: flex; justify-content: space-between; align-items: center;
            flex-wrap: wrap; gap: 12px; margin-bottom: 16px;
        }
        .sm-search-box { position: relative; flex: 1; min-width: 240px; max-width: 400px; }
        .sm-search-box i { position: absolute; left: 14px; top: 50%; transform: translateY(-50%); color: #5A6599; font-size: 14px; }
        .sm-search-box input {
            width: 100%; padding: 11px 14px 11px 40px; border-radius: 18px;
            border: 1.5px solid #C7D2FE; background-color: #FFFFFF; font-size: 13px;
            color: #1E1B4B; outline: none; box-sizing: border-box;
        }
        .sm-search-box input:focus { border-color: #292678; }

        .sm-filter-tabs { display: flex; gap: 7px; flex-wrap: wrap; }
        .sm-tab {
            background-color: #EEF2FF; color: #292678; border: 1.5px solid #C7D2FE;
            padding: 8px 14px; border-radius: 16px; font-size: 11.5px; font-weight: 700;
            cursor: pointer; transition: 0.15s ease;
        }
        .sm-tab:hover, .sm-tab.active { background-color: #292678; border-color: #292678; color: #FFFFFF; }

        /* Susunan 4 Lajur Sahaja (Tanpa Lajur Action) */
        .sm-list-container { display: flex; flex-direction: column; gap: 10px; }
        .sm-grid-row {
            display: grid; grid-template-columns: 1.7fr 1.6fr 155px 110px;
            align-items: center; gap: 14px; padding: 14px 22px; border-radius: 18px;
        }
        .sm-header-row { background-color: #A5B4FC; color: #1E1B4B; font-size: 11px; font-weight: 800; letter-spacing: 0.5px; }
        .sm-data-row { background-color: #C7D2FE; transition: 0.18s ease; border: 1.5px solid transparent; }
        .sm-data-row:hover { border-color: rgba(41, 38, 120, 0.35); transform: translateY(-1px); }

        .sm-user-cell { display: flex; align-items: center; gap: 12px; min-width: 0; }
        .sm-avatar {
            width: 38px; height: 38px; border-radius: 50%; background-color: #292678; color: #FFFFFF;
            font-size: 14px; font-weight: 800; display: flex; align-items: center; justify-content: center; flex-shrink: 0;
        }
        .sm-fullname { font-size: 14px; font-weight: 800; color: #1E1B4B; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
        .sm-username { font-size: 11.5px; font-weight: 700; color: #4B5589; }

        .sm-contact-cell { display: flex; flex-direction: column; gap: 3px; min-width: 0; }
        .sm-contact-line {
            display: flex; align-items: center; gap: 7px;
            font-size: 12.5px; font-weight: 600; color: #1E1B4B;
            white-space: nowrap; overflow: hidden; text-overflow: ellipsis;
        }
        .sm-contact-line i { color: #292678; font-size: 12px; width: 14px; text-align: center; }
        .sm-contact-line.phone { font-size: 12px; color: #374151; }

        .sm-lvl-badge { display: inline-block; padding: 4px 11px; border-radius: 10px; font-size: 11px; font-weight: 800; white-space: nowrap; }
        .sm-lvl-badge.lvl-1 { background-color: #EEF2FF; color: #292678; border: 1px solid rgba(41, 38, 120, 0.25); }
        .sm-lvl-badge.lvl-2 { background-color: #FEF3C7; color: #B45309; border: 1px solid #F59E0B; }
        .sm-lvl-badge.lvl-3 { background-color: #292678; color: #FFFFFF; }

        .sm-status-badge { display: inline-block; padding: 4px 11px; border-radius: 12px; font-size: 10.5px; font-weight: 800; }
        .sm-status-badge.active { background-color: #DCFCE7; color: #15803D; border: 1px solid #22C55E; }
        .sm-status-badge.inactive { background-color: #FEE2E2; color: #B91C1C; border: 1px solid #EF4444; }

        .sm-empty-state { background-color: #EEF2FF; color: #4B5589; text-align: center; padding: 28px; border-radius: 18px; font-size: 13px; font-weight: 600; }
    </style>
</head>
<body>

    <jsp:include page="/includes/sidebar.jsp">
        <jsp:param name="activeMenu" value="staff" />
    </jsp:include>

    <main class="main-content">
        <div class="sm-wrapper">

            <div class="sm-header">
                <div>
                    <h1 class="page-title" style="margin-bottom: 2px;">STAFF DIRECTORY</h1>
                    <p class="sm-subtitle">Showing <strong><%= activeCount %> active</strong> out of <%= totalStaff %> personnel in the team.</p>
                </div>
            </div>

            <div class="sm-toolbar">
                <div class="sm-search-box">
                    <i class="fa-solid fa-magnifying-glass"></i>
                    <input type="text" id="staffSearchInput" placeholder="Search name, username, email, or phone..." onkeyup="filterStaffDirectory()">
                </div>

                <div class="sm-filter-tabs">
                    <button type="button" class="sm-tab active" onclick="setLevelFilter('ALL', this)">All (<%= totalStaff %>)</button>
                    <button type="button" class="sm-tab" onclick="setLevelFilter('1', this)">Level 1</button>
                    <button type="button" class="sm-tab" onclick="setLevelFilter('2', this)">Level 2</button>
                    <button type="button" class="sm-tab" onclick="setLevelFilter('3', this)">Level 3</button>
                </div>
            </div>

            <!-- STAFF DIRECTORY LIST (READ-ONLY) -->
            <div class="sm-list-container" id="staffDirectoryList">
                <div class="sm-grid-row sm-header-row">
                    <span>STAFF PROFILE</span>
                    <span>EMAIL &amp; PHONE</span>
                    <span>ASSIGN LEVEL</span>
                    <span>STATUS</span>
                </div>

                <% if (staffList.isEmpty()) { %>
                    <div class="sm-empty-state">
                        No staff records found in the directory.
                    </div>
                <% } else {
                    for (User u : staffList) {
                        String uId    = u.getUserID() != null ? u.getUserID() : "";
                        String uName  = u.getUsername() != null ? u.getUsername() : "-";
                        String uRole  = u.getUserRole() != null ? u.getUserRole().toUpperCase() : "STAFF";
                        int uLevel    = u.getUserLevel();

                        // Pastikan ADMIN sentiasa diselaraskan ke Level 3 untuk lencana dan penapis
                        if ("ADMIN".equals(uRole)) {
                            uLevel = 3;
                        } else if (uLevel != 1 && uLevel != 2 && uLevel != 3) {
                            uLevel = 1;
                        }

                        // Ambil terus dari kolum berasingan (selaras dengan ERD baharu)
                        String fName  = (u.getFullName() != null && !u.getFullName().trim().isEmpty()) ? u.getFullName().trim() : uName;
                        String uEmail = (u.getUserEmail() != null && !u.getUserEmail().trim().isEmpty()) ? u.getUserEmail().trim() : "-";
                        String uPhone = (u.getUserContact() != null && !u.getUserContact().trim().isEmpty()) ? u.getUserContact().trim() : "-";

                        // Sokongan fallback untuk rekod lama jika masih guna format "Full Name | email | phone"
                        if (uPhone.contains("|")) {
                            String[] parts = uPhone.split("\\s*\\|\\s*");
                            if (u.getFullName() == null || u.getFullName().trim().isEmpty()) {
                                fName = (parts.length > 0 && !parts[0].isEmpty()) ? parts[0] : uName;
                            }
                            if ("-".equals(uEmail) && parts.length > 1 && !parts[1].isEmpty()) {
                                uEmail = parts[1];
                            }
                            uPhone = (parts.length > 2 && !parts[2].isEmpty()) ? parts[2] : "-";
                        } else if ("-".equals(uEmail) && uPhone.contains("@")) {
                            uEmail = uPhone;
                            uPhone = "-";
                        }

                        String uStatus    = (u.getUserStatus() != null && !u.getUserStatus().trim().isEmpty())
                                            ? u.getUserStatus().trim().toUpperCase()
                                            : "ACTIVE";
                        boolean isActive  = "ACTIVE".equalsIgnoreCase(uStatus);
                        String statusText = isActive ? "ACTIVE" : "INACTIVE";

                        String levelBadgeText = "Level 1 • Junior";
                        String levelBadgeCss  = "lvl-1";
                        if (uLevel == 2) {
                            levelBadgeText = "Level 2 • Senior";
                            levelBadgeCss  = "lvl-2";
                        } else if (uLevel == 3) {
                            levelBadgeText = "Level 3 • Admin";
                            levelBadgeCss  = "lvl-3";
                        }
                %>
                <div class="sm-grid-row sm-data-row staff-row-item"
                     data-level="<%= uLevel %>"
                     data-search="<%= escHtml((uId + " " + uName + " " + fName + " " + uEmail + " " + uPhone).toLowerCase()) %>">

                    <div class="sm-user-cell">
                        <div class="sm-avatar"><%= escHtml(fName.isEmpty() ? "S" : fName.substring(0, 1).toUpperCase()) %></div>
                        <div>
                            <div class="sm-fullname"><%= escHtml(fName) %></div>
                            <div class="sm-username"><%= escHtml(uName) %> &bull; <span style="opacity:0.75;"><%= escHtml(uId) %></span></div>
                        </div>
                    </div>

                    <div class="sm-contact-cell">
                        <div class="sm-contact-line">
                            <i class="fa-regular fa-envelope"></i>
                            <span><%= escHtml(uEmail) %></span>
                        </div>
                        <div class="sm-contact-line phone">
                            <i class="fa-solid fa-phone"></i>
                            <span class="phone-chunk"><%= escHtml(uPhone) %></span>
                        </div>
                    </div>

                    <div>
                        <span class="sm-lvl-badge <%= levelBadgeCss %>"><%= levelBadgeText %></span>
                    </div>

                    <div>
                        <span class="sm-status-badge <%= isActive ? "active" : "inactive" %>">
                            <%= statusText %>
                        </span>
                    </div>
                </div>
                <% } } %>

                <div id="staffEmptyState" class="sm-empty-state" style="display: none;">
                    No staff members match your current search or level filter.
                </div>
            </div>

        </div>
    </main>

    <script>
        let currentLevelFilter = "ALL";

        function setLevelFilter(lvl, btnEl) {
            currentLevelFilter = lvl;
            document.querySelectorAll(".sm-tab").forEach(b => b.classList.remove("active"));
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

        // Auto-chunking nombor telefon Malaysia
        function chunkPhoneNumber(raw) {
            if (!raw) return '';
            let digits = raw.replace(/\D+/g, '');

            if (digits.startsWith('60') && digits.length >= 11) {
                digits = '0' + digits.substring(2);
            }

            if (digits.startsWith('011')) {
                digits = digits.substring(0, 11);
                if (digits.length > 7) return digits.slice(0, 3) + '-' + digits.slice(3, 7) + ' ' + digits.slice(7);
                if (digits.length > 3) return digits.slice(0, 3) + '-' + digits.slice(3);
                return digits;
            }
            if (digits.startsWith('01')) {
                digits = digits.substring(0, 10);
                if (digits.length > 6) return digits.slice(0, 3) + '-' + digits.slice(3, 6) + ' ' + digits.slice(6);
                if (digits.length > 3) return digits.slice(0, 3) + '-' + digits.slice(3);
                return digits;
            }
            if (digits.startsWith('03')) {
                digits = digits.substring(0, 10);
                if (digits.length > 6) return digits.slice(0, 2) + '-' + digits.slice(2, 6) + ' ' + digits.slice(6);
                if (digits.length > 2) return digits.slice(0, 2) + '-' + digits.slice(2);
                return digits;
            }
            if (digits.startsWith('0')) {
                digits = digits.substring(0, 9);
                if (digits.length > 5) return digits.slice(0, 2) + '-' + digits.slice(2, 5) + ' ' + digits.slice(5);
                if (digits.length > 2) return digits.slice(0, 2) + '-' + digits.slice(2);
                return digits;
            }
            return digits;
        }

        document.addEventListener('DOMContentLoaded', function() {
            document.querySelectorAll('.phone-chunk').forEach(function(el) {
                const val = el.textContent.trim();
                el.textContent = (val && val !== '-') ? chunkPhoneNumber(val) : '-';
            });
        });
    </script>

</body>
</html>