<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="controller.AuthServlet" %>
<%@ page import="java.util.*, model.ServiceRequest" %>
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
    request.setCharacterEncoding("UTF-8");

    String loggedUser = (session != null) ? (String) session.getAttribute("username") : null;
    if (loggedUser == null || loggedUser.trim().isEmpty()) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    if (!AuthServlet.isAdminLevel3(session)) {
        response.sendRedirect(request.getContextPath() + "/ServiceRequestServlet");
        return;
    }

    // Jika dibuka terus melalui URL JSP tanpa melalui Servlet, halakan ke ServiceRequestServlet
    @SuppressWarnings("unchecked")
    List<ServiceRequest> srList = (List<ServiceRequest>) request.getAttribute("requestList");
    if (srList == null) {
        response.sendRedirect(request.getContextPath() + "/ServiceRequestServlet");
        return;
    }

    String msg = request.getParameter("msg");
    String flashError = (String) session.getAttribute("flashError");
    if (flashError != null) {
        session.removeAttribute("flashError");
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Service Request - Alpine Software Solutions</title>
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/css/companyPackage.css">
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/css/serviceRequest.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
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

    <jsp:include page="/includes/sidebar.jsp">
        <jsp:param name="activeMenu" value="service" />
    </jsp:include>

    <main class="main-content">
        <h1 class="page-title">SERVICE REQUEST</h1>

        <% if (flashError != null && !flashError.trim().isEmpty()) { %>
            <div style="max-width: 1050px; background-color: #FEE2E2; border: 1.5px solid #EF4444; color: #B91C1C; padding: 12px 20px; border-radius: 16px; font-size: 13px; font-weight: 600; margin-bottom: 18px; display: flex; align-items: center; justify-content: space-between; gap: 12px;">
                <div style="display: flex; align-items: center; gap: 10px;">
                    <i class="fa-solid fa-triangle-exclamation" style="font-size: 16px;"></i>
                    <span><%= escHtml(flashError) %></span>
                </div>
                <a href="${pageContext.request.contextPath}/CategoryServlet" style="background-color: #B91C1C; color: #FFFFFF; padding: 6px 14px; border-radius: 12px; font-size: 11.5px; font-weight: 700; text-decoration: none; white-space: nowrap;">
                    CREATE CATEGORY
                </a>
            </div>
        <% } %>

        <!-- BAR PENAPIS & BUTANG TINDAKAN -->
        <div class="sr-top-bar">
            <div class="sr-filters-area">
                <div class="sr-filter-row">
                    <div class="sr-pill">
                        <i class="fa-solid fa-filter"></i>
                        <select id="statusFilter" onchange="filterRequests()">
                            <option value="ALL">FILTER SERVICE REQUEST (ALL STATUS)</option>
                            <option value="PENDING">PENDING</option>
                            <option value="IN PROCESS">IN PROCESS</option>
                            <option value="FOLLOW UP">FOLLOW UP</option>
                            <option value="COMPLETED">COMPLETED</option>
                        </select>
                    </div>

                    <button type="button" id="resetFilterBtn" onclick="resetAllFilters()" 
                            style="display: none; align-items: center; gap: 6px; background: transparent; border: 1.5px solid #292678; color: #292678; padding: 7px 16px; border-radius: 20px; font-size: 11.5px; font-weight: 700; cursor: pointer;">
                        <i class="fa-solid fa-rotate-left"></i> RESET FILTER
                    </button>
                </div>

                <div class="sr-filter-row">
                    <div class="sr-pill">
                        <span>FILTER DATE</span>
                        <input type="date" id="startDateFilter" onchange="filterRequests()" title="Start Date">
                        <span>to</span>
                        <input type="date" id="endDateFilter" onchange="filterRequests()" title="End Date">
                    </div>

                    <div class="sr-pill sr-search-pill">
                        <i class="fa-solid fa-magnifying-glass"></i>
                        <input type="text" id="searchInput" onkeyup="filterRequests()" placeholder="Search ID, title, staff, or request type...">
                    </div>
                </div>
            </div>

            <div class="sr-action-buttons">
                <a href="${pageContext.request.contextPath}/ServiceRequestServlet?action=newForm" class="btn-sr-primary">
                    <i class="fa-solid fa-plus"></i> NEW REQUEST
                </a>
                <button type="button" id="myTaskBtn" class="btn-sr-secondary" onclick="toggleMyTask()">
                    MY TASK
                </button>
            </div>
        </div>

        <!-- TABLE REQUEST TASK -->
        <div class="sr-list-container" id="requestList">
            <div class="sr-grid-row sr-header-row">
                <span>DATE</span>
                <span>TITLE</span>
                <span>STAFF ASSIGNED</span>
                <span>REQUEST TYPE</span>
                <span>STATUS</span>
                <span style="text-align: right;">ACTION</span>
            </div>

            <% if (srList.isEmpty()) { %>
                <div class="sr-empty-msg" style="display: block;">
                    No service requests found in database.
                </div>
            <% } else { 
                for (ServiceRequest sr : srList) {
                    String reqId        = sr.getRequestID() != null ? sr.getRequestID() : "";
                    String formattedId  = reqId;
                    String rawDate      = sr.getAssignedDate() != null ? sr.getAssignedDate() : "";
                    String isoDate      = rawDate.length() >= 10 ? rawDate.substring(0, 10) : rawDate;
                    String displayDate  = isoDate;
                    if (isoDate.contains("-")) {
                        String[] p = isoDate.split("-");
                        if (p.length == 3) displayDate = p[2] + "/" + p[1] + "/" + p[0];
                    }

                    String titleVal     = sr.getRequestTitle() != null ? sr.getRequestTitle() : "-";
                    String staffVal     = sr.getAssignedTo() != null ? sr.getAssignedTo() : "-";
                    String reqTypeVal   = sr.getRequestType() != null ? sr.getRequestType().toUpperCase() : "NEW REQUEST";
                    String statusVal    = sr.getAssignStatus() != null ? sr.getAssignStatus().toUpperCase() : "PENDING";
                    boolean isFollowRow = reqTypeVal.contains("FOLLOW") || "FOLLOW UP".equalsIgnoreCase(statusVal);

                    String badgeClass     = "status-pending";
                    String inlineBadgeCss = "background-color: #FEF3C7; color: #B45309; border: 1px solid #F59E0B;";

                    if ("IN PROCESS".equalsIgnoreCase(statusVal)) {
                        badgeClass     = "status-process";
                        inlineBadgeCss = "background-color: #DBEAFE; color: #1D4ED8; border: 1px solid #3B82F6;";
                    } else if ("COMPLETED".equalsIgnoreCase(statusVal)) {
                        badgeClass     = "status-completed";
                        inlineBadgeCss = "background-color: #DCFCE7; color: #15803D; border: 1px solid #22C55E;";
                    } else if (isFollowRow) {
                        badgeClass     = "status-followup";
                        inlineBadgeCss = "background-color: #FEE2E2; color: #B91C1C; border: 1.5px solid #EF4444;";
                    }
            %>
            <div class="sr-grid-row sr-data-row" 
                 data-id="<%= escHtml(formattedId) %>"
                 data-date="<%= escHtml(isoDate) %>" 
                 data-status="<%= escHtml(statusVal) %>" 
                 data-staff="<%= escHtml(staffVal) %>">
                <span><%= escHtml(displayDate) %></span>
                <span class="sr-title-cell"><%= escHtml(titleVal) %></span>
                <span><%= escHtml(staffVal) %></span>

                <!-- LAJUR REQUEST TYPE -->
                <span>
                    <% if (isFollowRow) { %>
                        <span style="display: inline-block; background-color: rgba(255, 255, 255, 0.78); color: #B91C1C; border: 1px solid rgba(185, 28, 28, 0.35); padding: 4px 10px; border-radius: 12px; font-size: 11px; font-weight: 700; white-space: nowrap;">
                            FOLLOW-UP REQUEST
                        </span>
                    <% } else { %>
                        <span style="display: inline-block; background-color: rgba(255, 255, 255, 0.65); color: #292678; border: 1px solid rgba(41, 38, 120, 0.25); padding: 4px 10px; border-radius: 12px; font-size: 11px; font-weight: 600; white-space: nowrap;">
                            NEW REQUEST
                        </span>
                    <% } %>
                </span>

                <span>
                    <span class="sr-status <%= badgeClass %>" style="<%= inlineBadgeCss %> white-space: nowrap;">
                        <%= escHtml(statusVal) %>
                    </span>
                </span>

                <div style="text-align: right;">
                    <a href="${pageContext.request.contextPath}/ServiceRequestServlet?action=view&id=<%= escHtml(reqId) %>" class="btn-view-details">VIEW DETAILS</a>
                </div>
            </div>
            <% } } %>

            <div class="sr-empty-msg" id="emptyMessage">
                No service requests match your current filter criteria.
            </div>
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

        let myTaskOnly = false;
        const currentAdmin = "<%= escHtml(loggedUser) %>";

        function toggleMyTask() {
            myTaskOnly = !myTaskOnly;
            const btn = document.getElementById("myTaskBtn");
            btn.classList.toggle("active-toggle", myTaskOnly);
            filterRequests();
        }

        function resetAllFilters() {
            document.getElementById("statusFilter").value = "ALL";
            document.getElementById("startDateFilter").value = "";
            document.getElementById("endDateFilter").value = "";
            document.getElementById("searchInput").value = "";
            myTaskOnly = false;
            document.getElementById("myTaskBtn").classList.remove("active-toggle");
            filterRequests();
        }

        function filterRequests() {
            const statusVal = document.getElementById("statusFilter").value.toUpperCase();
            const startDate = document.getElementById("startDateFilter").value;
            const endDate   = document.getElementById("endDateFilter").value;
            const searchVal = document.getElementById("searchInput").value.toLowerCase().trim();

            const hasActiveFilter = (statusVal !== "ALL" || startDate !== "" || endDate !== "" || searchVal !== "" || myTaskOnly);
            document.getElementById("resetFilterBtn").style.display = hasActiveFilter ? "inline-flex" : "none";

            const rows = document.querySelectorAll(".sr-data-row");
            let visibleCount = 0;

            rows.forEach(row => {
                const rowId     = (row.getAttribute("data-id") || "").toLowerCase();
                const rowStatus = row.getAttribute("data-status") || "";
                const rowDate   = row.getAttribute("data-date") || "";
                const rowStaff  = row.getAttribute("data-staff") || "";
                const rowText   = row.innerText.toLowerCase();

                const matchStatus = (statusVal === "ALL" || rowStatus === statusVal);
                const matchTask   = (!myTaskOnly || rowStaff.toUpperCase() === currentAdmin.toUpperCase());
                const matchSearch = (rowText.includes(searchVal) || rowId.includes(searchVal));
                const matchStart  = (!startDate || rowDate >= startDate);
                const matchEnd    = (!endDate || rowDate <= endDate);

                if (matchStatus && matchTask && matchSearch && matchStart && matchEnd) {
                    row.style.display = "grid";
                    visibleCount++;
                } else {
                    row.style.display = "none";
                }
            });

            document.getElementById("emptyMessage").style.display = (visibleCount === 0) ? "block" : "none";
        }
    </script>

</body>
</html>