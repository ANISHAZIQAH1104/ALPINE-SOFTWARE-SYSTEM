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
%>
<%
    String loggedUser = (String) session.getAttribute("username");
    if (loggedUser == null || loggedUser.trim().isEmpty()) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    Company company = (Company) request.getAttribute("company");
    if (company == null) {
        String idParam = request.getParameter("id");
        if (idParam != null && !idParam.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/CompanyServlet?action=view&id=" + idParam);
        } else {
            response.sendRedirect(request.getContextPath() + "/CompanyServlet");
        }
        return;
    }

    @SuppressWarnings("unchecked")
    List<CompanyPackage> companyPackages = (List<CompanyPackage>) request.getAttribute("companyPackageList");
    if (companyPackages == null) {
        companyPackages = (List<CompanyPackage>) request.getAttribute("companyPackages");
    }

    int compId         = company.getCompID();
    String compName    = company.getCompName() != null ? company.getCompName() : "-";
    String compAddr    = company.getCompAddress() != null && !company.getCompAddress().trim().isEmpty() ? company.getCompAddress() : "-";
    String compPhone   = company.getCompNoPhone() != null ? company.getCompNoPhone() : "-";
    String compContact = company.getContactPerson() != null ? company.getContactPerson() : "-";

    String msg = request.getParameter("msg");
    String err = request.getParameter("error");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>View Company - Alpine Software Solutions</title>
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/css/companyPackage.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        .vc-wrapper { max-width: 960px; }

        .vc-page-header {
            display: flex; align-items: center; gap: 14px; margin-bottom: 20px;
        }
        .btn-back-square {
            width: 38px; height: 38px; border-radius: 10px;
            background-color: transparent; border: 1.5px solid #94A3B8;
            color: #292678; display: inline-flex; align-items: center; justify-content: center;
            text-decoration: none; flex-shrink: 0;
        }
        .btn-back-square:hover {
            background-color: #292678; border-color: #292678; color: #FFFFFF;
        }
        .vc-page-title { font-size: 24px; font-weight: 800; color: #292678; margin: 0; letter-spacing: 0.4px; }

        .vc-flash {
            padding: 11px 16px; border-radius: 12px; font-size: 13px; font-weight: 700; margin-bottom: 18px;
        }
        .vc-flash-ok { background: #dcfce7; color: #166534; border: 1px solid #bbf7d0; }
        .vc-flash-err { background: #fee2e2; color: #991b1b; border: 1px solid #fecaca; }

        .vc-company-card {
            background-color: #C7D2FE; border-radius: 24px; padding: 26px 30px; margin-bottom: 28px;
            box-shadow: 0 6px 18px rgba(41, 38, 120, 0.06);
        }
        .vc-card-top {
            display: flex; justify-content: space-between; align-items: flex-start;
            flex-wrap: wrap; gap: 12px; margin-bottom: 18px;
            padding-bottom: 14px; border-bottom: 1.5px solid rgba(41, 38, 120, 0.14);
        }
        .vc-section-kicker {
            display: block; font-size: 11px; font-weight: 800; color: #4B5589;
            text-transform: uppercase; letter-spacing: 0.8px; margin-bottom: 4px;
        }
        .vc-company-name { font-size: 24px; font-weight: 800; color: #1E1B4B; margin: 0; }
        .vc-id-pill {
            background-color: #292678; color: #FFFFFF; font-size: 12px; font-weight: 700;
            padding: 6px 14px; border-radius: 14px; letter-spacing: 0.4px;
        }

        .vc-info-grid {
            display: grid; grid-template-columns: repeat(2, 1fr); gap: 14px;
        }
        .vc-info-item {
            background-color: rgba(255, 255, 255, 0.68); border-radius: 16px; padding: 13px 18px;
        }
        .vc-info-item.full-width { grid-column: 1 / -1; }
        .vc-field-label {
            display: block; font-size: 11px; font-weight: 700; color: #5A6599;
            text-transform: uppercase; letter-spacing: 0.6px; margin-bottom: 5px;
        }
        .vc-field-value {
            font-size: 14.5px; font-weight: 700; color: #1E1B4B; line-height: 1.4;
        }

        .vc-pkg-header {
            display: flex; justify-content: space-between; align-items: center;
            flex-wrap: wrap; gap: 12px; margin-bottom: 16px;
        }
        .vc-pkg-header h3 {
            font-size: 17px; font-weight: 800; color: #292678; margin: 0; letter-spacing: 0.4px;
        }
        .btn-add-pkg-solid {
            background-color: #292678; color: #FFFFFF !important; text-decoration: none !important;
            padding: 11px 22px; border-radius: 22px; font-size: 12.5px; font-weight: 800;
            letter-spacing: 0.5px; display: inline-flex; align-items: center; gap: 9px;
            box-shadow: 0 6px 14px rgba(41, 38, 120, 0.22);
        }
        .btn-add-pkg-solid:hover {
            background-color: #1B1854;
        }
        .btn-add-pkg-solid .plus-icon {
            width: 20px; height: 20px; border-radius: 50%; background-color: #FFFFFF;
            color: #292678; display: inline-flex; align-items: center; justify-content: center;
            font-size: 14px; font-weight: 900; line-height: 1;
        }

        .vc-pkg-card {
            background-color: #C7D2FE; border-radius: 24px; padding: 22px 26px;
            margin-bottom: 16px; border: 1.5px solid transparent;
        }
        .vc-pkg-top {
            display: flex; justify-content: space-between; align-items: flex-start;
            margin-bottom: 14px;
        }
        .vc-pkg-title { font-size: 19px; font-weight: 800; color: #1E1B4B; margin-bottom: 4px; }
        .vc-pkg-code {
            display: inline-block; font-size: 12px; font-weight: 700; color: #4B5589;
            background-color: rgba(255, 255, 255, 0.7); padding: 4px 10px; border-radius: 10px;
        }
        .vc-pkg-metrics {
            display: grid; grid-template-columns: repeat(3, 1fr); gap: 12px; margin-bottom: 14px;
        }
        .vc-metric-box {
            background-color: rgba(255, 255, 255, 0.68); border-radius: 14px; padding: 10px 14px;
        }
        .vc-metric-box .vc-field-value { font-size: 14px; }

        .vc-username-form {
            display: flex; gap: 10px; align-items: center; flex-wrap: wrap;
            background-color: rgba(255, 255, 255, 0.75); border-radius: 14px; padding: 10px 14px;
        }
        .vc-username-form label {
            font-size: 11px; font-weight: 800; color: #4B5589; text-transform: uppercase;
            letter-spacing: 0.5px; margin: 0; white-space: nowrap;
        }
        .vc-username-input {
            flex: 1; min-width: 180px; padding: 8px 12px; border: 1.5px solid #94A3B8;
            border-radius: 10px; font-size: 13.5px; color: #1E1B4B; background: #FFFFFF;
        }
        .vc-username-input:focus {
            outline: none; border-color: #292678;
        }
        .btn-save-user {
            background-color: #292678; color: #FFFFFF; border: none;
            padding: 8px 18px; border-radius: 10px; font-size: 12px; font-weight: 800;
            cursor: pointer; letter-spacing: 0.4px;
        }
        .btn-save-user:hover { background-color: #1B1854; }

        @media (max-width: 720px) {
            .vc-info-grid, .vc-pkg-metrics { grid-template-columns: 1fr; }
        }
    </style>
</head>
<body>

    <jsp:include page="/includes/sidebar.jsp">
        <jsp:param name="activeMenu" value="company" />
    </jsp:include>

    <main class="main-content">
        <div class="vc-wrapper">

            <!-- HEADER HALAMAN -->
            <div class="vc-page-header">
                <a href="${pageContext.request.contextPath}/CompanyServlet" class="btn-back-square" title="Back to Company List">
                    <i class="fa-solid fa-chevron-left"></i>
                </a>
                <h1 class="vc-page-title">COMPANY DETAILS</h1>
            </div>

            <% if (msg != null && !msg.trim().isEmpty()) { %>
                <div class="vc-flash vc-flash-ok"><i class="fa-solid fa-circle-check"></i> <%= escHtml(msg) %></div>
            <% } %>
            <% if (err != null && !err.trim().isEmpty()) { %>
                <div class="vc-flash vc-flash-err"><i class="fa-solid fa-circle-exclamation"></i> <%= escHtml(err) %></div>
            <% } %>

            <!-- COMPANY INFORMATION -->
            <div class="vc-company-card">
                <div class="vc-card-top">
                    <div>
                        <span class="vc-section-kicker">Company Profile</span>
                        <h2 class="vc-company-name"><%= escHtml(compName) %></h2>
                    </div>
                    <span class="vc-id-pill">ID: <%= compId %></span>
                </div>

                <div class="vc-info-grid">
                    <div class="vc-info-item">
                        <span class="vc-field-label">Phone Number</span>
                        <div class="vc-field-value"><%= escHtml(compPhone) %></div>
                    </div>

                    <div class="vc-info-item">
                        <span class="vc-field-label">Contact Person</span>
                        <div class="vc-field-value"><%= escHtml(compContact) %></div>
                    </div>

                    <div class="vc-info-item full-width">
                        <span class="vc-field-label">Company Address</span>
                        <div class="vc-field-value"><%= escHtml(compAddr) %></div>
                    </div>
                </div>
            </div>

            <!-- COMPANY PACKAGE & BUTANG + ADD PACKAGE -->
            <div class="vc-pkg-header">
                <h3>SUBSCRIBED ACCOUNTS &amp; PACKAGES</h3>
                <a href="${pageContext.request.contextPath}/CompanyServlet?action=addForm&companyId=<%= compId %>" class="btn-add-pkg-solid">
                    <span class="plus-icon">+</span> ADD PACKAGE
                </a>
            </div>

            <!-- SENARAI AKAUN & PAKEJ SYARIKAT -->
            <% if (companyPackages == null || companyPackages.isEmpty()) { %>
                <div class="vc-pkg-card" style="text-align: center; color: #4B5589; font-weight: 600;">
                    No software packages subscribed by this company yet.
                </div>
            <% } else {
                for (CompanyPackage cp : companyPackages) {
                    String pkgTitle = cp.getPackageName() != null ? cp.getPackageName() : ("Package #" + cp.getPackageID());
                    String accCode  = cp.getCompAcc() != null ? cp.getCompAcc() : "-";
                    String accUser  = cp.getAccUsername() != null ? cp.getAccUsername() : "";
            %>
            <div class="vc-pkg-card">
                <div class="vc-pkg-top">
                    <div>
                        <div class="vc-pkg-title"><%= escHtml(pkgTitle) %></div>
                        <span class="vc-pkg-code">Account Code: <strong><%= escHtml(accCode) %></strong> &bull; ID: CP-<%= cp.getCompanyPackageID() %></span>
                    </div>
                    <span class="badge badge-active">ACTIVE</span>
                </div>

                <div class="vc-pkg-metrics">
                    <div class="vc-metric-box">
                        <span class="vc-field-label">Start Date</span>
                        <div class="vc-field-value"><%= formatDate(cp.getStartDate()) %></div>
                    </div>
                    <div class="vc-metric-box">
                        <span class="vc-field-label">Expiry Date</span>
                        <div class="vc-field-value"><%= formatDate(cp.getExpiryDate()) %></div>
                    </div>
                    <div class="vc-metric-box">
                        <span class="vc-field-label">Account Status</span>
                        <div class="vc-field-value" style="color: <%= accUser.trim().isEmpty() ? "#b45309" : "#15803d" %>;">
                            <%= accUser.trim().isEmpty() ? "Pending Username" : "Assigned" %>
                        </div>
                    </div>
                </div>

                <!-- Borang terus isi & simpan Account Username -->
                <form action="${pageContext.request.contextPath}/CompanyServlet" method="post" class="vc-username-form">
                    <input type="hidden" name="action" value="updateAccUsername">
                    <input type="hidden" name="companyPackageID" value="<%= cp.getCompanyPackageID() %>">
                    <input type="hidden" name="compID" value="<%= compId %>">
                    <label for="user-<%= cp.getCompanyPackageID() %>">Account Username:</label>
                    <input type="text"
                           id="user-<%= cp.getCompanyPackageID() %>"
                           name="accUsername"
                           class="vc-username-input"
                           value="<%= escHtml(accUser) %>"
                           placeholder="Enter username for <%= escHtml(accCode) %>..."
                           required>
                    <button type="submit" class="btn-save-user">SAVE</button>
                </form>
            </div>
            <% } } %>

        </div>
    </main>

</body>
</html>