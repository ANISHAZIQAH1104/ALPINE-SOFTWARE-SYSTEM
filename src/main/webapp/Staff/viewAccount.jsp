<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*" %>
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
    String loggedUser = (String) session.getAttribute("username");
    if (loggedUser == null || loggedUser.trim().isEmpty()) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    String compIdParam = request.getParameter("compId");
    int compId = 1;
    if (compIdParam != null && !compIdParam.trim().isEmpty()) {
        try {
            compId = Integer.parseInt(compIdParam.trim());
        } catch (NumberFormatException e) {
            compId = 1;
        }
    }

    String pkgId = request.getParameter("pkgId");
    if (pkgId == null || pkgId.trim().isEmpty()) {
        pkgId = "PKG001";
    }

    String pkgName = request.getParameter("pkgName");
    if (pkgName == null || pkgName.trim().isEmpty()) {
        if ("PKG002".equalsIgnoreCase(pkgId)) {
            pkgName = "SQL PAYROLL";
        } else if ("PKG003".equalsIgnoreCase(pkgId)) {
            pkgName = "ALPINE INVENTORY SYSTEM";
        } else {
            pkgName = "SQL ACCOUNT";
        }
    }

    String sessionKey = "accounts_" + compId + "_" + pkgId;
    @SuppressWarnings("unchecked")
    List<String[]> accountList = (List<String[]>) request.getAttribute("accountList");
    if (accountList == null) {
        @SuppressWarnings("unchecked")
        List<String[]> sessionAccounts = (List<String[]>) session.getAttribute(sessionKey);
        accountList = (sessionAccounts != null) ? sessionAccounts : new ArrayList<>();
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Package Accounts (Staff) - Alpine Software Solutions</title>
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/css/companyPackage.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
</head>
<body>

    <jsp:include page="/includes/sidebar.jsp">
        <jsp:param name="activeMenu" value="company" />
    </jsp:include>

    <main class="main-content">
        <div class="title-header">
            <a href="${pageContext.request.contextPath}/Staff/viewCompany.jsp?id=<%= compId %>" class="btn-back-square" title="Back to Company Details">
                <i class="fa-solid fa-chevron-left"></i>
            </a>
            <h1 class="page-title"><%= escHtml(pkgName) %> &mdash; ACCOUNTS</h1>
        </div>

        <div class="detail-card">
            <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 16px;">
                <h4 style="margin: 0;">REGISTERED COMPANY ACCOUNTS (<%= accountList.size() %>)</h4>
                <span class="badge badge-active">READ ONLY</span>
            </div>

            <div class="company-list" style="max-width: 100%;">
                <% if (accountList.isEmpty()) { %>
                    <div style="text-align: center; padding: 24px; color: #4B5589; font-weight: 600;">
                        No registered accounts found for this package.
                    </div>
                <% } else {
                    for (String[] acc : accountList) { %>
                    <div class="company-card" style="padding: 16px 24px;">
                        <div class="company-info">
                            <p style="margin-bottom: 4px;"><strong>Account ID:</strong> <%= escHtml(acc[0]) %></p>
                            <p style="margin-bottom: 0;"><strong>Account Username:</strong> <%= escHtml(acc[1]) %></p>
                        </div>
                    </div>
                <% } } %>
            </div>
        </div>
    </main>

</body>
</html>