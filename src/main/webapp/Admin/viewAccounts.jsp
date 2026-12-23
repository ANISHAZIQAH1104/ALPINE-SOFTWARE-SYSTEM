<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List, model.Company, model.CompanyPackage" %>
<%!
    private String escHtml(String text) {
        if (text == null) return "";
        return text.replace("&", "&amp;")
                   .replace("<", "&lt;")
                   .replace(">", "&gt;")
                   .replace("\"", "&quot;")
                   .replace("'", "&#x27;");
    }

    private String formatDate(String rawDate) {
        if (rawDate == null || rawDate.trim().isEmpty()) return "-";
        String iso = rawDate.length() >= 10 ? rawDate.substring(0, 10) : rawDate;
        if (iso.contains("-")) {
            String[] p = iso.split("-");
            if (p.length == 3) return p[2] + "/" + p[1] + "/" + p[0];
        }
        return iso;
    }

    // HCI Chunking: Format nombor telefon supaya mudah dibaca
    private String formatPhoneChunk(String rawPhone) {
        if (rawPhone == null || rawPhone.trim().isEmpty() || "-".equals(rawPhone.trim())) {
            return "-";
        }
        String digits = rawPhone.replaceAll("\\D+", "");
        // Format nombor bimbit 011 (11 digit): 011-1234 5678
        if (digits.startsWith("011") && digits.length() == 11) {
            return digits.substring(0, 3) + "-" + digits.substring(3, 7) + " " + digits.substring(7);
        }
        // Format nombor bimbit biasa (10 digit): 012-345 6789
        if (digits.startsWith("01") && digits.length() == 10) {
            return digits.substring(0, 3) + "-" + digits.substring(3, 6) + " " + digits.substring(6);
        }
        // Format nombor pejabat KL/Selangor (03, 10 digit): 03-1234 5678
        if (digits.startsWith("03") && digits.length() == 10) {
            return digits.substring(0, 2) + "-" + digits.substring(2, 6) + " " + digits.substring(6);
        }
        // Format nombor pejabat negeri lain (9 digit): 07-123 4567
        if (digits.startsWith("0") && digits.length() == 9) {
            return digits.substring(0, 2) + "-" + digits.substring(2, 5) + " " + digits.substring(5);
        }
        // Format antarabangsa Malaysia (+60 / 60)
        if (digits.startsWith("60") && digits.length() >= 11) {
            String local = "0" + digits.substring(2);
            return formatPhoneChunk(local);
        }
        return rawPhone.trim();
    }
