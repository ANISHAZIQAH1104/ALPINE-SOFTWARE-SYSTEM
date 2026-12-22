<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List, java.util.ArrayList, java.util.Map, java.util.LinkedHashMap, java.time.LocalDate, java.time.temporal.ChronoUnit, model.Company, model.CompanyPackage" %>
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

    // Kira baki hari sebelum tarikh tamat (negatif jika sudah expired)
    private long getDaysUntilExpiry(String rawExpiry) {
        if (rawExpiry == null || rawExpiry.trim().isEmpty()) return 9999;
        try {
            String iso = rawExpiry.length() >= 10 ? rawExpiry.substring(0, 10) : rawExpiry.trim();
            LocalDate expDate = LocalDate.parse(iso);
            return ChronoUnit.DAYS.between(LocalDate.now(), expDate);
        } catch (Exception e) {
            return 9999;
        }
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
    String compPhone   = company.getCompNoPhone() != null ? formatPhoneChunk(company.getCompNoPhone()) : "-";
    String compContact = company.getContactPerson() != null ? company.getContactPerson() : "-";

    String msg = request.getParameter("msg");
    String err = request.getParameter("error");

    String todayIso = LocalDate.now().toString();
    String nextYearIso = LocalDate.now().plusYears(1).toString();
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
        .vc-pkg-meta {
            display: flex; align-items: center; gap: 8px; flex-wrap: wrap; margin-top: 6px;
        }
        .vc-pkg-count {
            font-size: 12px; font-weight: 700; color: #4B5589;
            background-color: rgba(255, 255, 255, 0.72); padding: 4px 12px; border-radius: 12px;
        }
        .vc-pkg-date {
            font-size: 12px; font-weight: 700; color: #1E1B4B;
            background-color: rgba(255, 255, 255, 0.72); padding: 4px 12px; border-radius: 12px;
            display: inline-flex; align-items: center; gap: 6px;
        }
        .vc-pkg-date.date-expired { background-color: #FEE2E2; color: #B91C1C; }
        .vc-pkg-date.date-soon    { background-color: #FEF3C7; color: #B45309; }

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
            width: 100%; border-collapse: collapse; min-width: 680px;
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

        /* Gaya baris EXPIRED & EXPIRING SOON */
        .vc-acc-table tr.row-expired  { background-color: #FEF2F2; }
        .vc-acc-table tr.row-expiring { background-color: #FFFBEB; }

        .status-pill {
            display: inline-block; padding: 4px 10px; border-radius: 10px;
            font-size: 11.5px; font-weight: 700; white-space: nowrap;
        }
        .status-assigned { background: #dcfce7; color: #15803d; }
        .status-pending  { background: #fef3c7; color: #b45309; }
        .status-expiring { background: #FEF3C7; color: #B45309; border: 1px solid #FCD34D; }
        .status-expired  { background: #fee2e2; color: #b91c1c; }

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

        /* Butang RENEW */
        .btn-renew-acc {
            background-color: #FEF3C7; color: #B45309; border: 1.5px solid #FCD34D;
            padding: 6px 14px; border-radius: 16px; font-size: 11.5px; font-weight: 800;
            cursor: pointer; letter-spacing: 0.3px; white-space: nowrap;
            display: inline-flex; align-items: center; gap: 5px;
            transition: all 0.15s ease;
        }
        .btn-renew-acc:hover { background-color: #D97706; color: #FFFFFF; border-color: #D97706; }
        .btn-renew-acc:disabled,
        .btn-renew-acc:disabled:hover {
            background-color: #E2E8F0; color: #94A3B8; border-color: #CBD5E1;
            cursor: not-allowed; opacity: 0.78;
        }

        /* Modal Popup */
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

        /* HCI Success Feedback Modal */
        .hci-success-overlay {
            position: fixed; inset: 0; background: rgba(15, 23, 42, 0.55);
            z-index: 99999; display: flex; align-items: center; justify-content: center; padding: 16px;
        }
        .hci-success-box {
            background: #FFFFFF; border-radius: 24px; max-width: 420px; width: 100%;
            padding: 32px 28px; text-align: center; box-shadow: 0 24px 48px rgba(15, 23, 42, 0.28);
        }
        .hci-success-icon {
            width: 72px; height: 72px; margin: 0 auto 18px; border-radius: 50%;
            background: #DCFCE7; color: #16A34A; display: flex; align-items: center;
            justify-content: center; font-size: 36px;
        }
        .hci-success-title {
            margin: 0 0 8px; font-size: 22px; font-weight: 800; color: #1E1B4B;
        }
        .hci-success-msg {
            margin: 0 0 24px; font-size: 14px; font-weight: 600; color: #475569; line-height: 1.5;
        }
        .hci-success-btn {
            background: #292678; color: #FFFFFF; border: none; padding: 12px 42px;
            border-radius: 14px; font-size: 14px; font-weight: 800; cursor: pointer; letter-spacing: 0.5px;
        }
        .hci-success-btn:hover { background: #1B1854; }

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
                        <div class="vc-field-value phone-chunk"><%= escHtml(compPhone) %></div>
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
                    CompanyPackage firstCp = accList.isEmpty() ? null : accList.get(0);

                    String pkgIdVal      = (firstCp != null && firstCp.getPackageID() != null) ? firstCp.getPackageID() : "";
                    String firstCpId     = (firstCp != null && firstCp.getCompanyPackageID() != null) ? firstCp.getCompanyPackageID() : "";
                    String nextCode      = suggestNextAccCode(accList);
                    String defaultStart  = (firstCp != null && firstCp.getStartDate() != null) ? firstCp.getStartDate() : todayIso;
                    String defaultExpiry = (firstCp != null && firstCp.getExpiryDate() != null) ? firstCp.getExpiryDate() : nextYearIso;

                    long daysLeft        = getDaysUntilExpiry(defaultExpiry);
                    boolean isExpired    = daysLeft < 0;
                    boolean isSoon       = !isExpired && daysLeft <= 7; // Tinggal seminggu
                    boolean canRenew     = daysLeft <= 7;               // Boleh tekan bila <= 7 hari
                    String dateCls       = isExpired ? "date-expired" : (isSoon ? "date-soon" : "");
            %>
            <div class="vc-pkg-card">
                <div class="vc-pkg-top">
                    <div>
                        <h4 class="vc-pkg-title"><%= escHtml(pkgTitle) %></h4>
                        <div class="vc-pkg-meta">
                            <span class="vc-pkg-count"><%= accList.size() %> Account<%= accList.size() > 1 ? "s" : "" %></span>
                            <span class="vc-pkg-date <%= dateCls %>">
                                <i class="fa-regular fa-calendar"></i>
                                <%= formatDate(defaultStart) %> – <%= formatDate(defaultExpiry) %>
                            </span>
                        </div>
                    </div>

                    <div class="vc-pkg-actions">
                        <button type="button"
                                class="btn-renew-acc"
                                <%= canRenew ? "" : "disabled title='Available when 7 days or less remain before expiry'" %>
                                onclick="openRenewModal('<%= escJs(firstCpId) %>', '<%= escJs(pkgTitle) %>', '<%= escJs(todayIso) %>', '<%= escJs(nextYearIso) %>')">
                            <i class="fa-solid fa-rotate-right"></i> RENEW
                        </button>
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
                                <th style="width: 22%;">Account Code</th>
                                <th style="width: 20%;">Status</th>
                                <th>Account Username</th>
                            </tr>
                        </thead>
                        <tbody>
                        <% for (CompanyPackage cp : accList) {
                            String accCode = cp.getCompAcc() != null ? cp.getCompAcc() : "-";
                            String accUser = cp.getAccUsername() != null ? cp.getAccUsername() : "";
                            boolean isAssigned = !accUser.trim().isEmpty();
                        %>
                            <tr class="<%= isExpired ? "row-expired" : (isSoon ? "row-expiring" : "") %>">
                                <td><strong><%= escHtml(accCode) %></strong></td>
                                <td>
                                    <% if (isExpired) { %>
                                        <span class="status-pill status-expired">Expired</span>
                                    <% } else if (isSoon) { %>
                                        <span class="status-pill status-expiring">Expiring Soon</span>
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
                            </tr>
                        <% } %>
                        </tbody>
                    </table>
                </div>
            </div>
            <% } } %>

        </div>
    </main>

    <!-- POP-UP SUCCESS FEEDBACK BESAR (HCI) -->
    <% if (msg != null && !msg.trim().isEmpty()) { %>
    <div id="hciSuccessModal" class="hci-success-overlay">
        <div class="hci-success-box">
            <div class="hci-success-icon">
                <i class="fa-solid fa-check"></i>
            </div>
            <h2 class="hci-success-title">SUCCESS!</h2>
            <p class="hci-success-msg"><%= escHtml(msg) %></p>
            <button type="button" class="hci-success-btn" onclick="closeSuccessModal()">OK</button>
        </div>
    </div>
    <% } %>

    <!-- MODAL POPUP 1: ADD ACCOUNT (TAMBAH PC/AKAUN DALAM SOFTWARE SEDIA ADA) -->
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

    <!-- MODAL POPUP 2: RENEW PACKAGE (PILIH TARIKH MULA & TAMAT BAHARU) -->
    <div class="vc-modal-overlay" id="renewAccountModal">
        <div class="vc-modal-box">
            <div class="vc-modal-header">
                <h3 class="vc-modal-title">RENEW PACKAGE</h3>
                <button type="button" class="vc-modal-close" onclick="closeRenewModal()">&times;</button>
            </div>
            <form action="${pageContext.request.contextPath}/CompanyServlet" method="post">
                <input type="hidden" name="action" value="renewAccount">
                <input type="hidden" name="compID" value="<%= escHtml(compId) %>">
                <input type="hidden" name="companyPackageID" id="renew-cp-id" value="">

                <div class="vc-modal-field">
                    <label>Software Package</label>
                    <input type="text" id="renew-acc-code" class="vc-modal-input" style="background:#F1F5F9; font-weight:700;" readonly>
                </div>

                <div class="vc-modal-row">
                    <div class="vc-modal-field">
                        <label>New Start Date</label>
                        <input type="date" name="startDate" id="renew-start-date" class="vc-modal-input" required>
                    </div>
                    <div class="vc-modal-field">
                        <label>New Expiry Date</label>
                        <input type="date" name="expiryDate" id="renew-expiry-date" class="vc-modal-input" required>
                    </div>
                </div>

                <div class="vc-modal-footer">
                    <button type="button" class="btn-modal-cancel" onclick="closeRenewModal()">CANCEL</button>
                    <button type="submit" class="btn-modal-submit">CONFIRM RENEW</button>
                </div>
            </form>
        </div>
    </div>

    <script>
        // HCI Chunking: Format semua nombor telefon automatik
        function chunkPhoneNumber(raw) {
            if (!raw) return '-';
            const trimmed = raw.trim();
            if (!trimmed || trimmed === '-') return '-';

            let digits = trimmed.replace(/\D+/g, '');

            if (digits.startsWith('60') && digits.length >= 11) {
                digits = '0' + digits.substring(2);
            }

            if (digits.startsWith('011') && digits.length === 11) {
                return digits.slice(0, 3) + '-' + digits.slice(3, 7) + ' ' + digits.slice(7);
            }
            if (digits.startsWith('01') && digits.length === 10) {
                return digits.slice(0, 3) + '-' + digits.slice(3, 6) + ' ' + digits.slice(6);
            }
            if (digits.startsWith('03') && digits.length === 10) {
                return digits.slice(0, 2) + '-' + digits.slice(2, 6) + ' ' + digits.slice(6);
            }
            if (digits.startsWith('0') && digits.length === 9) {
                return digits.slice(0, 2) + '-' + digits.slice(2, 5) + ' ' + digits.slice(5);
            }

            return digits.replace(/(\d{3})(\d{3,4})(\d{4})/, '$1-$2 $3');
        }

        document.addEventListener('DOMContentLoaded', function() {
            document.querySelectorAll('.phone-chunk').forEach(function(el) {
                el.textContent = chunkPhoneNumber(el.textContent);
            });
        });

        // Tutup Modal Success & buang ?msg= dari URL supaya tak muncul semula bila refresh
        function closeSuccessModal() {
            const modal = document.getElementById('hciSuccessModal');
            if (modal) modal.style.display = 'none';
            if (window.history.replaceState) {
                const url = new URL(window.location.href);
                url.searchParams.delete('msg');
                window.history.replaceState({}, document.title, url.toString());
            }
        }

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

        // Modal Renew Package
        function openRenewModal(cpId, pkgTitle, defaultStart, defaultExpiry) {
            document.getElementById('renew-cp-id').value = cpId || '';
            document.getElementById('renew-acc-code').value = pkgTitle || '';
            document.getElementById('renew-start-date').value = defaultStart || '';
            document.getElementById('renew-expiry-date').value = defaultExpiry || '';
            document.getElementById('renewAccountModal').classList.add('show');
        }

        function closeRenewModal() {
            document.getElementById('renewAccountModal').classList.remove('show');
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

                if (statusPill && !statusPill.classList.contains('status-expired') && !statusPill.classList.contains('status-expiring')) {
                    statusPill.textContent = 'Assigned';
                    statusPill.classList.remove('status-pending');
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