<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List, java.util.ArrayList, java.util.Map, java.util.LinkedHashMap, model.Company, model.CompanyPackage" %>
<%!
    private String escHtml(String text) {
        if (text == null) return "";
        return text.replace("&", "&amp;")
                   .replace("<", "&lt;")
                   .replace(">", "&gt;")
                   .replace("\"", "&quot;")
                   .replace("'", "&#x27;");
    }

    private String escJs(String text) {
        if (text == null) return "";
        return text.replace("\\", "\\\\")
                   .replace("\"", "\\\"")
                   .replace("'", "\\'")
                   .replace("\n", " ")
                   .replace("\r", "");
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

    // Helper: Cadangkan kod akaun seterusnya (cth: ACCST005 -> ACCST006)
    private String suggestNextAccCode(List<CompanyPackage> accList) {
        if (accList == null || accList.isEmpty()) return "";
        String lastCode = accList.get(accList.size() - 1).getCompAcc();
        if (lastCode == null || lastCode.trim().isEmpty()) return "";
        String code = lastCode.trim();
        java.util.regex.Matcher m = java.util.regex.Pattern.compile("^(.*?)(\\d+)$").matcher(code);
        if (m.matches()) {
            String prefix = m.group(1);
            String numStr = m.group(2);
            int nextNum = Integer.parseInt(numStr) + 1;
            return prefix + String.format("%0" + numStr.length() + "d", nextNum);
        }
        return code + "01";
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
            response.sendRedirect(request.getContextPath() + "/CompanyServlet?action=view&id=" + escHtml(idParam));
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

    // GROUPING: Kumpulkan akaun mengikut nama software package (1 pakej = 1 kad table)
    Map<String, List<CompanyPackage>> groupedPackages = new LinkedHashMap<>();
    if (companyPackages != null) {
        for (CompanyPackage cp : companyPackages) {
            String pkgTitle = (cp.getPackageName() != null && !cp.getPackageName().trim().isEmpty())
                    ? cp.getPackageName()
                    : ("Package #" + cp.getPackageID());
            groupedPackages.computeIfAbsent(pkgTitle, k -> new ArrayList<>()).add(cp);
        }
    }

    String compId      = company.getCompID() != null ? company.getCompID() : "";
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
        .vc-wrapper { max-width: 1080px; }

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
        .btn-add-pkg-solid:hover { background-color: #1B1854; }
        .btn-add-pkg-solid .plus-icon {
            width: 20px; height: 20px; border-radius: 50%; background-color: #FFFFFF;
            color: #292678; display: inline-flex; align-items: center; justify-content: center;
            font-size: 14px; font-weight: 900; line-height: 1;
        }

        /* 1 Kad = 1 Software Package dengan Table */
        .vc-pkg-card {
            background-color: #C7D2FE; border-radius: 24px; padding: 22px 26px;
            margin-bottom: 20px; border: 1.5px solid transparent;
        }
        .vc-pkg-top {
            display: flex; justify-content: space-between; align-items: center;
            margin-bottom: 16px; flex-wrap: wrap; gap: 10px;
        }
        .vc-pkg-actions {
            display: flex; align-items: center; gap: 10px; flex-wrap: wrap;
        }
        .vc-pkg-title { font-size: 19px; font-weight: 800; color: #1E1B4B; margin: 0; }
        .vc-pkg-count {
            font-size: 12px; font-weight: 700; color: #4B5589;
            background-color: rgba(255, 255, 255, 0.72); padding: 4px 12px; border-radius: 12px;
        }

        /* Butang Outline + ADD ACCOUNT dalam kad */
        .btn-add-acc-outline {
            background-color: #FFFFFF; color: #292678; border: 1.5px solid #292678;
            padding: 6px 14px; border-radius: 16px; font-size: 11.5px; font-weight: 800;
            cursor: pointer; letter-spacing: 0.4px; display: inline-flex; align-items: center; gap: 6px;
            transition: all 0.15s ease;
        }
        .btn-add-acc-outline:hover {
            background-color: #292678; color: #FFFFFF;
        }

        .vc-table-wrap {
            background-color: rgba(255, 255, 255, 0.88);
            border-radius: 16px;
            overflow-x: auto;
        }
        .vc-acc-table {
            width: 100%; border-collapse: collapse; min-width: 760px;
        }
        .vc-acc-table th {
            text-align: left; font-size: 11px; font-weight: 800; color: #4B5589;
            text-transform: uppercase; letter-spacing: 0.6px;
            padding: 12px 14px; border-bottom: 1.5px solid #C7D2FE;
            background-color: rgba(238, 242, 255, 0.9);
        }
        .vc-acc-table td {
            padding: 11px 14px; font-size: 13.5px; color: #1E1B4B;
            border-bottom: 1px solid #E2E8F0; vertical-align: middle;
        }
        .vc-acc-table tr:last-child td { border-bottom: none; }

        /* Gaya baris INACTIVE (soft delete) */
        .vc-acc-table tr.row-inactive {
            background-color: #F8FAFC;
            opacity: 0.62;
        }
        .vc-acc-table tr.row-inactive .vc-username-input {
            background-color: #F1F5F9;
        }

        .status-pill {
            display: inline-block; padding: 4px 10px; border-radius: 10px;
            font-size: 11.5px; font-weight: 700; white-space: nowrap;
        }
        .status-assigned { background: #dcfce7; color: #15803d; }
        .status-pending  { background: #fef3c7; color: #b45309; }
        .status-inactive { background: #fee2e2; color: #b91c1c; }

        .vc-inline-form {
            display: flex; gap: 8px; align-items: center; margin: 0;
        }
        .vc-username-input {
            flex: 1; min-width: 140px; padding: 7px 11px; border: 1.5px solid #94A3B8;
            border-radius: 9px; font-size: 13px; color: #1E1B4B; background: #FFFFFF;
        }
        .vc-username-input:focus { outline: none; border-color: #292678; }
        .btn-save-user {
            background-color: #292678; color: #FFFFFF; border: none;
            padding: 7px 14px; border-radius: 9px; font-size: 11.5px; font-weight: 800;
            cursor: pointer; letter-spacing: 0.4px; white-space: nowrap;
        }
        .btn-save-user:hover { background-color: #1B1854; }
        .btn-save-user:disabled { opacity: 0.65; cursor: not-allowed; }

        /* Butang Soft Delete Toggle (ACTIVE / INACTIVE) */
        .btn-toggle-status {
            border: 1.5px solid transparent; padding: 6px 11px; border-radius: 9px;
            font-size: 11px; font-weight: 800; cursor: pointer; letter-spacing: 0.3px;
            white-space: nowrap; transition: all 0.15s ease;
        }
        .btn-toggle-active {
            background-color: #FEE2E2; color: #B91C1C; border-color: #FCA5A5;
        }
        .btn-toggle-active:hover { background-color: #DC2626; color: #FFFFFF; }
        .btn-toggle-inactive {
            background-color: #DCFCE7; color: #15803D; border-color: #86EFAC;
        }
        .btn-toggle-inactive:hover { background-color: #16A34A; color: #FFFFFF; }

        /* Modal Popup Add Account */
        .vc-modal-overlay {
            display: none; position: fixed; inset: 0; background: rgba(15, 23, 42, 0.55);
            z-index: 9999; align-items: center; justify-content: center; padding: 16px;
        }
        .vc-modal-overlay.show { display: flex; }
        .vc-modal-box {
            background: #FFFFFF; border-radius: 22px; width: 100%; max-width: 460px;
            padding: 26px 28px; box-shadow: 0 20px 45px rgba(15, 23, 42, 0.25);
        }
        .vc-modal-header {
            display: flex; justify-content: space-between; align-items: center; margin-bottom: 18px;
        }
        .vc-modal-title { font-size: 18px; font-weight: 800; color: #292678; margin: 0; }
        .vc-modal-close {
            background: #F1F5F9; border: none; width: 32px; height: 32px; border-radius: 50%;
            color: #475569; font-size: 16px; cursor: pointer; font-weight: 700;
        }
        .vc-modal-close:hover { background: #E2E8F0; color: #0F172A; }
        .vc-modal-field { margin-bottom: 14px; }
        .vc-modal-field label {
            display: block; font-size: 11.5px; font-weight: 700; color: #4B5589;
            text-transform: uppercase; letter-spacing: 0.5px; margin-bottom: 5px;
        }
        .vc-modal-input {
            width: 100%; box-sizing: border-box; padding: 10px 13px; border: 1.5px solid #CBD5E1;
            border-radius: 11px; font-size: 13.5px; color: #1E1B4B; background: #FFFFFF;
        }
        .vc-modal-input:focus { outline: none; border-color: #292678; }
        .vc-modal-row { display: grid; grid-template-columns: 1fr 1fr; gap: 12px; }
        .vc-modal-footer {
            display: flex; justify-content: flex-end; gap: 10px; margin-top: 20px;
        }
        .btn-modal-cancel {
            background: #F1F5F9; color: #475569; border: none; padding: 10px 18px;
            border-radius: 11px; font-size: 12.5px; font-weight: 700; cursor: pointer;
        }
        .btn-modal-submit {
            background: #292678; color: #FFFFFF; border: none; padding: 10px 22px;
            border-radius: 11px; font-size: 12.5px; font-weight: 800; cursor: pointer;
        }
        .btn-modal-submit:hover { background: #1B1854; }

        @media (max-width: 720px) {
            .vc-info-grid, .vc-modal-row { grid-template-columns: 1fr; }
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
                    <span class="vc-id-pill">ID: <%= escHtml(compId) %></span>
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

            <!-- COMPANY PACKAGE & BUTANG + ADD NEW PACKAGE (UNTUK SOFTWARE LAIN) -->
            <div class="vc-pkg-header">
                <h3>SUBSCRIBED ACCOUNTS &amp; PACKAGES</h3>
                <a href="${pageContext.request.contextPath}/CompanyServlet?action=addForm&companyId=<%= escHtml(compId) %>" class="btn-add-pkg-solid">
                    <span class="plus-icon">+</span> ADD NEW PACKAGE
                </a>
            </div>

            <!-- SENARAI PAKEJ (1 TABLE PER SOFTWARE PACKAGE) -->
            <% if (groupedPackages.isEmpty()) { %>
                <div class="vc-pkg-card" style="text-align: center; color: #4B5589; font-weight: 600;">
                    No software packages subscribed by this company yet.
                </div>
            <% } else {
                for (Map.Entry<String, List<CompanyPackage>> entry : groupedPackages.entrySet()) {
                    String pkgTitle = entry.getKey();
                    List<CompanyPackage> accList = entry.getValue();
                    String pkgIdVal = accList.isEmpty() ? "" : (accList.get(0).getPackageID() != null ? accList.get(0).getPackageID() : "");
                    String nextCode = suggestNextAccCode(accList);
                    String defaultStart = accList.isEmpty() || accList.get(0).getStartDate() == null ? "" : accList.get(0).getStartDate();
                    String defaultExpiry = accList.isEmpty() || accList.get(0).getExpiryDate() == null ? "" : accList.get(0).getExpiryDate();
            %>
            <div class="vc-pkg-card">
                <div class="vc-pkg-top">
                    <div>
                        <h4 class="vc-pkg-title"><%= escHtml(pkgTitle) %></h4>
                        <span class="vc-pkg-count"><%= accList.size() %> Account<%= accList.size() > 1 ? "s" : "" %></span>
                    </div>
                    <div class="vc-pkg-actions">
                        <button type="button"
                                class="btn-add-acc-outline"
                                onclick="openAddAccountModal('<%= escJs(pkgIdVal) %>', '<%= escJs(pkgTitle) %>', '<%= escJs(nextCode) %>', '<%= escJs(defaultStart) %>', '<%= escJs(defaultExpiry) %>')">
                            <i class="fa-solid fa-plus"></i> ADD ACCOUNT
                        </button>
                        <span class="badge badge-active">ACTIVE</span>
                    </div>
                </div>

                <div class="vc-table-wrap">
                    <table class="vc-acc-table">
                        <thead>
                            <tr>
                                <th style="width: 13%;">Account Code</th>
                                <th style="width: 12%;">Start Date</th>
                                <th style="width: 12%;">Expiry Date</th>
                                <th style="width: 14%;">Status</th>
                                <th>Account Username</th>
                                <th style="width: 12%; text-align: center;">Action</th>
                            </tr>
                        </thead>
                        <tbody>
                        <% for (CompanyPackage cp : accList) {
                            String accCode = cp.getCompAcc() != null ? cp.getCompAcc() : "-";
                            String accUser = cp.getAccUsername() != null ? cp.getAccUsername() : "";
                            boolean isAssigned = !accUser.trim().isEmpty();

                            // Sokong soft delete jika model CompanyPackage ada status (fallback: ACTIVE)
                            String accStatus = "ACTIVE";
                            try {
                                java.lang.reflect.Method m = cp.getClass().getMethod("getStatus");
                                Object val = m.invoke(cp);
                                if (val != null && !val.toString().trim().isEmpty()) {
                                    accStatus = val.toString().trim().toUpperCase();
                                }
                            } catch (Exception ignore) { }
                            boolean isActive = !"INACTIVE".equalsIgnoreCase(accStatus);
                        %>
                            <tr class="<%= isActive ? "" : "row-inactive" %>" data-status="<%= isActive ? "ACTIVE" : "INACTIVE" %>">
                                <td><strong><%= escHtml(accCode) %></strong></td>
                                <td><%= formatDate(cp.getStartDate()) %></td>
                                <td><%= formatDate(cp.getExpiryDate()) %></td>
                                <td>
                                    <% if (!isActive) { %>
                                        <span class="status-pill status-inactive">Inactive</span>
                                    <% } else { %>
                                        <span class="status-pill <%= isAssigned ? "status-assigned" : "status-pending" %>">
                                            <%= isAssigned ? "Assigned" : "Pending Username" %>
                                        </span>
                                    <% } %>
                                </td>
                                <td>
                                    <form action="${pageContext.request.contextPath}/CompanyServlet" method="post" class="vc-inline-form" onsubmit="return saveAccUsername(event, this);">
                                        <input type="hidden" name="action" value="updateAccUsername">
                                        <input type="hidden" name="companyPackageID" value="<%= escHtml(cp.getCompanyPackageID()) %>">
                                        <input type="hidden" name="compID" value="<%= escHtml(compId) %>">
                                        <input type="text"
                                               name="accUsername"
                                               class="vc-username-input"
                                               value="<%= escHtml(accUser) %>"
                                               placeholder="Enter username for <%= escHtml(accCode) %>..."
                                               required>
                                        <button type="submit" class="btn-save-user">SAVE</button>
                                    </form>
                                </td>
                                <td style="text-align: center;">
                                    <button type="button"
                                            class="btn-toggle-status <%= isActive ? "btn-toggle-active" : "btn-toggle-inactive" %>"
                                            onclick="toggleAccountStatus(this, '<%= escJs(cp.getCompanyPackageID()) %>')">
                                        <%= isActive ? "DEACTIVATE" : "ACTIVATE" %>
                                    </button>
                                </td>
                            </tr>
                        <% } %>
                        </tbody>
                    </table>
                </div>
            </div>
            <% } } %>

        </div>
    </main>

    <!-- MODAL POPUP: ADD ACCOUNT (TAMBAH PC/AKAUN DALAM SOFTWARE SEDIA ADA) -->
    <div class="vc-modal-overlay" id="addAccountModal">
        <div class="vc-modal-box">
            <div class="vc-modal-header">
                <h3 class="vc-modal-title">ADD ACCOUNT</h3>
                <button type="button" class="vc-modal-close" onclick="closeAddAccountModal()">&times;</button>
            </div>
            <form action="${pageContext.request.contextPath}/CompanyServlet" method="post">
                <input type="hidden" name="action" value="addPackage">
                <input type="hidden" name="compID" value="<%= escHtml(compId) %>">
                <input type="hidden" name="packageID" id="modal-package-id" value="">

                <div class="vc-modal-field">
                    <label>Software Package</label>
                    <input type="text" id="modal-package-name" class="vc-modal-input" style="background:#F1F5F9; font-weight:700;" readonly>
                </div>

                <div class="vc-modal-row">
                    <div class="vc-modal-field">
                        <label>Starting Account Code</label>
                        <input type="text" name="compAcc" id="modal-acc-code" class="vc-modal-input" placeholder="e.g. ACCST006" required>
                    </div>
                    <div class="vc-modal-field">
                        <label>Quantity (PC / Accounts)</label>
                        <input type="number" name="quantity" id="modal-qty" class="vc-modal-input" value="1" min="1" required>
                    </div>
                </div>

                <div class="vc-modal-row">
                    <div class="vc-modal-field">
                        <label>Start Date</label>
                        <input type="date" name="startDate" id="modal-start-date" class="vc-modal-input" required>
                    </div>
                    <div class="vc-modal-field">
                        <label>Expiry Date</label>
                        <input type="date" name="expiredDate" id="modal-expiry-date" class="vc-modal-input" required>
                    </div>
                </div>

                <div class="vc-modal-field">
                    <label>Account Username (Optional)</label>
                    <input type="text" name="accUsername" class="vc-modal-input" placeholder="Leave blank if pending username">
                </div>

                <div class="vc-modal-footer">
                    <button type="button" class="btn-modal-cancel" onclick="closeAddAccountModal()">CANCEL</button>
                    <button type="submit" class="btn-modal-submit">ADD ACCOUNT</button>
                </div>
            </form>
        </div>
    </div>

    <script>
        // Modal Add Account
        function openAddAccountModal(pkgId, pkgName, nextCode, startDate, expiryDate) {
            document.getElementById('modal-package-id').value = pkgId || '';
            document.getElementById('modal-package-name').value = pkgName || '';
            document.getElementById('modal-acc-code').value = nextCode || '';
            document.getElementById('modal-qty').value = '1';
            document.getElementById('modal-start-date').value = (startDate && startDate.length >= 10) ? startDate.substring(0, 10) : '';
            document.getElementById('modal-expiry-date').value = (expiryDate && expiryDate.length >= 10) ? expiryDate.substring(0, 10) : '';
            document.getElementById('addAccountModal').classList.add('show');
        }

        function closeAddAccountModal() {
            document.getElementById('addAccountModal').classList.remove('show');
        }

        // Soft Delete: Toggle ACTIVE / INACTIVE
        async function toggleAccountStatus(btn, companyPackageID) {
            const row = btn.closest('tr');
            const currentStatus = row ? (row.getAttribute('data-status') || 'ACTIVE') : 'ACTIVE';
            const nextStatus = currentStatus === 'ACTIVE' ? 'INACTIVE' : 'ACTIVE';
            const confirmMsg = nextStatus === 'INACTIVE'
                ? 'Set this account to INACTIVE? (Soft delete - record will remain saved)'
                : 'Reactivate this account back to ACTIVE?';

            if (!confirm(confirmMsg)) return;

            const originalText = btn.textContent;
            btn.disabled = true;
            btn.textContent = '...';

            try {
                const params = new URLSearchParams();
                params.append('action', 'toggleAccountStatus');
                params.append('companyPackageID', companyPackageID);
                params.append('status', nextStatus);

                const response = await fetch('${pageContext.request.contextPath}/CompanyServlet', {
                    method: 'POST',
                    credentials: 'same-origin',
                    headers: {
                        'Content-Type': 'application/x-www-form-urlencoded; charset=UTF-8',
                        'X-Requested-With': 'XMLHttpRequest'
                    },
                    body: params.toString()
                });

                if (!response.ok) {
                    const errText = await response.text();
                    throw new Error('Server error ' + response.status + (errText ? ': ' + errText : ''));
                }

                // Kemas kini UI baris tanpa reload
                const statusPill = row.querySelector('.status-pill');
                const usernameVal = (row.querySelector('input[name="accUsername"]')?.value || '').trim();
                row.setAttribute('data-status', nextStatus);

                if (nextStatus === 'INACTIVE') {
                    row.classList.add('row-inactive');
                    btn.classList.remove('btn-toggle-active');
                    btn.classList.add('btn-toggle-inactive');
                    btn.textContent = 'ACTIVATE';
                    if (statusPill) {
                        statusPill.textContent = 'Inactive';
                        statusPill.className = 'status-pill status-inactive';
                    }
                } else {
                    row.classList.remove('row-inactive');
                    btn.classList.remove('btn-toggle-inactive');
                    btn.classList.add('btn-toggle-active');
                    btn.textContent = 'DEACTIVATE';
                    if (statusPill) {
                        statusPill.textContent = usernameVal ? 'Assigned' : 'Pending Username';
                        statusPill.className = 'status-pill ' + (usernameVal ? 'status-assigned' : 'status-pending');
                    }
                }
            } catch (err) {
                alert('Failed to update status: ' + err.message);
                btn.textContent = originalText;
            } finally {
                btn.disabled = false;
            }
        }

        // Save Account Username (AJAX)
        async function saveAccUsername(event, form) {
            event.preventDefault();

            const btn = form.querySelector('.btn-save-user');
            const input = form.querySelector('input[name="accUsername"]');
            const pkgInput = form.querySelector('input[name="companyPackageID"]');
            const compInput = form.querySelector('input[name="compID"]');
            const row = form.closest('tr');
            const statusPill = row ? row.querySelector('.status-pill') : null;

            const usernameVal = input ? input.value.trim() : '';
            const pkgIdVal = pkgInput ? pkgInput.value.trim() : '';
            const compIdVal = compInput ? compInput.value.trim() : '';

            if (!usernameVal) {
                alert('Please enter an account username.');
                return false;
            }

            const originalBtnText = btn.textContent;
            btn.disabled = true;
            btn.textContent = 'SAVING...';

            try {
                const params = new URLSearchParams();
                params.append('action', 'updateAccUsername');
                params.append('companyPackageID', pkgIdVal);
                params.append('compID', compIdVal);
                params.append('accUsername', usernameVal);

                const url = '${pageContext.request.contextPath}/CompanyServlet';

                const response = await fetch(url, {
                    method: 'POST',
                    credentials: 'same-origin',
                    headers: {
                        'Content-Type': 'application/x-www-form-urlencoded; charset=UTF-8',
                        'X-Requested-With': 'XMLHttpRequest'
                    },
                    body: params.toString()
                });

                const respText = await response.text();
                if (!response.ok) {
                    alert('URL: ' + url + '\nStatus: ' + response.status + '\nData: ' + params.toString() + '\n\n' + respText.substring(0, 150));
                    btn.textContent = originalBtnText;
                    btn.disabled = false;
                    return false;
                }

                if (statusPill && row.getAttribute('data-status') !== 'INACTIVE') {
                    statusPill.textContent = 'Assigned';
                    statusPill.classList.remove('status-pending', 'status-inactive');
                    statusPill.classList.add('status-assigned');
                }
                btn.textContent = 'SAVED!';
                setTimeout(function() {
                    btn.textContent = originalBtnText;
                    btn.disabled = false;
                }, 1500);
            } catch (err) {
                alert('Failed to save username: ' + err.message);
                btn.textContent = originalBtnText;
                btn.disabled = false;
            }

            return false;
        }
    </script>

</body>
</html>