%>
<%
    String loggedUser = (String) session.getAttribute("username");
    if (loggedUser == null || loggedUser.trim().isEmpty()) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    Company company = (Company) request.getAttribute("company");
    CompanyPackage selectedCp = (CompanyPackage) request.getAttribute("companyPackage");

    if (company == null || selectedCp == null) {
        String compIdParam = request.getParameter("companyId");
        String cpIdParam   = request.getParameter("cpId");
        if (compIdParam != null && cpIdParam != null) {
            response.sendRedirect(request.getContextPath() + "/CompanyServlet?action=viewAccounts&companyId=" + escHtml(compIdParam) + "&cpId=" + escHtml(cpIdParam));
        } else {
            response.sendRedirect(request.getContextPath() + "/CompanyServlet");
        }
        return;
    }

    @SuppressWarnings("unchecked")
    List<CompanyPackage> accountList = (List<CompanyPackage>) request.getAttribute("accountList");

    String compId       = company.getCompID() != null ? company.getCompID() : "";
    String compName     = company.getCompName() != null ? company.getCompName() : "-";
    String compPhone    = company.getCompNoPhone() != null ? formatPhoneChunk(company.getCompNoPhone()) : "-";
    String pkgName      = selectedCp.getPackageName() != null ? selectedCp.getPackageName() : ("Package #" + selectedCp.getPackageID());
    String selectedCpId = selectedCp.getCompanyPackageID() != null ? selectedCp.getCompanyPackageID() : "";
    String startDate    = formatDate(selectedCp.getStartDate());
    String expiryDate   = formatDate(selectedCp.getExpiryDate());
    int totalQty        = selectedCp.getQty();

    // Semak sama ada mana-mana akaun belum diisi username
    boolean hasMissingUsername = false;
    if (accountList != null) {
        for (CompanyPackage acc : accountList) {
            String u = acc.getAccUsername();
            if (u == null || u.trim().isEmpty() || "-".equals(u.trim())) {
                hasMissingUsername = true;
                break;
            }
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Package Accounts - Alpine Software Solutions</title>
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/css/companyPackage.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        .va-wrapper { max-width: 960px; }

        .va-page-header {
            display: flex; align-items: center; gap: 14px; margin-bottom: 20px;
        }
        .btn-back-square {
            width: 38px; height: 38px; border-radius: 10px;
            background-color: transparent; border: 1.5px solid #94A3B8;
            color: #292678; display: inline-flex; align-items: center; justify-content: center;
            text-decoration: none; transition: 0.2s ease; flex-shrink: 0;
        }
        .btn-back-square:hover {
            background-color: #292678; border-color: #292678; color: #FFFFFF;
        }
        .va-page-title { font-size: 24px; font-weight: 800; color: #292678; margin: 0; letter-spacing: 0.4px; }

        .va-summary-card {
            background-color: #C7D2FE; border-radius: 24px; padding: 26px 30px; margin-bottom: 24px;
            box-shadow: 0 6px 18px rgba(41, 38, 120, 0.06);
        }
        .va-summary-top {
            display: flex; justify-content: space-between; align-items: flex-start;
            flex-wrap: wrap; gap: 12px; margin-bottom: 18px;
            padding-bottom: 14px; border-bottom: 1.5px solid rgba(41, 38, 120, 0.14);
        }
        .va-kicker {
            display: block; font-size: 11px; font-weight: 800; color: #4B5589;
            text-transform: uppercase; letter-spacing: 0.8px; margin-bottom: 4px;
        }
        .va-pkg-name { font-size: 23px; font-weight: 800; color: #1E1B4B; margin: 0; }
        .va-company-sub { font-size: 13px; font-weight: 700; color: #292678; margin-top: 4px; }

        .va-metrics-grid {
            display: grid; grid-template-columns: repeat(4, 1fr); gap: 14px;
        }
        .va-metric-box {
            background-color: rgba(255, 255, 255, 0.68); border-radius: 16px; padding: 13px 16px;
        }
        .va-label {
            display: block; font-size: 11px; font-weight: 700; color: #5A6599;
            text-transform: uppercase; letter-spacing: 0.6px; margin-bottom: 4px;
        }
        .va-value { font-size: 15px; font-weight: 800; color: #1E1B4B; }

        /* Reminder untuk isi username */
        .va-reminder-banner {
            background-color: #FEF3C7; border: 1.5px solid #F59E0B; color: #92400E;
            padding: 13px 18px; border-radius: 16px; margin-bottom: 20px;
            display: flex; align-items: center; gap: 10px;
            font-size: 13px; font-weight: 700;
        }
        .va-reminder-banner i { font-size: 16px; color: #B45309; flex-shrink: 0; }

        .va-missing-pill {
            display: inline-flex; align-items: center; gap: 6px;
            background-color: #FEF3C7; color: #B45309; border: 1px solid #F59E0B;
            padding: 4px 10px; border-radius: 10px; font-size: 11.5px; font-weight: 700;
        }

        .va-table-header {
            display: flex; justify-content: space-between; align-items: center;
            margin-bottom: 14px;
        }
        .va-table-header h3 { font-size: 17px; font-weight: 800; color: #292678; margin: 0; }

        .va-table-card {
            background-color: #FFFFFF; border-radius: 22px; overflow: hidden;
            border: 1.5px solid #C7D2FE; box-shadow: 0 6px 18px rgba(41, 38, 120, 0.05);
        }
        .va-table {
            width: 100%; border-collapse: collapse; text-align: left;
        }
        .va-table th {
            background-color: #292678; color: #FFFFFF; font-size: 12px; font-weight: 700;
            text-transform: uppercase; letter-spacing: 0.5px; padding: 14px 18px;
        }
        .va-table td {
            padding: 14px 18px; font-size: 13.5px; font-weight: 600; color: #1E1B4B;
            border-bottom: 1px solid #E2E8F0;
        }
        .va-table tr:last-child td { border-bottom: none; }
        .va-table tr.highlight-row { background-color: #EEF2FF; }

        @media (max-width: 760px) {
            .va-metrics-grid { grid-template-columns: repeat(2, 1fr); }
        }
    </style>
</head>
<body>

    <jsp:include page="/includes/sidebar.jsp">
        <jsp:param name="activeMenu" value="company" />
    </jsp:include>

    <main class="main-content">
        <div class="va-wrapper">

            <div class="va-page-header">
                <a href="${pageContext.request.contextPath}/CompanyServlet?action=view&id=<%= escHtml(compId) %>" class="btn-back-square" title="Back to Company Details">
                    <i class="fa-solid fa-chevron-left"></i>
                </a>
                <h1 class="va-page-title">PACKAGE ACCOUNTS</h1>
            </div>

            <div class="va-summary-card">
                <div class="va-summary-top">
                    <div>
                        <span class="va-kicker">Subscribed Package</span>
                        <h2 class="va-pkg-name"><%= escHtml(pkgName) %></h2>
                        <div class="va-company-sub">
                            Company: <%= escHtml(compName) %> (ID: <%= escHtml(compId) %>) &bull; Phone: <%= escHtml(compPhone) %>
                        </div>
                    </div>
                </div>

                <div class="va-metrics-grid">
                    <div class="va-metric-box">
                        <span class="va-label">Subscription ID</span>
                        <div class="va-value"><%= escHtml(selectedCpId) %></div>
                    </div>
                    <div class="va-metric-box">
                        <span class="va-label">Start Date</span>
                        <div class="va-value"><%= startDate %></div>
                    </div>
                    <div class="va-metric-box">
                        <span class="va-label">Expiry Date</span>
                        <div class="va-value"><%= expiryDate %></div>
                    </div>
                    <div class="va-metric-box">
                        <span class="va-label">Licensed Users</span>
                        <div class="va-value" style="color: #292678;"><%= totalQty %> Users</div>
                    </div>
                </div>
            </div>

            <% if (hasMissingUsername) { %>
                <div class="va-reminder-banner">
                    <i class="fa-solid fa-circle-exclamation"></i>
                    <span>Reminder: Some registered company accounts do not have a username yet. Please fill in the account username.</span>
                </div>
            <% } %>

            <div class="va-table-header">
                <h3>REGISTERED COMPANY ACCOUNTS</h3>
            </div>

            <div class="va-table-card">
                <table class="va-table">
                    <thead>
                        <tr>
                            <th>CP ID</th>
                            <th>Package</th>
                            <th>Account Code</th>
                            <th>Account Username</th>
                            <th>Validity Period</th>
                            <th>Qty</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% if (accountList != null) {
                            for (CompanyPackage acc : accountList) {
                                String accCpId = acc.getCompanyPackageID() != null ? acc.getCompanyPackageID() : "";
                                String rawUsername = acc.getAccUsername();
                                boolean isMissingUsername = (rawUsername == null || rawUsername.trim().isEmpty() || "-".equals(rawUsername.trim()));
                                boolean isSelected = !selectedCpId.isEmpty() && selectedCpId.equals(accCpId);
                        %>
                        <tr class="<%= isSelected ? "highlight-row" : "" %>">
                            <td><%= escHtml(accCpId) %></td>
                            <td><%= escHtml(acc.getPackageName() != null ? acc.getPackageName() : "-") %></td>
                            <td><%= escHtml(acc.getCompAcc() != null ? acc.getCompAcc() : "-") %></td>
                            <td>
                                <% if (isMissingUsername) { %>
                                    <span class="va-missing-pill">
                                        <i class="fa-solid fa-triangle-exclamation"></i> Please fill in username
                                    </span>
                                <% } else { %>
                                    <%= escHtml(rawUsername) %>
                                <% } %>
                            </td>
                            <td><%= formatDate(acc.getStartDate()) %> &ndash; <%= formatDate(acc.getExpiryDate()) %></td>
                            <td><%= acc.getQty() %></td>
                        </tr>
                        <% } } %>
                    </tbody>
                </table>
            </div>

        </div>
    </main>

</body>
</html>