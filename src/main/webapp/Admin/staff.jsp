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

    private String escJs(String text) {
        if (text == null) return "";
        return text.replace("\\", "\\\\")
                   .replace("\"", "\\\"")
                   .replace("'", "\\'")
                   .replace("\n", " ")
                   .replace("\r", "");
    }
%>
<%
    request.setCharacterEncoding("UTF-8");

    String loggedUser = (String) session.getAttribute("username");
    if (loggedUser == null || loggedUser.trim().isEmpty()) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    // Jika dibuka terus melalui /Admin/staff.jsp tanpa lalu StaffServlet, redirect ke StaffServlet
    @SuppressWarnings("unchecked")
    List<User> staffList = (List<User>) request.getAttribute("staffList");
    if (staffList == null) {
        response.sendRedirect(request.getContextPath() + "/StaffServlet");
        return;
    }

    String toastMsg  = (String) session.getAttribute("toastMsg");
    String toastType = (String) session.getAttribute("toastType");
    session.removeAttribute("toastMsg");
    session.removeAttribute("toastType");
    if (toastType == null) toastType = "success";

    int totalStaff  = staffList.size();
    int activeCount = 0;
    for (User u : staffList) {
        String st = u.getUserStatus() != null ? u.getUserStatus().trim() : "ACTIVE";
        if (!"INACTIVE".equalsIgnoreCase(st)) {
            activeCount++;
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Staff Management - Alpine Software Solutions</title>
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

        .btn-open-register {
            background-color: #292678;
            color: #FFFFFF;
            border: none;
            padding: 10px 24px;
            border-radius: 16px;
            font-family: 'Poppins', sans-serif;
            font-size: 13px;
            font-weight: 700;
            letter-spacing: 0.5px;
            text-transform: uppercase;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
            box-shadow: 0 3px 8px rgba(41, 38, 120, 0.2);
            transition: all 0.2s ease;
        }
        .btn-open-register:hover {
            background-color: #1D1A5B;
            transform: translateY(-1px);
            box-shadow: 0 6px 14px rgba(41, 38, 120, 0.24);
        }
        .btn-open-register i {
            font-size: 15px;
            color: #FFFFFF;
        }

        .sm-toast {
            padding: 12px 18px; border-radius: 16px; font-size: 13px; font-weight: 700;
            margin-bottom: 18px; display: flex; align-items: center; gap: 10px;
        }
        .sm-toast.success { background-color: #DCFCE7; border: 1.5px solid #22C55E; color: #15803D; }
        .sm-toast.error { background-color: #FEE2E2; border: 1.5px solid #EF4444; color: #B91C1C; }

        .sm-toolbar {
            display: flex; justify-content: space-between; align-items: center;
            flex-wrap: wrap; gap: 12px; margin-bottom: 16px;
        }
        .sm-search-box { position: relative; flex: 1; min-width: 240px; max-width: 380px; }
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

        .sm-list-container { display: flex; flex-direction: column; gap: 10px; }
        .sm-grid-row {
            display: grid; grid-template-columns: 1.7fr 1.4fr 145px 100px 115px;
            align-items: center; gap: 12px; padding: 14px 20px; border-radius: 18px;
        }
        .sm-header-row { background-color: #A5B4FC; color: #1E1B4B; font-size: 11px; font-weight: 800; letter-spacing: 0.5px; }
        .sm-data-row { background-color: #C7D2FE; transition: 0.18s ease; border: 1.5px solid transparent; }
        .sm-data-row:hover { border-color: rgba(41, 38, 120, 0.35); transform: translateY(-1px); }
        .sm-data-row.is-inactive { opacity: 0.78; background-color: #E2E8F0; }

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

        .sm-primary-badge {
            display: inline-block;
            background-color: #E0E7FF;
            color: #292678;
            border: 1px solid rgba(41, 38, 120, 0.25);
            padding: 6px 14px;
            border-radius: 12px;
            font-size: 10.5px;
            font-weight: 800;
            letter-spacing: 0.4px;
        }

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
        .sm-head-icon.warn { background-color: #DC2626; }
        .sm-head-icon.ok   { background-color: #15803D; }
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
        .sm-field > label { display: block; font-size: 11.5px; font-weight: 700; color: #292678; margin-bottom: 5px; }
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
        .sm-lvl-option { display: block; cursor: pointer; margin: 0 !important; position: relative; }
        .sm-lvl-option input[type="radio"] { position: absolute; opacity: 0; pointer-events: none; }
        .sm-lvl-box {
            display: block; background-color: #FFFFFF; border: 1.5px solid #C7D2FE;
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

        .sm-confirm-box {
            background-color: #FFFFFF;
            border: 1.5px solid #C7D2FE;
            border-radius: 16px;
            padding: 16px 18px;
            font-size: 13px;
            color: #1E293B;
            line-height: 1.6;
        }
        .sm-confirm-box strong { color: #1E1B4B; }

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
        .sm-btn-submit.danger { background-color: #DC2626; }
        .sm-btn-submit.danger:hover { background-color: #B91C1C; }
        .sm-btn-submit.success { background-color: #15803D; }
        .sm-btn-submit.success:hover { background-color: #166534; }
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
                    <p class="sm-subtitle">Showing <strong><%= activeCount %> active</strong> out of <%= totalStaff %> registered users.</p>
                </div>

                <button type="button" class="btn-open-register" onclick="openRegisterModal()">
                    <i class="fa-solid fa-plus"></i>
                    <span>REGISTER STAFF</span>
                </button>
            </div>

            <% if (toastMsg != null) { %>
                <div class="sm-toast <%= escHtml(toastType) %>">
                    <i class="fa-regular <%= "error".equalsIgnoreCase(toastType) ? "fa-circle-xmark" : "fa-circle-check" %>" style="font-size: 18px;"></i>
                    <span><%= escHtml(toastMsg) %></span>
                </div>
            <% } %>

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

            <!--STAFF LIST-->
            <div class="sm-list-container" id="staffDirectoryList">
                <div class="sm-grid-row sm-header-row">
                    <span>STAFF PROFILE</span>
                    <span>CONTACT</span>
                    <span>ASSIGN LEVEL</span>
                    <span>STATUS</span>
                    <span style="text-align: right;">ACTION</span>
                </div>

                <% if (staffList.isEmpty()) { %>
                    <div class="sm-empty-state">
                        No staff accounts registered yet. Click <strong>+ REGISTER STAFF</strong> to create an account.
                    </div>
                <% } else {
                    for (User u : staffList) {
                        String uId     = u.getUserID() != null ? u.getUserID() : "";
                        String uName   = u.getUsername() != null ? u.getUsername() : "-";
                        String uRole   = u.getUserRole() != null ? u.getUserRole().toUpperCase() : "STAFF";
                        String uStatus = (u.getUserStatus() != null && !u.getUserStatus().trim().isEmpty())
                                         ? u.getUserStatus().trim().toUpperCase()
                                         : "ACTIVE";
                        int uLevel     = u.getUserLevel();

                        // Ambil terus dari kolum berasingan (selaras dengan ERD baharu)
                        String fName  = (u.getFullName() != null && !u.getFullName().trim().isEmpty()) ? u.getFullName().trim() : uName;
                        String uEmail = (u.getUserEmail() != null && !u.getUserEmail().trim().isEmpty()) ? u.getUserEmail().trim() : "-";
                        String uPhone = (u.getUserContact() != null && !u.getUserContact().trim().isEmpty()) ? u.getUserContact().trim() : "";

                        // Sokongan fallback untuk rekod lama jika masih guna format "Full Name | email | phone"
                        if (uPhone.contains("|")) {
                            String[] parts = uPhone.split("\\s*\\|\\s*");
                            if (u.getFullName() == null || u.getFullName().trim().isEmpty()) {
                                fName = (parts.length > 0 && !parts[0].isEmpty()) ? parts[0] : uName;
                            }
                            if ("-".equals(uEmail)) {
                                uEmail = (parts.length > 1 && !parts[1].isEmpty()) ? parts[1] : "-";
                            }
                            uPhone = (parts.length > 2) ? parts[2] : "";
                        } else if ("-".equals(uEmail) && uPhone.contains("@")) {
                            uEmail = uPhone;
                            uPhone = "";
                        }

                        boolean isActive       = !"INACTIVE".equalsIgnoreCase(uStatus);
                        String statusText      = isActive ? "ACTIVE" : "INACTIVE";
                        boolean isPrimaryAdmin = "USR001".equalsIgnoreCase(uId) || "admin".equalsIgnoreCase(uName);

                        String levelBadgeText = "Level 1 • Junior";
                        String levelBadgeCss  = "lvl-1";
                        if (uLevel == 2) {
                            levelBadgeText = "Level 2 • Senior";
                            levelBadgeCss  = "lvl-2";
                        } else if (uLevel == 3 || "ADMIN".equals(uRole)) {
                            levelBadgeText = "Level 3 • Admin";
                            levelBadgeCss  = "lvl-3";
                        }
                %>
                <div class="sm-grid-row sm-data-row staff-row-item <%= isActive ? "" : "is-inactive" %>"
                     data-level="<%= uLevel %>"
                     data-search="<%= escHtml((uId + " " + uName + " " + fName + " " + uEmail + " " + uPhone + " " + statusText).toLowerCase()) %>">

                    <div class="sm-user-cell">
                        <div class="sm-avatar"><%= escHtml(fName.isEmpty() ? "S" : fName.substring(0, 1).toUpperCase()) %></div>
                        <div>
                            <div class="sm-fullname"><%= escHtml(fName) %></div>
                            <div class="sm-username"><%= escHtml(uName) %> &bull; <span style="opacity:0.75;"><%= escHtml(uId) %></span></div>
                        </div>
                    </div>

                    <div class="sm-contact-cell">
                        <div class="sm-email"><%= escHtml(uEmail) %></div>
                        <div class="sm-phone phone-chunk"><%= escHtml(uPhone) %></div>
                    </div>

                    <div>
                        <span class="sm-lvl-badge <%= levelBadgeCss %>"><%= levelBadgeText %></span>
                    </div>

                    <div>
                        <span class="sm-status-badge <%= isActive ? "active" : "inactive" %>">
                            <%= statusText %>
                        </span>
                    </div>

                    <div style="text-align: right;">
                        <% if (isPrimaryAdmin) { %>
                            <span class="sm-primary-badge" title="Primary Admin cannot be deactivated">PRIMARY</span>
                        <% } else { %>
                            <button type="button"
                                    class="sm-btn-toggle <%= isActive ? "deactivate" : "activate" %>"
                                    onclick="openToggleModal('<%= escJs(uId) %>', '<%= escJs(fName) %>', '<%= escJs(uName) %>', <%= isActive %>)">
                                <%= isActive ? "DEACTIVATE" : "ACTIVATE" %>
                            </button>
                        <% } %>
                    </div>
                </div>
                <% } } %>

                <div id="staffEmptyState" class="sm-empty-state" style="display: none;">
                    No staff accounts match your current search or level filter.
                </div>
            </div>

        </div>
    </main>

    <!--REGISTER STAFF MODAL-->
    <div class="sm-modal-backdrop" id="registerModalBackdrop" onclick="handleBackdropClick(event)">
        <div class="sm-modal-card">
            <div class="sm-modal-top">
                <div class="sm-modal-title-group">
                    <div class="sm-head-icon">
                        <i class="fa-solid fa-user-plus" style="font-size: 16px;"></i>
                    </div>
                    <div>
                        <h2>REGISTER STAFF ACCOUNT</h2>
                        <span>Create login credentials &amp; role level</span>
                    </div>
                </div>
                <button type="button" class="sm-modal-close" onclick="closeRegisterModal()" title="Close">&times;</button>
            </div>

            <form action="${pageContext.request.contextPath}/StaffServlet" method="post" autocomplete="off">
                <input type="hidden" name="action" value="registerStaff">

                <div class="sm-field">
                    <label for="reg-fullname">Full Name <span class="req">*</span></label>
                    <input type="text" id="reg-fullname" name="fullName" class="sm-input" placeholder="e.g. Ahmad Zulkifli" required>
                </div>

                <div class="sm-field">
                    <label>Staff Login ID / Username</label>
                    <div class="sm-input" style="background-color: #EEF2FF; color: #4B5589; font-style: italic;">
                        Auto-generated from Full Name (e.g. STAFF_AHMAD / ADMIN_AHMAD)
                    </div>
                    <span class="sm-hint">Prefix <strong>STAFF_</strong> or <strong>ADMIN_</strong> is assigned automatically based on level.</span>
                </div>

                <div class="sm-two-col">
                    <div class="sm-field">
                        <label for="reg-email">Work Email <span class="req">*</span></label>
                        <input type="email" id="reg-email" name="email" class="sm-input" placeholder="zul@alpinesoft.com.my" required>
                    </div>

                    <div class="sm-field">
                        <label for="reg-phone">Phone Number <span class="req">*</span></label>
                        <input type="text" id="reg-phone" name="phone" class="sm-input" placeholder="012-345 6789" required>
                    </div>
                </div>

                <div class="sm-field">
                    <label>Role &amp; Assignment Level <span class="req">*</span></label>
                    <div class="sm-level-grid">
                        <label class="sm-lvl-option">
                            <input type="radio" name="assignLevel" value="1" checked>
                            <span class="sm-lvl-box">
                                <strong>Level 1</strong>
                                <span>Junior Staff</span>
                            </span>
                        </label>
                        <label class="sm-lvl-option">
                            <input type="radio" name="assignLevel" value="2">
                            <span class="sm-lvl-box">
                                <strong>Level 2</strong>
                                <span>Senior Staff</span>
                            </span>
                        </label>
                        <label class="sm-lvl-option">
                            <input type="radio" name="assignLevel" value="3">
                            <span class="sm-lvl-box">
                                <strong>Level 3</strong>
                                <span>Admin</span>
                            </span>
                        </label>
                    </div>
                </div>

                <div class="sm-field" style="margin-bottom: 0;">
                    <label for="reg-password">Initial Password <span class="req">*</span></label>
                    <div class="sm-pw-wrap">
                        <input type="password" id="reg-password" name="password" class="sm-input" placeholder="Set temporary password" required>
                        <button type="button" class="sm-pw-toggle" onclick="toggleRegPassword()" id="pwToggleBtn">SHOW</button>
                    </div>
                </div>

                <div class="sm-modal-actions">
                    <button type="button" class="sm-btn-cancel" onclick="closeRegisterModal()">CANCEL</button>
                    <button type="submit" class="sm-btn-submit">CREATE ACCOUNT</button>
                </div>
            </form>
        </div>
    </div>

    <!--CONFIRM DEACTIVATE / ACTIVATE MODAL-->
    <div class="sm-modal-backdrop" id="toggleStatusBackdrop" onclick="handleToggleBackdropClick(event)">
        <div class="sm-modal-card" style="max-width: 440px;">
            <div class="sm-modal-top">
                <div class="sm-modal-title-group">
                    <div class="sm-head-icon warn" id="toggleModalIconWrap">
                        <i class="fa-solid fa-user-slash" id="toggleModalIcon" style="font-size: 16px;"></i>
                    </div>
                    <div>
                        <h2 id="toggleModalTitle">DEACTIVATE ACCOUNT</h2>
                        <span id="toggleModalSubtitle">Confirm status change</span>
                    </div>
                </div>
                <button type="button" class="sm-modal-close" onclick="closeToggleModal()" title="Close">&times;</button>
            </div>

            <form action="${pageContext.request.contextPath}/StaffServlet" method="post">
                <input type="hidden" name="action" value="toggleStatus">
                <input type="hidden" name="userId" id="toggleUserIdInput" value="">

                <div class="sm-confirm-box" id="toggleModalMessage">
                    Are you sure you want to change the status of this account?
                </div>

                <div class="sm-modal-actions">
                    <button type="button" class="sm-btn-cancel" onclick="closeToggleModal()">CANCEL</button>
                    <button type="submit" class="sm-btn-submit danger" id="toggleConfirmBtn">YES, DEACTIVATE</button>
                </div>
            </form>
        </div>
    </div>

    <!-- Phone Number Chunking Script (General) -->
    <script>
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

            const phoneInput = document.getElementById('reg-phone');
            if (phoneInput) {
                phoneInput.addEventListener('input', function() {
                    this.value = chunkPhoneNumber(this.value);
                });
            }
        });
    </script>

    <!-- Modals, Filter & Password Toggle Script -->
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

        function openToggleModal(userId, fullName, username, isCurrentlyActive) {
            document.getElementById("toggleUserIdInput").value = userId;

            const iconWrap  = document.getElementById("toggleModalIconWrap");
            const iconEl    = document.getElementById("toggleModalIcon");
            const titleEl   = document.getElementById("toggleModalTitle");
            const subEl     = document.getElementById("toggleModalSubtitle");
            const msgEl     = document.getElementById("toggleModalMessage");
            const submitBtn = document.getElementById("toggleConfirmBtn");

            if (isCurrentlyActive) {
                iconWrap.className  = "sm-head-icon warn";
                iconEl.className    = "fa-solid fa-user-slash";
                titleEl.textContent = "DEACTIVATE ACCOUNT";
                subEl.textContent   = "User will no longer be able to log in";
                msgEl.innerHTML     = "Are you sure you want to <strong>deactivate</strong> <strong>" + fullName + "</strong> (" + username + ")?<br><span style='font-size:12px;color:#64748B;'>Their past records and assignments will be preserved safely.</span>";
                submitBtn.className = "sm-btn-submit danger";
                submitBtn.textContent = "YES, DEACTIVATE";
            } else {
                iconWrap.className  = "sm-head-icon ok";
                iconEl.className    = "fa-solid fa-user-check";
                titleEl.textContent = "ACTIVATE ACCOUNT";
                subEl.textContent   = "Restore login access for this user";
                msgEl.innerHTML     = "Are you sure you want to <strong>activate</strong> <strong>" + fullName + "</strong> (" + username + ")?<br><span style='font-size:12px;color:#64748B;'>They will be able to log in again immediately.</span>";
                submitBtn.className = "sm-btn-submit success";
                submitBtn.textContent = "YES, ACTIVATE";
            }

            document.getElementById("toggleStatusBackdrop").classList.add("open");
        }

        function closeToggleModal() {
            document.getElementById("toggleStatusBackdrop").classList.remove("open");
        }

        function handleToggleBackdropClick(e) {
            if (e.target.id === "toggleStatusBackdrop") {
                closeToggleModal();
            }
        }

        function toggleRegPassword() {
            const pwInput = document.getElementById("reg-password");
            const btn = document.getElementById("pwToggleBtn");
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