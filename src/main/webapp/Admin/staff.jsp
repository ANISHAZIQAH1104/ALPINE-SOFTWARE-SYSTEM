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

    // Struktur rekod staf dalam session:
    // [0]=userID, [1]=username, [2]=fullName, [3]=email, [4]=phone, [5]=assignLevel ("1","2","3"), [6]=status ("ACTIVE","INACTIVE"), [7]=password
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

    String toastMsg  = null;
    String toastType = "success";
    boolean keepModalOpen = false;

    String prevFullName = "";
    String prevUsername = "";
    String prevEmail    = "";
    String prevPhone    = "";
    String prevLevel    = "1";

    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String action = request.getParameter("action");

        if ("registerStaff".equals(action)) {
            String rawUser  = request.getParameter("username") != null ? request.getParameter("username").trim().toUpperCase() : "";
            String fullName = request.getParameter("fullName") != null ? request.getParameter("fullName").trim() : "";
            String email    = request.getParameter("email") != null ? request.getParameter("email").trim() : "";
            String phone    = request.getParameter("phone") != null ? request.getParameter("phone").trim() : "";
            String level    = request.getParameter("assignLevel") != null ? request.getParameter("assignLevel").trim() : "1";
            String password = request.getParameter("password") != null ? request.getParameter("password").trim() : "";

            prevFullName = fullName;
            prevUsername = rawUser;
            prevEmail    = email;
            prevPhone    = phone;
            prevLevel    = level;

            if (!rawUser.isEmpty() && !rawUser.startsWith("STAFF_") && !rawUser.startsWith("ADMIN_")) {
                rawUser = ("3".equals(level) ? "ADMIN_" : "STAFF_") + rawUser;
            }

            boolean duplicate = false;
            for (String[] s : staffList) {
                if (rawUser.equalsIgnoreCase(safeVal(s, 1, ""))) {
                    duplicate = true;
                    break;
                }
            }

            if (rawUser.isEmpty() || fullName.isEmpty() || password.isEmpty()) {
                toastMsg      = "Please fill in all required fields.";
                toastType     = "error";
                keepModalOpen = true;
            } else if (duplicate) {
                toastMsg      = "Username '" + rawUser + "' already exists. Please use a unique Staff ID.";
                toastType     = "error";
                keepModalOpen = true;
            } else {
                String nextUserId = String.format("USR%03d", staffList.size() + 1);
                staffList.add(0, new String[]{nextUserId, rawUser, fullName, email, phone, level, "ACTIVE", password});
                session.setAttribute("staffAccountList", staffList);
                toastMsg  = "Staff account " + rawUser + " (" + fullName + ") registered successfully!";
                toastType = "success";
                prevFullName = prevUsername = prevEmail = prevPhone = "";
                prevLevel = "1";
            }

        } else if ("toggleStatus".equals(action)) {
            String targetId = request.getParameter("userId");
            for (int i = 0; i < staffList.size(); i++) {
                String[] s = staffList.get(i);
                if (targetId != null && targetId.equalsIgnoreCase(safeVal(s, 0, ""))) {
                    String currentSt = safeVal(s, 6, "ACTIVE");
                    s[6] = "ACTIVE".equalsIgnoreCase(currentSt) ? "INACTIVE" : "ACTIVE";
                    staffList.set(i, s);
                    session.setAttribute("staffAccountList", staffList);
                    toastMsg  = "Account " + safeVal(s, 1, targetId) + " status updated to " + s[6] + ".";
                    toastType = "success";
                    break;
                }
            }
        }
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
    <title>Staff Management - Alpine Software Solutions</title>
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/css/companyPackage.css">
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/css/serviceRequest.css">
    <style>
    
        .sm-wrapper { max-width: 1080px; }

        /* Header Halaman & Butang Utama Register Staff */
        .sm-header {
            display: flex; justify-content: space-between; align-items: center;
            flex-wrap: wrap; gap: 16px; margin-bottom: 22px;
        }
        .sm-subtitle { font-size: 13px; color: #5A6599; font-weight: 500; margin-top: 4px; }

        .btn-open-register {
            background-color: #292678; color: #FFFFFF; border: none;
            padding: 12px 22px; border-radius: 22px; font-size: 12.5px; font-weight: 800;
            letter-spacing: 0.5px; cursor: pointer; display: inline-flex; align-items: center; gap: 9px;
            box-shadow: 0 6px 14px rgba(41, 38, 120, 0.22); transition: all 0.2s ease;
        }
        .btn-open-register:hover {
            background-color: #1B1854; transform: translateY(-2px);
            box-shadow: 0 8px 18px rgba(41, 38, 120, 0.28);
        }
        .btn-open-register .plus-circle {
            width: 20px; height: 20px; border-radius: 50%; background-color: #FFFFFF;
            color: #292678; display: inline-flex; align-items: center; justify-content: center;
            font-size: 14px; font-weight: 900; line-height: 1;
        }

        /* Toast Maklum Balas */
        .sm-toast {
            padding: 12px 18px; border-radius: 16px; font-size: 13px; font-weight: 700;
            margin-bottom: 18px; display: flex; align-items: center; gap: 10px;
        }
        .sm-toast.success { background-color: #DCFCE7; border: 1.5px solid #22C55E; color: #15803D; }
        .sm-toast.error { background-color: #FEE2E2; border: 1.5px solid #EF4444; color: #B91C1C; }

        /* Bar Carian & Penapis Tahap */
        .sm-toolbar {
            display: flex; justify-content: space-between; align-items: center;
            flex-wrap: wrap; gap: 12px; margin-bottom: 16px;
        }
        .sm-search-box { position: relative; flex: 1; min-width: 240px; max-width: 380px; }
        .sm-search-box svg { position: absolute; left: 14px; top: 50%; transform: translateY(-50%); color: #5A6599; }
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

        /* Jadual Direktori Staf (Full Width & Kemas) */
        .sm-list-container { display: flex; flex-direction: column; gap: 10px; }
        .sm-grid-row {
            display: grid; grid-template-columns: 1.7fr 1.4fr 145px 100px 115px;
            align-items: center; gap: 12px; padding: 14px 20px; border-radius: 18px;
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

        .sm-contact-cell { min-width: 0; }
        .sm-email { font-size: 12.5px; font-weight: 600; color: #1E1B4B; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
        .sm-phone { font-size: 11.5px; font-weight: 600; color: #4B5589; }

        .sm-lvl-badge { display: inline-block; padding: 4px 11px; border-radius: 10px; font-size: 11px; font-weight: 800; white-space: nowrap; }
        .sm-lvl-badge.lvl-1 { background-color: #EEF2FF; color: #292678; border: 1px solid rgba(41, 38, 120, 0.25); }
        .sm-lvl-badge.lvl-2 { background-color: #FEF3C7; color: #B45309; border: 1px solid #F59E0B; }
        .sm-lvl-badge.lvl-3 { background-color: #292678; color: #FFFFFF; }

        .sm-status-badge { display: inline-block; padding: 4px 11px; border-radius: 12px; font-size: 10.5px; font-weight: 800; }
        .sm-status-badge.active { background-color: #DCFCE7; color: #15803D; border: 1px solid #22C55E; }
        .sm-status-badge.inactive { background-color: #FEE2E2; color: #B91C1C; border: 1px solid #EF4444; }

        .sm-btn-toggle { padding: 7px 13px; border-radius: 12px; font-size: 10.5px; font-weight: 800; cursor: pointer; border: none; transition: 0.15s ease; }
        .sm-btn-toggle.deactivate { background-color: rgba(255, 255, 255, 0.85); color: #B91C1C; border: 1px solid rgba(185, 28, 28, 0.3); }
        .sm-btn-toggle.deactivate:hover { background-color: #DC2626; color: #FFFFFF; }
        .sm-btn-toggle.activate { background-color: #15803D; color: #FFFFFF; }
        .sm-btn-toggle.activate:hover { background-color: #166534; }

        .sm-empty-state { background-color: #EEF2FF; color: #4B5589; text-align: center; padding: 28px; border-radius: 18px; font-size: 13px; font-weight: 600; }

        
        .sm-modal-backdrop {
            position: fixed; inset: 0; background-color: rgba(15, 23, 42, 0.55);
            backdrop-filter: blur(3px); display: none; align-items: center; justify-content: center;
            z-index: 9999; padding: 20px;
        }
        .sm-modal-backdrop.open { display: flex; }

        .sm-modal-card {
            background-color: #EEF2FF; border: 2px solid #C7D2FE; border-radius: 26px;
            width: 100%; max-width: 480px; padding: 26px 28px;
            box-shadow: 0 24px 48px rgba(15, 23, 42, 0.28);
            animation: modalPop 0.18s ease-out;
        }
        @keyframes modalPop {
            from { opacity: 0; transform: scale(0.96) translateY(8px); }
            to   { opacity: 1; transform: scale(1) translateY(0); }
        }

        .sm-modal-top {
            display: flex; justify-content: space-between; align-items: center;
            padding-bottom: 14px; margin-bottom: 18px;
            border-bottom: 1.5px solid rgba(41, 38, 120, 0.14);
        }
        .sm-modal-title-group { display: flex; align-items: center; gap: 11px; }
        .sm-head-icon {
            width: 38px; height: 38px; border-radius: 13px; background-color: #292678;
            color: #FFFFFF; display: flex; align-items: center; justify-content: center; flex-shrink: 0;
        }
        .sm-modal-top h2 { font-size: 16px; font-weight: 800; color: #1E1B4B; margin: 0; }
        .sm-modal-top span { font-size: 11.5px; color: #5A6599; font-weight: 600; }

        .sm-modal-close {
            width: 32px; height: 32px; border-radius: 50%; border: none;
            background-color: rgba(41, 38, 120, 0.1); color: #292678;
            font-size: 18px; font-weight: 800; cursor: pointer;
            display: inline-flex; align-items: center; justify-content: center;
        }
        .sm-modal-close:hover { background-color: #292678; color: #FFFFFF; }

        .sm-field { margin-bottom: 14px; }
        .sm-field label { display: block; font-size: 11.5px; font-weight: 700; color: #292678; margin-bottom: 5px; }
        .sm-field .req { color: #DC2626; }
        .sm-input {
            width: 100%; padding: 11px 14px; border-radius: 14px;
            border: 1.5px solid #C7D2FE; background-color: #FFFFFF;
            font-size: 13px; font-weight: 600; color: #1E1B4B; outline: none; box-sizing: border-box;
        }
        .sm-input:focus { border-color: #292678; box-shadow: 0 0 0 3px rgba(41, 38, 120, 0.12); }
        .sm-hint { display: block; font-size: 10.5px; color: #5A6599; margin-top: 4px; }
        .sm-two-col { display: grid; grid-template-columns: 1fr 1fr; gap: 12px; }

        .sm-level-grid { display: grid; grid-template-columns: repeat(3, 1fr); gap: 8px; }
        .sm-lvl-option { cursor: pointer; margin: 0 !important; position: relative; }
        .sm-lvl-option input[type="radio"] { position: absolute; opacity: 0; pointer-events: none; }
        .sm-lvl-box {
            background-color: #FFFFFF; border: 1.5px solid #C7D2FE;
            border-radius: 12px; padding: 9px 6px; text-align: center; transition: 0.18s ease;
        }
        .sm-lvl-box strong { display: block; font-size: 12px; font-weight: 800; color: #292678; }
        .sm-lvl-box span { display: block; font-size: 10px; font-weight: 600; color: #5A6599; }
        .sm-lvl-option input[type="radio"]:checked + .sm-lvl-box {
            background-color: #292678; border-color: #292678;
        }
        .sm-lvl-option input[type="radio"]:checked + .sm-lvl-box strong,
        .sm-lvl-option input[type="radio"]:checked + .sm-lvl-box span { color: #FFFFFF; }

        .sm-pw-wrap { position: relative; display: flex; align-items: center; }
        .sm-pw-wrap .sm-input { padding-right: 58px; }
        .sm-pw-toggle {
            position: absolute; right: 12px; background: none; border: none;
            color: #292678; font-size: 10px; font-weight: 800; cursor: pointer;
        }

        .sm-modal-actions {
            display: flex; justify-content: flex-end; gap: 10px; margin-top: 18px;
        }
        .sm-btn-cancel {
            padding: 11px 18px; border-radius: 16px; border: 1.5px solid #292678;
            background-color: #FFFFFF; color: #292678; font-size: 12px; font-weight: 800; cursor: pointer;
        }
        .sm-btn-cancel:hover { background-color: #E0E7FF; }

        .sm-btn-submit {
            padding: 11px 22px; border-radius: 16px; border: none;
            background-color: #292678; color: #FFFFFF; font-size: 12px; font-weight: 800;
            cursor: pointer; display: inline-flex; align-items: center; gap: 7px;
        }
        .sm-btn-submit:hover { background-color: #1B1854; }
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
                    <h1 class="page-title" style="margin-bottom: 2px;">STAFF MANAGEMENT</h1>
                    <p class="sm-subtitle">Showing <strong><%= activeCount %> active</strong> out of <%= totalStaff %> registered personnel.</p>
                </div>

                <button type="button" class="btn-open-register" onclick="openRegisterModal()">
                    <span class="plus-circle">+</span> REGISTER STAFF
                </button>
            </div>

            <% if (toastMsg != null && !keepModalOpen) { %>
                <div class="sm-toast <%= toastType %>">
                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M22 11.08V12a10 10 0 1 1-5.93-9.14"></path>
                        <polyline points="22 4 12 14.01 9 11.01"></polyline>
                    </svg>
                    <span><%= escHtml(toastMsg) %></span>
                </div>
            <% } %>

         
            <div class="sm-toolbar">
                <div class="sm-search-box">
                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round">
                        <circle cx="11" cy="11" r="8"></circle>
                        <line x1="21" y1="21" x2="16.65" y2="16.65"></line>
                    </svg>
                    <input type="text" id="staffSearchInput" placeholder="Search name, username, or email..." onkeyup="filterStaffDirectory()">
                </div>

                <div class="sm-filter-tabs">
                    <button type="button" class="sm-tab active" onclick="setLevelFilter('ALL', this)">All (<%= totalStaff %>)</button>
                    <button type="button" class="sm-tab" onclick="setLevelFilter('1', this)">Level 1</button>
                    <button type="button" class="sm-tab" onclick="setLevelFilter('2', this)">Level 2</button>
                    <button type="button" class="sm-tab" onclick="setLevelFilter('3', this)">Level 3</button>
                </div>
            </div>

            <!--STAFF LIST-->
            <div class="sm-list-container" id="staffDirectoryList">
                <div class="sm-grid-row sm-header-row">
                    <span>STAFF PROFILE</span>
                    <span>CONTACT</span>
                    <span>ASSIGN LEVEL</span>
                    <span>STATUS</span>
                    <span style="text-align: right;">ACTION</span>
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
                <div class="sm-grid-row sm-data-row staff-row-item"
                     data-level="<%= escHtml(uLevel) %>"
                     data-search="<%= escHtml((uId + " " + uName + " " + fName + " " + uEmail).toLowerCase()) %>">

                    <div class="sm-user-cell">
                        <div class="sm-avatar"><%= escHtml(fName.substring(0, 1).toUpperCase()) %></div>
                        <div>
                            <div class="sm-fullname"><%= escHtml(fName) %></div>
                            <div class="sm-username"><%= escHtml(uName) %> &bull; <span style="opacity:0.75;"><%= escHtml(uId) %></span></div>
                        </div>
                    </div>

                    <div class="sm-contact-cell">
                        <div class="sm-email"><%= escHtml(uEmail) %></div>
                        <div class="sm-phone"><%= escHtml(uPhone) %></div>
                    </div>

                    <div>
                        <span class="sm-lvl-badge <%= levelBadgeCss %>"><%= levelBadgeText %></span>
                    </div>

                    <div>
                        <span class="sm-status-badge <%= isActive ? "active" : "inactive" %>">
                            <%= escHtml(uStat) %>
                        </span>
                    </div>

                    <div style="text-align: right;">
                        <form action="${pageContext.request.contextPath}/Admin/staff.jsp" method="post" style="display:inline;">
                            <input type="hidden" name="action" value="toggleStatus">
                            <input type="hidden" name="userId" value="<%= escHtml(uId) %>">
                            <button type="submit" class="sm-btn-toggle <%= isActive ? "deactivate" : "activate" %>">
                                <%= isActive ? "DEACTIVATE" : "ACTIVATE" %>
                            </button>
                        </form>
                    </div>
                </div>
                <% } %>

                <div id="staffEmptyState" class="sm-empty-state" style="display: none;">
                    No staff accounts match your current search or level filter.
                </div>
            </div>

        </div>
    </main>

    <!--REGISTER STAFF  -->
    <div class="sm-modal-backdrop <%= keepModalOpen ? "open" : "" %>" id="registerModalBackdrop" onclick="handleBackdropClick(event)">
        <div class="sm-modal-card">
            <div class="sm-modal-top">
                <div class="sm-modal-title-group">
                    <div class="sm-head-icon">
                        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round">
                            <path d="M16 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"></path>
                            <circle cx="8.5" cy="7" r="4"></circle>
                            <line x1="20" y1="8" x2="20" y2="14"></line>
                            <line x1="23" y1="11" x2="17" y2="11"></line>
                        </svg>
                    </div>
                    <div>
                        <h2>REGISTER STAFF ACCOUNT</h2>
                        <span>Create login credentials &amp; role level</span>
                    </div>
                </div>
                <button type="button" class="sm-modal-close" onclick="closeRegisterModal()" title="Close">&times;</button>
            </div>

            <% if (toastMsg != null && keepModalOpen) { %>
                <div class="sm-toast error" style="margin-bottom: 14px; padding: 10px 14px; font-size: 12px;">
                    <span><%= escHtml(toastMsg) %></span>
                </div>
            <% } %>

            <form action="${pageContext.request.contextPath}/Admin/staff.jsp" method="post" autocomplete="off">
                <input type="hidden" name="action" value="registerStaff">

                <div class="sm-field">
                    <label for="reg-fullname">Full Name <span class="req">*</span></label>
                    <input type="text" id="reg-fullname" name="fullName" class="sm-input" value="<%= escHtml(prevFullName) %>" placeholder="e.g. Ahmad Zulkifli" required>
                </div>

                <div class="sm-field">
                    <label for="reg-username">Staff Login ID / Username <span class="req">*</span></label>
                    <input type="text" id="reg-username" name="username" class="sm-input" value="<%= escHtml(prevUsername) %>" placeholder="e.g. STAFF_ZUL" style="text-transform: uppercase;" required>
                    <span class="sm-hint">Prefix <strong>STAFF_</strong> or <strong>ADMIN_</strong> will be auto-applied if omitted.</span>
                </div>

                <div class="sm-two-col">
                    <div class="sm-field">
                        <label for="reg-email">Work Email <span class="req">*</span></label>
                        <input type="email" id="reg-email" name="email" class="sm-input" value="<%= escHtml(prevEmail) %>" placeholder="zul@alpinesoft.com.my" required>
                    </div>

                    <div class="sm-field">
                        <label for="reg-phone">Phone Number <span class="req">*</span></label>
                        <input type="text" id="reg-phone" name="phone" class="sm-input" value="<%= escHtml(prevPhone) %>" placeholder="012-3456789" required>
                    </div>
                </div>

                <div class="sm-field">
                    <label>Role &amp; Assignment Level <span class="req">*</span></label>
                    <div class="sm-level-grid">
                        <label class="sm-lvl-option">
                            <input type="radio" name="assignLevel" value="1" <%= "1".equals(prevLevel) ? "checked" : "" %>>
                            <div class="sm-lvl-box">
                                <strong>Level 1</strong>
                                <span>Junior Staff</span>
                            </div>
                        </label>
                        <label class="sm-lvl-option">
                            <input type="radio" name="assignLevel" value="2" <%= "2".equals(prevLevel) ? "checked" : "" %>>
                            <div class="sm-lvl-box">
                                <strong>Level 2</strong>
                                <span>Senior Staff</span>
                            </div>
                        </label>
                        <label class="sm-lvl-option">
                            <input type="radio" name="assignLevel" value="3" <%= "3".equals(prevLevel) ? "checked" : "" %>>
                            <div class="sm-lvl-box">
                                <strong>Level 3</strong>
                                <span>Admin</span>
                            </div>
                        </label>
                    </div>
                </div>

                <div class="sm-field" style="margin-bottom: 0;">
                    <label for="reg-password">Initial Password <span class="req">*</span></label>
                    <div class="sm-pw-wrap">
                        <input type="password" id="reg-password" name="password" class="sm-input" value="staff123" placeholder="Set temporary password" required>
                        <button type="button" class="sm-pw-toggle" onclick="toggleRegPassword()" id="pwToggleBtn">SHOW</button>
                    </div>
                    <span class="sm-hint">Default temporary password pre-filled (<code>staff123</code>).</span>
                </div>

                <div class="sm-modal-actions">
                    <button type="button" class="sm-btn-cancel" onclick="closeRegisterModal()">CANCEL</button>
                    <button type="submit" class="sm-btn-submit">CREATE ACCOUNT</button>
                </div>
            </form>
        </div>
    </div>

    <script>
        let currentLevelFilter = "ALL";

        function openRegisterModal() {
            const modal = document.getElementById("registerModalBackdrop");
            modal.classList.add("open");
            setTimeout(() => document.getElementById("reg-fullname").focus(), 60);
        }

        function closeRegisterModal() {
            document.getElementById("registerModalBackdrop").classList.remove("open");
        }

        function handleBackdropClick(e) {
            if (e.target.id === "registerModalBackdrop") {
                closeRegisterModal();
            }
        }

        document.addEventListener("keydown", function(e) {
            if (e.key === "Escape") {
                closeRegisterModal();
            }
        });

        function toggleRegPassword() {
            const pwInput = document.getElementById("reg-password");
            const btn     = document.getElementById("pwToggleBtn");
            if (pwInput.type === "password") {
                pwInput.type = "text";
                btn.textContent = "HIDE";
            } else {
                pwInput.type = "password";
                btn.textContent = "SHOW";
            }
        }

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
    </script>

</body>
</html>