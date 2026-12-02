<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    String errorMsg = (String) request.getAttribute("errorMsg");
    String enteredUser = request.getAttribute("enteredUser") != null ? (String) request.getAttribute("enteredUser") : "";
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Login - Alpine Software Solutions</title>
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/css/login.css">
</head>
<body>

    <div class="login-container">
        <!-- PANEL KIRI: IDENTITI SISTEM -->
        <div class="login-brand-panel">
            <div class="brand-top">
                <div class="brand-badge">SERVICE MANAGEMENT PORTAL</div>
                <h1 class="brand-title">ALPINE</h1>
                <p class="brand-subtitle">SOFTWARE SOLUTIONS</p>
            </div>

            <div class="brand-middle">
                <h2>Streamlined Client &amp; Service Operations</h2>
                <p>Manage company packages, track service requests, and coordinate daily technical support in one unified workspace.</p>
            </div>

            <div class="brand-footer">
                &copy; 2026 Alpine Software Solutions. Internal System Access.
            </div>
        </div>

        <!-- PANEL KANAN: BORANG LOG MASUK -->
        <div class="login-form-panel">
            <div class="login-card">
                <div class="login-header">
                    <h2>Welcome Back</h2>
                    <p>Sign in with your assigned staff or administrator ID.</p>
                </div>

                <% if ("1".equals(request.getParameter("loggedOut"))) { %>
                    <div class="alert-box success">
                        You have been safely signed out of your session.
                    </div>
                <% } %>

                <% if (errorMsg != null) { %>
                    <div class="alert-box error">
                        <%= errorMsg %>
                    </div>
                <% } %>

                <!-- Hantar terus ke AuthServlet -->
                <form action="${pageContext.request.contextPath}/AuthServlet" method="post" autocomplete="off">
                    <div class="form-group">
                        <label for="username">Username / Staff ID</label>
                        <div class="input-wrapper">
                            <svg class="input-icon" width="18" height="18" viewBox="0 0 24 24" fill="currentColor">
                                <path d="M12 12c2.21 0 4-1.79 4-4s-1.79-4-4-4-4 1.79-4 4 1.79 4 4 4zm0 2c-2.67 0-8 1.34-8 4v2h16v-2c0-2.66-5.33-4-8-4z"/>
                            </svg>
                            <input type="text" id="username" name="username"
                                   value="<%= enteredUser.replace("\"", "&quot;") %>"
                                   placeholder="e.g. admin_natra or STAFF_CHAQI" required autofocus>
                        </div>
                    </div>

                    <div class="form-group">
                        <label for="password">Password</label>
                        <div class="input-wrapper">
                            <svg class="input-icon" width="18" height="18" viewBox="0 0 24 24" fill="currentColor">
                                <path d="M18 8h-1V6c0-2.76-2.24-5-5-5S7 3.24 7 6v2H6c-1.1 0-2 .9-2 2v10c0 1.1.9 2 2 2h12c1.1 0 2-.9 2-2V10c0-1.1-.9-2-2-2zm-6 9c-1.1 0-2-.9-2-2s.9-2 2-2 2 .9 2 2-.9 2-2 2zm3.1-9H8.9V6c0-1.71 1.39-3.1 3.1-3.1 1.71 0 3.1 1.39 3.1 3.1v2z"/>
                            </svg>
                            <input type="password" id="password" name="password" placeholder="Enter your password" required>
                            <button type="button" class="toggle-pw-btn" onclick="togglePassword()" id="togglePwText">SHOW</button>
                        </div>
                    </div>

                    <button type="submit" class="btn-login">SIGN IN</button>
                </form>

                <!-- PANDUAN AKAUN UJIAN PANTAS (SELARI DENGAN ORACLE DB) -->
                <div class="demo-credentials">
                    <span class="demo-title">Quick Test Credentials (Click to autofill):</span>
                    <div class="demo-chips">
                        <button type="button" class="demo-chip" onclick="fillDemo('admin_natra', '1234')">
                            Admin: <strong>admin_natra</strong>
                        </button>
                        <button type="button" class="demo-chip" onclick="fillDemo('STAFF_CHAQI', '1234')">
                            Staff: <strong>STAFF_CHAQI</strong>
                        </button>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script>
        function togglePassword() {
            const pwInput = document.getElementById("password");
            const btnText = document.getElementById("togglePwText");
            if (pwInput.type === "password") {
                pwInput.type = "text";
                btnText.textContent = "HIDE";
            } else {
                pwInput.type = "password";
                btnText.textContent = "SHOW";
            }
        }

        function fillDemo(user, pass) {
            document.getElementById("username").value = user;
            document.getElementById("password").value = pass;
        }
    </script>

</body>
</html>