<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.lang.reflect.Method" %>
<%!
    private String escHtml(String text) {
        if (text == null) return "";
        return text.replace("&", "&amp;")
                   .replace("<", "&lt;")
                   .replace(">", "&gt;")
                   .replace("\"", "&quot;")
                   .replace("'", "&#x27;");
    }

    private String getProp(Object obj, String... getterNames) {
        if (obj == null) return "";
        for (String name : getterNames) {
            try {
                Method m = obj.getClass().getMethod(name);
                Object res = m.invoke(obj);
                if (res != null && !String.valueOf(res).trim().isEmpty()) {
                    return String.valueOf(res).trim();
                }
            } catch (Exception ignored) {}
        }
        return "";
    }
%>
<%
    request.setCharacterEncoding("UTF-8");
    String ctx = request.getContextPath();

    // 1. Pastikan sesi sah
    String loggedUser = (session != null) ? (String) session.getAttribute("username") : null;
    if (loggedUser == null || loggedUser.trim().isEmpty()) {
        response.sendRedirect(ctx + "/login.jsp");
        return;
    }

    // 2. Pastikan halaman dimuatkan melalui ProfileServlet supaya data DB terkini diperoleh
    Object userProfile = request.getAttribute("userProfile");
    if (userProfile == null) {
        response.sendRedirect(ctx + "/ProfileServlet");
        return;
    }

    String staffId = getProp(userProfile, "getUserID", "getId");
    if (staffId.isEmpty() && session.getAttribute("userID") != null) {
        staffId = String.valueOf(session.getAttribute("userID"));
    }
    if (staffId.isEmpty()) staffId = "-";

    String staffUsername = getProp(userProfile, "getUsername", "getUserName");
    if (staffUsername.isEmpty()) staffUsername = loggedUser;

    String staffFullName = getProp(userProfile, "getFullName", "getUserFullName", "getName");
    if (staffFullName.isEmpty()) staffFullName = staffUsername;

    String staffEmail = getProp(userProfile, "getEmail", "getUserEmail");
    if (staffEmail.isEmpty()) staffEmail = "-";

    String staffPhone = getProp(userProfile, "getUserContact", "getPhone", "getContact", "getPhoneNo");
    if (staffPhone.isEmpty()) staffPhone = "-";

    String staffLevel = getProp(userProfile, "getUserLevel", "getAssignLevel", "getLevel");
    if (staffLevel.isEmpty() && session.getAttribute("userLevel") != null) {
        staffLevel = String.valueOf(session.getAttribute("userLevel"));
    }
    if (staffLevel.isEmpty() && session.getAttribute("assignLevel") != null) {
        staffLevel = String.valueOf(session.getAttribute("assignLevel"));
    }
    if (staffLevel.isEmpty()) staffLevel = "1";

    String staffStatus = getProp(userProfile, "getUserStatus", "getStatus");
    if (staffStatus.isEmpty()) staffStatus = "ACTIVE";

    String avatarInitial = staffFullName.isEmpty() ? "S" : staffFullName.substring(0, 1).toUpperCase();

    String roleBadgeLabel = "LEVEL 1 • JUNIOR STAFF";
    if ("2".equals(staffLevel)) {
        roleBadgeLabel = "LEVEL 2 • SENIOR STAFF";
    } else if ("3".equals(staffLevel)) {
        roleBadgeLabel = "LEVEL 3 • STAFF";
    }

    String toastMsg  = null;
    String toastType = "success";
    if ("1".equals(request.getParameter("updated"))) {
        toastMsg  = "Profile details updated successfully.";
        toastType = "success";
    } else if (request.getAttribute("errorMsg") != null) {
        toastMsg  = String.valueOf(request.getAttribute("errorMsg"));
        toastType = "error";
    }

    String activeTab = "security".equals(request.getParameter("tab")) ? "security" : "details";
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Staff Profile - Alpine Software Solutions</title>
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/css/companyPackage.css">
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/css/adminProfile.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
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
                    <% if ("error".equals(toastType)) { %>
                        <i class="fa-solid fa-circle-exclamation" style="font-size: 18px;"></i>
                    <% } else { %>
                        <i class="fa-regular fa-circle-check" style="font-size: 18px;"></i>
                    <% } %>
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

            <!-- ACCOUNT DETAILS vs CHANGE PASSWORD -->
            <div class="pf-tabs">
                <button type="button" class="pf-tab-btn <%= "details".equals(activeTab) ? "active" : "" %>" id="tab-btn-details" onclick="switchProfileTab('details')">
                    <i class="fa-regular fa-user" style="font-size: 14px;"></i>
                    <span>Account Details</span>
                </button>

                <button type="button" class="pf-tab-btn <%= "security".equals(activeTab) ? "active" : "" %>" id="tab-btn-security" onclick="switchProfileTab('security')">
                    <i class="fa-solid fa-lock" style="font-size: 14px;"></i>
                    <span>Change Password</span>
                </button>
            </div>

            <!-- ACCOUNT INFORMATION -->
            <section class="pf-section-card" id="panel-details" style="<%= "details".equals(activeTab) ? "" : "display: none;" %>">
                <div class="pf-card-head">
                    <div class="pf-head-icon">
                        <i class="fa-regular fa-user" style="font-size: 17px;"></i>
                    </div>
                    <div>
                        <h3>ACCOUNT INFORMATION</h3>
                        <span>Update your personal contact details</span>
                    </div>
                </div>

                <form action="${pageContext.request.contextPath}/ProfileServlet" method="post">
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
                            <input type="email" id="pf-email" name="email" class="pf-input" value="<%= "-".equals(staffEmail) ? "" : escHtml(staffEmail) %>" required>
                        </div>

                        <div class="pf-field">
                            <label for="pf-phone">Phone Number</label>
                            <input type="text" id="pf-phone" name="userContact" class="pf-input" value="<%= "-".equals(staffPhone) ? "" : escHtml(staffPhone) %>">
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
                        <i class="fa-solid fa-lock" style="font-size: 17px;"></i>
                    </div>
                    <div>
                        <h3>CHANGE PASSWORD</h3>
                        <span>Update your login password</span>
                    </div>
                </div>

                <form action="${pageContext.request.contextPath}/ProfileServlet" method="post" autocomplete="off">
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
                                <input type="password" id="new-pw" name="userPass" class="pf-input" placeholder="Minimum 6 characters" minlength="6" required>
                                <button type="button" class="pf-pw-toggle" onclick="togglePwField('new-pw', this)">SHOW</button>
                            </div>
                        </div>

                        <div class="pf-field">
                            <label for="cfm-pw">Confirm New Password <span class="req">*</span></label>
                            <div class="pf-pw-wrap">
                                <input type="password" id="cfm-pw" name="confirmPassword" class="pf-input" placeholder="Re-enter new password" minlength="6" required>
                                <button type="button" class="pf-pw-toggle" onclick="togglePwField('cfm-pw', this)">SHOW</button>
                            </div>
                        </div>
                    </div>

                    <div class="pf-card-footer">
                        <button type="submit" class="pf-btn-primary">UPDATE PASSWORD</button>
                    </div>
                </form>
            </section>

            <!-- LOG OUT -->
            <div class="pf-bottom-logout">
                <a href="${pageContext.request.contextPath}/AuthServlet?action=logout" class="btn-logout-clean" onclick="return confirm('Are you sure you want to sign out?');">
                    <i class="fa-solid fa-right-from-bracket" style="font-size: 15px;"></i>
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