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
    List<CompanyPackage> companyPackages = (List<CompanyPackage>) request.getAttribute("companyPackages");

    int compId         = company.getCompID();
    String compName    = company.getCompName() != null ? company.getCompName() : "-";
    String compAddr    = company.getCompAddress() != null && !company.getCompAddress().trim().isEmpty() ? company.getCompAddress() : "-";
    String compPhone   = company.getCompNoPhone() != null ? company.getCompNoPhone() : "-";
    String compContact = company.getContactPerson() != null ? company.getContactPerson() : "-";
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
            text-decoration: none; transition: 0.2s ease; flex-shrink: 0;
        }
        .btn-back-square:hover {
            background-color: #292678; border-color: #292678; color: #FFFFFF;
        }
        .vc-page-title { font-size: 24px; font-weight: 800; color: #292678; margin: 0; letter-spacing: 0.4px; }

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
            box-shadow: 0 6px 14px rgba(41, 38, 120, 0.22); transition: all 0.2s ease;
        }
        .btn-add-pkg-solid:hover {
            background-color: #1B1854; transform: translateY(-2px);
            box-shadow: 0 8px 18px rgba(41, 38, 120, 0.28);
        }
        .btn-add-pkg-solid .plus-icon {
            width: 20px; height: 20px; border-radius: 50%; background-color: #FFFFFF;
            color: #292678; display: inline-flex; align-items: center; justify-content: center;
            font-size: 14px; font-weight: 900; line-height: 1;
        }

        .vc-pkg-card {
            background-color: #C7D2FE; border-radius: 24px; padding: 24px 28px;
            margin-bottom: 18px; border: 1.5px solid transparent; transition: 0.2s ease;
        }
        .vc-pkg-card:hover { border-color: rgba(41, 38, 120, 0.3); }
        .vc-pkg-top {
            display: flex; justify-content: space-between; align-items: flex-start;
            margin-bottom: 18px;
        }
        .vc-pkg-title { font-size: 20px; font-weight: 800; color: #1E1B4B; margin-bottom: 3px; }
        .vc-pkg-code {
            display: inline-block; font-size: 12px; font-weight: 700; color: #4B5589;
            background-color: rgba(255, 255, 255, 0.65); padding: 3px 10px; border-radius: 10px;
        }
        .vc-pkg-metrics {
            display: grid; grid-template-columns: repeat(3, 1fr); gap: 14px; margin-bottom: 18px;
        }
        .vc-metric-box {
            background-color: rgba(255, 255, 255, 0.68); border-radius: 16px; padding: 12px 16px;
        }
        .vc-metric-box .vc-field-value { font-size: 16px; }
        .vc-pkg-footer {
            display: flex; justify-content: flex-end;
        }
        .btn-view-acc-solid {
            background-color: #4F46E5; color: #FFFFFF !important; text-decoration: none !important;
            padding: 10px 22px; border-radius: 18px; font-size: 12.5px; font-weight: 700;
            display: inline-flex; align-items: center; gap: 8px; transition: 0.2s ease;
        }
        .btn-view-acc-solid:hover { background-color: #3730A3; transform: translateY(-1px); }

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
                <h3>SUBSCRIBED COMPANY PACKAGES</h3>
                <a href="${pageContext.request.contextPath}/CompanyServlet?action=addForm&companyId=<%= compId %>" class="btn-add-pkg-solid">
                    <span class="plus-icon">+</span> ADD PACKAGE
                </a>
            </div>

            <!-- SENARAI PAKEJ SYARIKAT DARI ORACLE DB -->
            <% if (companyPackages == null || companyPackages.isEmpty()) { %>
                <div class="vc-pkg-card" style="text-align: center; color: #4B5589; font-weight: 600;">
                    No software packages subscribed by this company yet.
                </div>
            <% } else {
                for (CompanyPackage cp : companyPackages) {
                    String pkgTitle = cp.getPackageName() != null ? cp.getPackageName() : ("Package #" + cp.getPackageID());
            %>
            <div class="vc-pkg-card">
                <div class="vc-pkg-top">
                    <div>
                        <div class="vc-pkg-title"><%= escHtml(pkgTitle) %></div>
                        <span class="vc-pkg-code">Subscription ID: CP-<%= cp.getCompanyPackageID() %> &bull; Account: <%= escHtml(cp.getCompAcc() != null ? cp.getCompAcc() : "-") %></span>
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
                        <span class="vc-field-label">Total Quantity / Users</span>
                        <div class="vc-field-value" style="font-size: 20px; color: #292678;"><%= cp.getQty() %> Users</div>
                    </div>
                </div>

                <div class="vc-pkg-footer">
                    <a href="${pageContext.request.contextPath}/CompanyServlet?action=viewAccounts&companyId=<%= compId %>&cpId=<%= cp.getCompanyPackageID() %>" class="btn-view-acc-solid">
                        View Accounts &rarr;
                    </a>
                </div>
            </div>
            <% } } %>

        </div>
    </main>

</body>
</html>