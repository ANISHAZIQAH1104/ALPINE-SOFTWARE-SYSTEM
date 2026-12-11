<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*, model.Package, controller.AuthServlet" %>
<%!
    private static String esc(Object o) {
        if (o == null) return "";
        String s = String.valueOf(o);
        return s.replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }

    private static String sel(String a, String b) {
        return (a != null && a.equals(b)) ? "selected" : "";
    }
%>
<%
    request.setCharacterEncoding("UTF-8");

    String ctx = request.getContextPath();
    String servletUrl = ctx + "/PackageServlet";

    // 1. Sahkan sesi sah dan pengguna ialah Admin Level 3
    if (session == null || session.getAttribute("username") == null || session.getAttribute("userID") == null) {
        response.sendRedirect(ctx + "/login.jsp");
        return;
    }
    if (!AuthServlet.isAdminLevel3(session)) {
        response.sendRedirect(servletUrl);
        return;
    }

    // 2. Pastikan sentiasa melalui PackageServlet untuk data sebenar dari DB
    @SuppressWarnings("unchecked")
    List<Package> packageList = (List<Package>) request.getAttribute("packageList");
    if (packageList == null) {
        response.sendRedirect(servletUrl);
        return;
    }

    String view = request.getParameter("view");
    if (!"add".equals(view) && !"edit".equals(view)) {
        view = "list";
    }

    boolean isForm = "add".equals(view) || "edit".equals(view);
    boolean isEdit = "edit".equals(view);

    String flashSuccess = (String) session.getAttribute("flashSuccess");
    String flashError   = (String) session.getAttribute("flashError");
    session.removeAttribute("flashSuccess");
    session.removeAttribute("flashError");

    Package editTarget = null;

    int vPackageID = 0;
    String vPackageName = "";
    String vPackagePrice = "";
    String vPackageDesc = "";
    String vPackageStatus = "ACTIVE";
    String vDurationDays = "365";
    int[] presetDurations = {30, 90, 180, 365};

    if (isEdit) {
        try {
            int reqId = Integer.parseInt(request.getParameter("id"));
            for (Package p : packageList) {
                if (p.getPackageID() == reqId) {
                    editTarget = p;
                    break;
                }
            }
        } catch (NumberFormatException ignored) {
            editTarget = null;
        }

        if (editTarget == null) {
            session.setAttribute("flashError", "Package not found.");
            response.sendRedirect(servletUrl);
            return;
        }

        vPackageID     = editTarget.getPackageID();
        vPackageName   = editTarget.getPackageName() != null ? editTarget.getPackageName() : "";
        vPackagePrice  = String.format(Locale.US, "%.2f", editTarget.getPackagePrice());
        vPackageDesc   = editTarget.getPackageDesc() != null ? editTarget.getPackageDesc() : "";
        vPackageStatus = "UNACTIVE".equalsIgnoreCase(editTarget.getPackageStatus()) ? "UNACTIVE" : "ACTIVE";
        vDurationDays  = String.valueOf(editTarget.getDurationDays());
    }

    String pageTitle = "add".equals(view) ? "ADD PACKAGE"
                     : isEdit ? "EDIT PACKAGE"
                     : "PACKAGE MANAGEMENT";
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title><%= pageTitle %> - Alpine Software Solutions</title>
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/css/companyPackage.css?v=<%= System.currentTimeMillis() %>">
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/css/serviceRequest.css?v=<%= System.currentTimeMillis() %>">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        .pkg-wrapper { max-width: 1080px; }

        .pkg-top-bar {
            display: flex; justify-content: space-between; align-items: center;
            flex-wrap: wrap; gap: 12px; margin-bottom: 20px;
        }
        .pkg-filter-group {
            display: flex; flex-wrap: wrap; gap: 10px; align-items: center;
        }
        .pkg-table-wrap { display: flex; flex-direction: column; gap: 10px; }
        .pkg-grid-row {
            display: grid;
            grid-template-columns: 95px 1.4fr 2fr 120px 110px 115px 150px;
            align-items: center; gap: 12px; padding: 14px 20px; border-radius: 16px;
        }
        .pkg-header-row {
            background-color: #A5B4FC; color: #1E1B4B;
            font-size: 11px; font-weight: 800; letter-spacing: 0.4px;
        }
        .pkg-data-row {
            background-color: #C7D2FE; color: #1E1B4B;
            font-size: 13px; font-weight: 600;
        }
        .pkg-badge {
            display: inline-block; padding: 4px 11px; border-radius: 12px;
            font-size: 11px; font-weight: 800; white-space: nowrap;
        }
        .pkg-badge-active {
            background-color: #DCFCE7; color: #15803D; border: 1px solid #22C55E;
        }
        .pkg-badge-unactive {
            background-color: #FEE2E2; color: #B91C1C; border: 1px solid #EF4444;
        }
        .pkg-actions {
            display: flex; justify-content: flex-end; align-items: center; gap: 8px;
        }
        .btn-pkg-edit {
            background-color: #292678; color: #FFFFFF; padding: 6px 13px;
            border-radius: 12px; font-size: 11px; font-weight: 700; text-decoration: none;
        }
        .btn-pkg-edit:hover { background-color: #1E1B4B; }
        .btn-pkg-del {
            background-color: #FEE2E2; color: #B91C1C; border: 1px solid #EF4444;
            padding: 6px 11px; border-radius: 12px; font-size: 11px; font-weight: 700;
            cursor: pointer;
        }
        .btn-pkg-del:hover { background-color: #FECACA; }

        /* Kad Borang Tambah / Sunting */
        .pkg-form-card {
            background-color: #C7D2FE; border-radius: 24px; padding: 28px 32px;
            max-width: 760px;
        }
        .pkg-form-grid {
            display: grid; grid-template-columns: 1fr 1fr; gap: 16px;
        }
        @media (max-width: 720px) {
            .pkg-form-grid { grid-template-columns: 1fr; }
        }
    </style>
</head>
<body>

    <jsp:include page="/includes/sidebar.jsp">
        <jsp:param name="activeMenu" value="package" />
    </jsp:include>

    <main class="main-content">
        <div class="pkg-wrapper">

            <div style="display: flex; align-items: center; gap: 14px; margin-bottom: 18px;">
                <% if (isForm) { %>
                    <a href="<%= servletUrl %>" class="btn-back-square" title="Back to Package List">
                        <i class="fa-solid fa-chevron-left"></i>
                    </a>
                <% } %>
                <div>
                    <h1 class="page-title" style="margin-bottom: 2px;"><%= pageTitle %></h1>
                    <p style="margin: 0; font-size: 13px; font-weight: 600; color: #5A6599;">
                        <%= isEdit ? ("Updating Package ID: PKG" + String.format("%03d", vPackageID))
                          : "add".equals(view) ? "Create a new software subscription package"
                          : "Manage available software packages, pricing, and subscription durations" %>
                    </p>
                </div>
            </div>

            <% if (flashSuccess != null && !flashSuccess.trim().isEmpty()) { %>
                <div style="background-color: #DCFCE7; border: 1.5px solid #22C55E; color: #15803D; padding: 12px 20px; border-radius: 16px; font-size: 13px; font-weight: 600; margin-bottom: 18px; display: flex; align-items: center; gap: 10px;">
                    <i class="fa-solid fa-circle-check" style="font-size: 16px;"></i>
                    <span><%= esc(flashSuccess) %></span>
                </div>
            <% } %>

            <% if (flashError != null && !flashError.trim().isEmpty()) { %>
                <div style="background-color: #FEE2E2; border: 1.5px solid #EF4444; color: #B91C1C; padding: 12px 20px; border-radius: 16px; font-size: 13px; font-weight: 600; margin-bottom: 18px; display: flex; align-items: center; gap: 10px;">
                    <i class="fa-solid fa-triangle-exclamation" style="font-size: 16px;"></i>
                    <span><%= esc(flashError) %></span>
                </div>
            <% } %>

            <% if (isForm) { %>
                <!-- ==================== BORANG TAMBAH / SUNTING PACKAGE ==================== -->
                <div class="pkg-form-card">
                    <form action="<%= servletUrl %>" method="post">
                        <input type="hidden" name="action" value="<%= isEdit ? "update" : "add" %>">
                        <% if (isEdit) { %>
                            <input type="hidden" name="packageID" value="<%= vPackageID %>">
                        <% } %>

                        <div class="sr-field">
                            <label for="packageName">Package Name <span style="color:#DC2626;">*</span></label>
                            <input type="text" id="packageName" name="packageName" class="sr-pill-input"
                                   value="<%= esc(vPackageName) %>" placeholder="e.g. SQL Accounting Enterprise" required>
                        </div>

                        <div class="pkg-form-grid">
                            <div class="sr-field">
                                <label for="packagePrice">Package Price (RM) <span style="color:#DC2626;">*</span></label>
                                <input type="number" step="0.01" min="0" id="packagePrice" name="packagePrice" class="sr-pill-input"
                                       value="<%= esc(vPackagePrice) %>" placeholder="e.g. 1200.00" required>
                            </div>

                            <div class="sr-field">
                                <label for="durationDays">Duration (Days) <span style="color:#DC2626;">*</span></label>
                                <input type="number" min="1" id="durationDays" name="durationDays" class="sr-pill-input"
                                       list="durationPresets" value="<%= esc(vDurationDays) %>" placeholder="e.g. 365" required>
                                <datalist id="durationPresets">
                                    <% for (int d : presetDurations) { %>
                                        <option value="<%= d %>"><%= d %> Days</option>
                                    <% } %>
                                </datalist>
                            </div>
                        </div>

                        <div class="sr-field">
                            <label for="packageStatus">Package Status <span style="color:#DC2626;">*</span></label>
                            <select id="packageStatus" name="packageStatus" class="sr-pill-input" required>
                                <option value="ACTIVE" <%= sel("ACTIVE", vPackageStatus) %>>ACTIVE</option>
                                <option value="UNACTIVE" <%= sel("UNACTIVE", vPackageStatus) %>>UNACTIVE</option>
                            </select>
                        </div>

                        <div class="sr-field">
                            <label for="packageDesc">Package Description <span style="color:#DC2626;">*</span></label>
                            <textarea id="packageDesc" name="packageDesc" class="sr-textarea" style="height: 110px;"
                                      placeholder="Describe modules, user limits, and support coverage..." required><%= esc(vPackageDesc) %></textarea>
                        </div>

                        <div style="display: flex; justify-content: space-between; align-items: center; margin-top: 22px; gap: 12px;">
                            <a href="<%= servletUrl %>" class="btn-wizard-back" style="text-decoration: none;">CANCEL</a>
                            <button type="submit" class="btn-wizard-next">
                                <%= isEdit ? "SAVE CHANGES" : "ADD PACKAGE" %>
                            </button>
                        </div>
                    </form>
                </div>

            <% } else { %>
                <!-- ==================== SENARAI SEMUA PACKAGE ==================== -->
                <div class="pkg-top-bar">
                    <div class="pkg-filter-group">
                        <div class="sr-pill">
                            <i class="fa-solid fa-filter"></i>
                            <select id="statusFilter" onchange="filterPackages()">
                                <option value="ALL">ALL STATUS</option>
                                <option value="ACTIVE">ACTIVE</option>
                                <option value="UNACTIVE">UNACTIVE</option>
                            </select>
                        </div>

                        <div class="sr-pill sr-search-pill">
                            <i class="fa-solid fa-magnifying-glass"></i>
                            <input type="text" id="searchInput" onkeyup="filterPackages()" placeholder="Search package ID, name, or description...">
                        </div>
                    </div>

                    <a href="<%= servletUrl %>?view=add" class="btn-sr-primary">
                        <i class="fa-solid fa-plus"></i> ADD PACKAGE
                    </a>
                </div>

                <div class="pkg-table-wrap">
                    <div class="pkg-grid-row pkg-header-row">
                        <span>PKG ID</span>
                        <span>PACKAGE NAME</span>
                        <span>DESCRIPTION</span>
                        <span>PRICE (RM)</span>
                        <span>DURATION</span>
                        <span>STATUS</span>
                        <span style="text-align: right;">ACTION</span>
                    </div>

                    <% if (packageList.isEmpty()) { %>
                        <div class="sr-empty-msg" style="display: block;">
                            No packages found in the database. Click <strong>+ ADD PACKAGE</strong> to create one.
                        </div>
                    <% } else {
                        for (Package p : packageList) {
                            int pkgId       = p.getPackageID();
                            String fmtId    = String.format("PKG%03d", pkgId);
                            String pName    = p.getPackageName() != null ? p.getPackageName() : "-";
                            String pDesc    = p.getPackageDesc() != null ? p.getPackageDesc() : "-";
                            String pPrice   = String.format(Locale.US, "%.2f", p.getPackagePrice());
                            int pDays       = p.getDurationDays();
                            String pStatus  = "UNACTIVE".equalsIgnoreCase(p.getPackageStatus()) ? "UNACTIVE" : "ACTIVE";
                            boolean isAct   = "ACTIVE".equals(pStatus);
                    %>
                    <div class="pkg-grid-row pkg-data-row"
                         data-status="<%= esc(pStatus) %>"
                         data-search="<%= esc((fmtId + " " + pName + " " + pDesc).toLowerCase()) %>">
                        <span style="font-weight: 800;"><%= esc(fmtId) %></span>
                        <span style="font-weight: 700;"><%= esc(pName) %></span>
                        <span style="white-space: nowrap; overflow: hidden; text-overflow: ellipsis;" title="<%= esc(pDesc) %>">
                            <%= esc(pDesc) %>
                        </span>
                        <span style="font-weight: 700;">RM <%= esc(pPrice) %></span>
                        <span><%= pDays %> days</span>
                        <span>
                            <span class="pkg-badge <%= isAct ? "pkg-badge-active" : "pkg-badge-unactive" %>">
                                <%= esc(pStatus) %>
                            </span>
                        </span>
                        <div class="pkg-actions">
                            <a href="<%= servletUrl %>?view=edit&id=<%= pkgId %>" class="btn-pkg-edit">EDIT</a>
                            <form action="<%= servletUrl %>" method="post" style="margin: 0;"
                                  onsubmit="return confirm('Delete package <%= esc(fmtId) %> (<%= esc(pName) %>)?');">
                                <input type="hidden" name="action" value="delete">
                                <input type="hidden" name="packageID" value="<%= pkgId %>">
                                <button type="submit" class="btn-pkg-del" title="Delete Package">
                                    <i class="fa-solid fa-trash"></i>
                                </button>
                            </form>
                        </div>
                    </div>
                    <% } } %>

                    <div class="sr-empty-msg" id="pkgEmptyMsg" style="display: none;">
                        No packages match your current filter.
                    </div>
                </div>
            <% } %>

        </div>
    </main>

    <script>
        function filterPackages() {
            const statusEl = document.getElementById("statusFilter");
            const searchEl = document.getElementById("searchInput");
            if (!statusEl || !searchEl) return;

            const statusVal = statusEl.value.toUpperCase();
            const searchVal = searchEl.value.toLowerCase().trim();
            const rows = document.querySelectorAll(".pkg-data-row");
            let visible = 0;

            rows.forEach(row => {
                const rStatus = (row.getAttribute("data-status") || "").toUpperCase();
                const rSearch = row.getAttribute("data-search") || "";

                const matchStatus = (statusVal === "ALL" || rStatus === statusVal);
                const matchSearch = (searchVal === "" || rSearch.includes(searchVal));

                if (matchStatus && matchSearch) {
                    row.style.display = "grid";
                    visible++;
                } else {
                    row.style.display = "none";
                }
            });

            const emptyMsg = document.getElementById("pkgEmptyMsg");
            if (emptyMsg) {
                emptyMsg.style.display = (rows.length > 0 && visible === 0) ? "block" : "none";
            }
        }
    </script>

</body>
</html>