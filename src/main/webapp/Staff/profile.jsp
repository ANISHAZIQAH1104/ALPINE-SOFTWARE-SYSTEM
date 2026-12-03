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

    // Semak session pengguna yang sedang login (tiada lagi fallback STAFF_CHAQI)
    String loggedUser = (String) session.getAttribute("username");
    if (loggedUser == null || loggedUser.trim().isEmpty()) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    @SuppressWarnings("unchecked")
    List<String[]> staffList = (List<String[]>) session.getAttribute("staffAccountList");
    if (staffList == null) {
        staffList = new ArrayList<>();
    }

    int userIndex = -1;
    for (int i = 0; i < staffList.size(); i++) {
        if (loggedUser.equalsIgnoreCase(safeVal(staffList.get(i), 1, ""))) {
            userIndex = i;
            break;
        }
    }

    // Ambil data profil terus daripada attribute session login semasa jika tiada dalam list
    String sessionId       = session.getAttribute("userId") != null ? String.valueOf(session.getAttribute("userId")) : "-";
    String sessionFullName = session.getAttribute("fullName") != null ? (String) session.getAttribute("fullName") : loggedUser;
    String sessionEmail    = session.getAttribute("email") != null ? (String) session.getAttribute("email") : "-";
    String sessionPhone    = session.getAttribute("phone") != null ? (String) session.getAttribute("phone") : "-";
    String sessionLevel    = session.getAttribute("assignLevel") != null ? String.valueOf(session.getAttribute("assignLevel")) : "1";
    String sessionPassword = session.getAttribute("password") != null ? (String) session.getAttribute("password") : "";

    String[] currentStaff = (userIndex >= 0)
            ? staffList.get(userIndex)
            : new String[]{sessionId, loggedUser, sessionFullName, sessionEmail, sessionPhone, sessionLevel, "ACTIVE", sessionPassword};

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

                session.setAttribute("fullName", newFullName);
                session.setAttribute("email", newEmail);
                session.setAttribute("phone", newPhone);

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
            String storedPw  = safeVal(currentStaff, 7, "");

            if (!storedPw.isEmpty() && !storedPw.equals(currentPw)) {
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
                session.setAttribute("password", newPw);

                if (userIndex >= 0) {
                    staffList.set(userIndex, currentStaff);
                    session.setAttribute("staffAccountList", staffList);
                }
                toastMsg  = "Password changed successfully.";
                toastType = "success";
            }
        }
    }

    String staffId       = safeVal(currentStaff, 0, "-");
    String staffUsername = safeVal(currentStaff, 1, loggedUser);
    String staffFullName = safeVal(currentStaff, 2, loggedUser);
    String staffEmail    = safeVal(currentStaff, 3, "-");
    String staffPhone    = safeVal(currentStaff, 4, "-");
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

            <!-- ACCOUNT DETAILS vs CHANGE PASSWORD-->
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
                        <i class="fa-solid fa-lock" style="font-size: 17px;"></i>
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