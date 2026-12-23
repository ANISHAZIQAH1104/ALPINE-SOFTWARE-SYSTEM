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
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
</head>
<body>

    <div class="login-container">
        <!-- PANEL KIRI: IDENTITI SISTEM -->
        <div class="login-brand-panel">
            <div class="brand-top">
                <div class="brand-badge">SERVICE MANAGEMENT PORTAL</div>
                <div class="login-logo" style="margin: 18px 0;">
                    <img src="${pageContext.request.contextPath}/images/ALPINE%20LOGO.png" 
                         alt="Alpine Software Solutions" 
                         style="max-width: 210px; width: 100%; height: auto; display: block;">
                </div>
            </div>

            <div class="brand-middle">
                <h2>Streamlined Client &amp; Service Operations</h2>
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

                <% if (errorMsg != null && !errorMsg.trim().isEmpty()) {
                    String displayErr = errorMsg.trim();
                    String lowerErr = displayErr.toLowerCase();
                    boolean needsAdminHint = lowerErr.contains("not found")
                            || lowerErr.contains("does not exist")
                            || lowerErr.contains("inactive")
                            || lowerErr.contains("deactivat")
                            || lowerErr.contains("disabled")
                            || lowerErr.contains("invalid")
                            || lowerErr.contains("no account");
                %>
                    <div class="alert-box error">
                        <%= displayErr %>
                        <% if (needsAdminHint && !lowerErr.contains("contact your administrator")) { %>
                            <br><span style="font-size: 12px; opacity: 0.92;">Please contact your administrator for assistance.</span>
                        <% } %>
                    </div>
                <% } %>

                <!-- Hantar terus ke AuthServlet -->
                <form action="${pageContext.request.contextPath}/AuthServlet" method="post" autocomplete="off">
                    <div class="form-group">
                        <label for="username">Username / Staff ID</label>
                        <div class="input-wrapper">
                            <i class="fa-solid fa-user input-icon" style="font-size: 15px;"></i>
                            <input type="text" id="username" name="username"
                                   value="<%= enteredUser.replace("\"", "&quot;") %>"
                                   placeholder="Enter your username or staff ID" required autofocus>
                        </div>
                    </div>

                    <div class="form-group">
                        <label for="password">Password</label>
                        <div class="input-wrapper">
                            <i class="fa-solid fa-lock input-icon" style="font-size: 15px;"></i>
                            <input type="password" id="password" name="password" placeholder="Enter your password" required>
                            <button type="button" class="toggle-pw-btn" onclick="togglePassword()" id="togglePwText">SHOW</button>
                        </div>
                    </div>

                    <button type="submit" class="btn-login">SIGN IN</button>
                </form>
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
    </script>

</body>
</html>