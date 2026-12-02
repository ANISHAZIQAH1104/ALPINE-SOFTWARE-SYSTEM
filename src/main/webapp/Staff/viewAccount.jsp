<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*" %>
<%
    String compId = request.getParameter("compId") != null ? request.getParameter("compId") : "comp001";
    String pkgId  = request.getParameter("pkgId") != null ? request.getParameter("pkgId") : "PKG001";

    String pkgName = "SQL ACCOUNT";
    if ("PKG002".equalsIgnoreCase(pkgId)) {
        pkgName = "SQL PAYROLL";
    } else if ("PKG003".equalsIgnoreCase(pkgId)) {
        pkgName = "ALPINE INVENTORY SYSTEM";
    }

    String sessionKey = "accounts_" + compId + "_" + pkgId;
    List<String[]> accountList = (List<String[]>) session.getAttribute(sessionKey);

    if (accountList == null) {
        accountList = new ArrayList<>();
        accountList.add(new String[]{"ACC001", "admin_abc"});
        accountList.add(new String[]{"ACC002", "finance_abc"});
        accountList.add(new String[]{"ACC003", "staff_acct01"});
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
            <h1 class="page-title"><%= pkgName %> — ACCOUNTS</h1>
        </div>

        <div class="detail-card">
            <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 16px;">
                <h4 style="margin: 0;">REGISTERED COMPANY ACCOUNTS (<%= accountList.size() %>)</h4>
                <span class="badge badge-active">READ ONLY</span>
            </div>

            <div class="company-list" style="max-width: 100%;">
                <% for (String[] acc : accountList) { %>
                <div class="company-card" style="padding: 16px 24px;">
                    <div class="company-info">
                        <p style="margin-bottom: 4px;"><strong>Account ID:</strong> <%= acc[0] %></p>
                        <p style="margin-bottom: 0;"><strong>Account Username:</strong> <%= acc[1] %></p>
                    </div>
                </div>
                <% } %>
            </div>
        </div>
    </main>

</body>
</html>