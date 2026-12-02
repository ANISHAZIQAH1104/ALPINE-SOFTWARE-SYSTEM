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

    // list acc staf dalam session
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

    
    int userIndex = -1;
    for (int i = 0; i < staffList.size(); i++) {
        if (loggedUser.equalsIgnoreCase(safeVal(staffList.get(i), 1, ""))) {
            userIndex = i;
            break;
        }
    }

    String[] currentStaff = (userIndex >= 0)
            ? staffList.get(userIndex)
            : new String[]{"USR002", loggedUser, "Muhammad Chaqi", "chaqi@alpinesoft.com.my", "012-3456789", "1", "ACTIVE", "staff123"};

    String toastMsg  = null;
    String toastType = "success";
    String activeTab = "details";

    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String action = request.getParameter("action");

        if ("updateProfile".equals(action)) {
            activeTab = "details";
            String newFullName = request.getParameter("fullName") != null ? request.getParameter("fullName").trim() : "";
            String newEmail    = request.getParameter("email") != null ? request.getParameter("email").trim() : "";
            String newPhone    = request.getParameter("phone") != null ? request.getParameter("phone").trim() : "";

            if (newFullName.isEmpty() || newEmail.isEmpty()) {
                toastMsg  = "Full Name and Work Email cannot be empty.";
                toastType = "error";
            } else {
                currentStaff[2] = newFullName;
                currentStaff[3] = newEmail;
                currentStaff[4] = newPhone;
                if (userIndex >= 0) {
                    staffList.set(userIndex, currentStaff);
                    session.setAttribute("staffAccountList", staffList);
                }
                toastMsg  = "Profile details updated successfully.";
                toastType = "success";
            }

        } else if ("changePassword".equals(action)) {
            activeTab = "security";
            String currentPw = request.getParameter("currentPassword") != null ? request.getParameter("currentPassword").trim() : "";
            String newPw     = request.getParameter("newPassword") != null ? request.getParameter("newPassword").trim() : "";
            String confirmPw = request.getParameter("confirmPassword") != null ? request.getParameter("confirmPassword").trim() : "";
            String storedPw  = safeVal(currentStaff, 7, "staff123");

            if (!storedPw.equals(currentPw)) {
                toastMsg  = "Current password is incorrect.";
                toastType = "error";
            } else if (newPw.length() < 6) {
                toastMsg  = "New password must be at least 6 characters long.";
                toastType = "error";
            } else if (!newPw.equals(confirmPw)) {
                toastMsg  = "New password and confirmation do not match.";
                toastType = "error";
            } else {
                currentStaff[7] = newPw;
                if (userIndex >= 0) {
                    staffList.set(userIndex, currentStaff);
                    session.setAttribute("staffAccountList", staffList);
                }
                toastMsg  = "Password changed successfully.";
                toastType = "success";
            }
        }
    }

    String staffId       = safeVal(currentStaff, 0, "USR002");
    String staffUsername = safeVal(currentStaff, 1, "STAFF_CHAQI");
    String staffFullName = safeVal(currentStaff, 2, "Muhammad Chaqi");
    String staffEmail    = safeVal(currentStaff, 3, "chaqi@alpinesoft.com.my");
    String staffPhone    = safeVal(currentStaff, 4, "012-3456789");
    String staffLevel    = safeVal(currentStaff, 5, "1");
    String staffStatus   = safeVal(currentStaff, 6, "ACTIVE");
    String avatarInitial = staffFullName.isEmpty() ? "S" : staffFullName.substring(0, 1).toUpperCase();

    String roleBadgeLabel = "LEVEL 1 • JUNIOR STAFF";
    if ("2".equals(staffLevel)) {
        roleBadgeLabel = "LEVEL 2 • SENIOR STAFF";
    } else if ("3".equals(staffLevel)) {
        roleBadgeLabel = "LEVEL 3 • ADMINISTRATOR";
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Staff Profile - Alpine Software Solutions</title>
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/css/companyPackage.css">
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/css/adminProfile.css">
</head>
<body>

    <jsp:include page="/includes/sidebar.jsp">
        <jsp:param name="activeMenu" value="profile" />
    </jsp:include>

    <main class="main-content">
        <div class="pf-wrapper">

          
            <div class="pf-page-header">
                <h1 class="page-title" style="margin-bottom: 2px;">MY PROFILE</h1>
                <p class="pf-subtitle">Manage your staff account details and password access.</p>
            </div>

            <% if (toastMsg != null) { %>
                <div class="pf-toast <%= toastType %>">
                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round">
                        <% if ("error".equals(toastType)) { %>
                            <circle cx="12" cy="12" r="10"></circle>
                            <line x1="12" y1="8" x2="12" y2="12"></line>
                            <line x1="12" y1="16" x2="12.01" y2="16"></line>
                        <% } else { %>
                            <path d="M22 11.08V12a10 10 0 1 1-5.93-9.14"></path>
                            <polyline points="22 4 12 14.01 9 11.01"></polyline>
                        <% } %>
                    </svg>
                    <span><%= escHtml(toastMsg) %></span>
                </div>
            <% } %>

           
            <div class="pf-hero-card">
                <div class="pf-hero-left">
                    <div class="pf-avatar-lg"><%= escHtml(avatarInitial) %></div>
                    <div>
                        <div class="pf-role-row">
                            <span class="pf-role-badge"><%= escHtml(roleBadgeLabel) %></span>
                            <span class="pf-status-badge"><%= escHtml(staffStatus) %></span>
                        </div>
                        <h2 class="pf-hero-name"><%= escHtml(staffFullName) %></h2>
                        <p class="pf-hero-meta">Username: <strong><%= escHtml(staffUsername) %></strong> &nbsp;|&nbsp; System ID: <strong><%= escHtml(staffId) %></strong></p>
                    </div>
                </div>
            </div>

            <!-- ACCOUNT DETAILS vs CHANGE PASSWORD-->
            <div class="pf-tabs">
                <button type="button" class="pf-tab-btn <%= "details".equals(activeTab) ? "active" : "" %>" id="tab-btn-details" onclick="switchProfileTab('details')">
                    <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"></path>
                        <circle cx="12" cy="7" r="4"></circle>
                    </svg>
                    <span>Account Details</span>
                </button>

                <button type="button" class="pf-tab-btn <%= "security".equals(activeTab) ? "active" : "" %>" id="tab-btn-security" onclick="switchProfileTab('security')">
                    <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round">
                        <rect x="3" y="11" width="18" height="11" rx="2" ry="2"></rect>
                        <path d="M7 11V7a5 5 0 0 1 10 0v4"></path>
                    </svg>
                    <span>Change Password</span>
                </button>
            </div>

            <!-- ACCOUNT INFORMATION -->
            <section class="pf-section-card" id="panel-details" style="<%= "details".equals(activeTab) ? "" : "display: none;" %>">
                <div class="pf-card-head">
                    <div class="pf-head-icon">
                        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round">
                            <path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"></path>
                            <circle cx="12" cy="7" r="4"></circle>
                        </svg>
                    </div>
                    <div>
                        <h3>ACCOUNT INFORMATION</h3>
                        <span>Update your personal contact details</span>
                    </div>
                </div>

                <form action="${pageContext.request.contextPath}/Staff/profile.jsp" method="post">
                    <input type="hidden" name="action" value="updateProfile">

                    <div class="pf-two-col">
                        <div class="pf-field">
                            <label>System ID (Read-Only)</label>
                            <input type="text" class="pf-input locked" value="<%= escHtml(staffId) %>" readonly>
                        </div>
                        <div class="pf-field">
                            <label>Login Username (Read-Only)</label>
                            <input type="text" class="pf-input locked" value="<%= escHtml(staffUsername) %>" readonly>
                        </div>
                    </div>

                    <div class="pf-field">
                        <label for="pf-fullname">Full Name <span class="req">*</span></label>
                        <input type="text" id="pf-fullname" name="fullName" class="pf-input" value="<%= escHtml(staffFullName) %>" required>
                    </div>

                    <div class="pf-two-col">
                        <div class="pf-field">
                            <label for="pf-email">Work Email <span class="req">*</span></label>
                            <input type="email" id="pf-email" name="email" class="pf-input" value="<%= escHtml(staffEmail) %>" required>
                        </div>

                        <div class="pf-field">
                            <label for="pf-phone">Phone Number</label>
                            <input type="text" id="pf-phone" name="phone" class="pf-input" value="<%= escHtml(staffPhone) %>">
                        </div>
                    </div>

                    <div class="pf-card-footer">
                        <button type="submit" class="pf-btn-primary">SAVE CHANGES</button>
                    </div>
                </form>
            </section>

            <!-- CHANGE PASSWORD -->
            <section class="pf-section-card" id="panel-security" style="<%= "security".equals(activeTab) ? "" : "display: none;" %>">
                <div class="pf-card-head">
                    <div class="pf-head-icon">
                        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round">
                            <rect x="3" y="11" width="18" height="11" rx="2" ry="2"></rect>
                            <path d="M7 11V7a5 5 0 0 1 10 0v4"></path>
                        </svg>
                    </div>
                    <div>
                        <h3>CHANGE PASSWORD</h3>
                        <span>Update your login password</span>
                    </div>
                </div>

                <form action="${pageContext.request.contextPath}/Staff/profile.jsp" method="post" autocomplete="off">
                    <input type="hidden" name="action" value="changePassword">

                    <div class="pf-field">
                        <label for="cur-pw">Current Password <span class="req">*</span></label>
                        <div class="pf-pw-wrap">
                            <input type="password" id="cur-pw" name="currentPassword" class="pf-input" placeholder="Enter current password" required>
                            <button type="button" class="pf-pw-toggle" onclick="togglePwField('cur-pw', this)">SHOW</button>
                        </div>
                    </div>

                    <div class="pf-two-col">
                        <div class="pf-field">
                            <label for="new-pw">New Password <span class="req">*</span></label>
                            <div class="pf-pw-wrap">
                                <input type="password" id="new-pw" name="newPassword" class="pf-input" placeholder="Minimum 6 characters" required>
                                <button type="button" class="pf-pw-toggle" onclick="togglePwField('new-pw', this)">SHOW</button>
                            </div>
                        </div>

                        <div class="pf-field">
                            <label for="cfm-pw">Confirm New Password <span class="req">*</span></label>
                            <div class="pf-pw-wrap">
                                <input type="password" id="cfm-pw" name="confirmPassword" class="pf-input" placeholder="Re-enter new password" required>
                                <button type="button" class="pf-pw-toggle" onclick="togglePwField('cfm-pw', this)">SHOW</button>
                            </div>
                        </div>
                    </div>

                    <div class="pf-card-footer">
                        <button type="submit" class="pf-btn-primary">UPDATE PASSWORD</button>
                    </div>
                </form>
            </section>

            <!-- logout -->
            <div class="pf-bottom-logout">
                <a href="${pageContext.request.contextPath}/login.jsp?logout=true" class="btn-logout-clean" onclick="return confirm('Are you sure you want to sign out?');">
                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"></path>
                        <polyline points="16 17 21 12 16 7"></polyline>
                        <line x1="21" y1="12" x2="9" y2="12"></line>
                    </svg>
                    <span>LOG OUT</span>
                </a>
            </div>

        </div>
    </main>

    <script>
        function switchProfileTab(tabName) {
            const isDetails = (tabName === "details");
            document.getElementById("panel-details").style.display  = isDetails ? "block" : "none";
            document.getElementById("panel-security").style.display = isDetails ? "none" : "block";

            document.getElementById("tab-btn-details").classList.toggle("active", isDetails);
            document.getElementById("tab-btn-security").classList.toggle("active", !isDetails);
        }

        function togglePwField(inputId, btnEl) {
            const input = document.getElementById(inputId);
            if (input.type === "password") {
                input.type = "text";
                btnEl.textContent = "HIDE";
            } else {
                input.type = "password";
                btnEl.textContent = "SHOW";
            }
        }
    </script>

</body>
</html>