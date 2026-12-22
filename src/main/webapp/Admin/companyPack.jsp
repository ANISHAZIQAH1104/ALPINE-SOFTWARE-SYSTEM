<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*, java.lang.reflect.Method, java.time.LocalDate, java.time.temporal.ChronoUnit, model.Company, model.CompanyPackage" %>
<%!
    private String escHtml(String text) {
        if (text == null) return "";
        return text.replace("&", "&amp;")
                   .replace("<", "&lt;")
                   .replace(">", "&gt;")
                   .replace("\"", "&quot;")
                   .replace("'", "&#x27;");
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

    // Helper selamat untuk baca getter status/ID tanpa buat JSP crash
    private String getProp(Object obj, String... methodNames) {
        if (obj == null) return "";
        for (String name : methodNames) {
            try {
                Method m = obj.getClass().getMethod(name);
                Object res = m.invoke(obj);
                if (res != null && !res.toString().trim().isEmpty()) {
                    return res.toString().trim();
                }
            } catch (Exception ignore) { }
        }
        return "";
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

    private LocalDate parseExpiryDate(String rawExpiry) {
        if (rawExpiry == null || rawExpiry.trim().isEmpty()) return null;
        try {
            String iso = rawExpiry.length() >= 10 ? rawExpiry.substring(0, 10) : rawExpiry.trim();
            return LocalDate.parse(iso);
        } catch (Exception e) {
            return null;
        }
    }
%>
<%
    String loggedUser = (String) session.getAttribute("username");
    if (loggedUser == null || loggedUser.trim().isEmpty()) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    @SuppressWarnings("unchecked")
    List<Company> companyList = (List<Company>) request.getAttribute("companyList");
    if (companyList == null) {
        response.sendRedirect(request.getContextPath() + "/CompanyServlet");
        return;
    }

    @SuppressWarnings("unchecked")
    List<CompanyPackage> allCompPkgs = (List<CompanyPackage>) request.getAttribute("companyPackageList");

    String msg = request.getParameter("msg");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Company Management - Alpine Software Solutions</title>
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/css/companyPackage.css?v=<%= System.currentTimeMillis() %>">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        .comp-renew-notice {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            margin-top: 8px;
            padding: 5px 12px;
            border-radius: 10px;
            font-size: 12px;
            font-weight: 700;
        }
        .notice-expired {
            background-color: #FEE2E2;
            color: #B91C1C;
            border: 1px solid #FCA5A5;
        }
        .notice-soon {
            background-color: #FEF3C7;
            color: #B45309;
            border: 1px solid #FCD34D;
        }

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
    </style>
</head>
<body>

    <!-- CALL SIDEBAR -->
    <jsp:include page="/includes/sidebar.jsp">
        <jsp:param name="activeMenu" value="company" />
    </jsp:include>

    <!-- MAIN CONTENT -->
    <main class="main-content">
        <h1 class="page-title">COMPANY MANAGEMENT</h1>

        <!-- Search Bar dengan Ikon -->
        <form action="${pageContext.request.contextPath}/CompanyServlet" method="get" class="search-container">
            <div class="search-wrapper">
                <i class="fa-solid fa-magnifying-glass search-icon"></i>
                <input type="text" name="search" class="search-input" placeholder="Search company name" 
                       value="<%= request.getParameter("search") != null ? escHtml(request.getParameter("search")) : "" %>">
            </div>
        </form>

        <!-- Header & Button Add -->
        <div class="list-header">
            <h3>COMPANY LIST</h3>
            <a href="${pageContext.request.contextPath}/Admin/addFormComp.jsp" class="btn-add-company">
                <span class="plus-circle">+</span>
                <span>ADD COMPANY &amp; PACKAGE</span>
            </a>
        </div>

        <!-- Senarai Kad Company -->
        <div class="company-list">
            <% if (companyList.isEmpty()) { %>
                <p style="color: #5A6599; font-weight: 600; padding: 16px;">No company records found.</p>
            <% } else {
                LocalDate today = LocalDate.now();
                for (Company c : companyList) {
                    boolean hasExpired = false;
                    boolean hasExpiringSoon = false;
                    long minDaysLeft = Long.MAX_VALUE;

                    // Simpan tarikh tamat paling baharu bagi setiap pakej milik company ini
                    Map<String, LocalDate> latestExpiryByPkg = new HashMap<>();

                    if (allCompPkgs != null) {
                        for (CompanyPackage cp : allCompPkgs) {
                            if (c.getCompID() != null && c.getCompID().equals(cp.getCompID())) {
                                // 1. Abaikan jika status pakej sudah RENEWED / INACTIVE / REPLACED
                                String cpStatus = getProp(cp, "getStatus", "getPackageStatus", "getRenewalStatus", "getCpStatus").toUpperCase();
                                if (cpStatus.contains("RENEW") || "INACTIVE".equals(cpStatus) || "REPLACED".equals(cpStatus) || "ARCHIVED".equals(cpStatus)) {
                                    continue;
                                }

                                LocalDate expDate = parseExpiryDate(cp.getExpiryDate());
                                if (expDate == null) continue;

                                // 2. Kumpulkan ikut packageID (supaya jika ada rekod renewal baru, tarikh lama diabaikan)
                                String pkgKey = getProp(cp, "getPackageID", "getPackageId", "getPkgID", "getPackageName");
                                if (pkgKey.isEmpty()) pkgKey = "DEFAULT_PKG";

                                LocalDate prevLatest = latestExpiryByPkg.get(pkgKey);
                                if (prevLatest == null || expDate.isAfter(prevLatest)) {
                                    latestExpiryByPkg.put(pkgKey, expDate);
                                }
                            }
                        }
                    }

                    // Semak hanya tarikh tamat paling baharu bagi setiap pakej
                    for (LocalDate latestExp : latestExpiryByPkg.values()) {
                        long d = ChronoUnit.DAYS.between(today, latestExp);
                        if (d < 0) {
                            hasExpired = true;
                        } else if (d <= 7) {
                            hasExpiringSoon = true;
                            if (d < minDaysLeft) minDaysLeft = d;
                        }
                    }
            %>
            <div class="company-card">
                <div class="company-info">
                    <h4><%= escHtml(c.getCompName()) %></h4>
                    <p>Company ID: <%= c.getCompID() %></p>
                    <p>Phone Number: <%= escHtml(c.getCompNoPhone() != null ? formatPhoneChunk(c.getCompNoPhone()) : "-") %></p>
                    <p>Contact Person : <%= escHtml(c.getContactPerson() != null ? c.getContactPerson() : "-") %></p>

                    <% if (hasExpired) { %>
                        <div class="comp-renew-notice notice-expired">
                            <i class="fa-solid fa-triangle-exclamation"></i> Package expired! Please renew soon.
                        </div>
                    <% } else if (hasExpiringSoon) { %>
                        <div class="comp-renew-notice notice-soon">
                            <i class="fa-solid fa-clock"></i>
                            <% if (minDaysLeft == 0) { %>
                                Package expired soon (expires today) — notify customer to renew!
                            <% } else { %>
                                Package expired soon (in <%= minDaysLeft %> day<%= minDaysLeft == 1 ? "" : "s" %>) — notify customer to renew!
                            <% } %>
                        </div>
                    <% } %>
                </div>
                <div class="company-actions">
                    <span class="badge badge-active">ACTIVE</span>
                    <a href="${pageContext.request.contextPath}/CompanyServlet?action=view&id=<%= c.getCompID() %>" class="btn-action">VIEW</a>
                    <a href="${pageContext.request.contextPath}/CompanyServlet?action=edit&id=<%= c.getCompID() %>" class="btn-action">EDIT</a>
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
    <script>
        function closeSuccessModal() {
            const modal = document.getElementById('hciSuccessModal');
            if (modal) modal.style.display = 'none';
            if (window.history.replaceState) {
                const url = new URL(window.location.href);
                url.searchParams.delete('msg');
                window.history.replaceState({}, document.title, url.toString());
            }
        }
    </script>
    <% } %>

</body>
</html>