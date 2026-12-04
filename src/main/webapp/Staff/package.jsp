<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*, model.Package" %>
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
%>
<%
    request.setCharacterEncoding("UTF-8");

    String ctx = request.getContextPath();

    @SuppressWarnings("unchecked")
    List<Package> packageList = (List<Package>) request.getAttribute("packageList");
    if (packageList == null) {
        packageList = new ArrayList<>();
    }

    String flashError = (String) session.getAttribute("flashError");
    session.removeAttribute("flashError");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Packages - Alpine</title>
    <link rel="stylesheet" type="text/css" href="<%= ctx %>/css/companyPackage.css">
    <link rel="stylesheet" type="text/css" href="<%= ctx %>/css/package.css?v=<%= System.currentTimeMillis() %>">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">
</head>
<body>

    <jsp:include page="/includes/sidebar.jsp">
        <jsp:param name="activeMenu" value="package" />
    </jsp:include>

    <main class="main-content">
        <h1 class="page-title">PACKAGE MANAGEMENT</h1>

        <% if (flashError != null) { %>
        <div class="flash error"><%= esc(flashError) %></div>
        <% } %>

        <div class="toolbar">
            <div class="search-box">
                <svg viewBox="0 0 24 24" width="18" height="24"><circle cx="11" cy="11" r="7"/><path d="M20 20l-4-4"/></svg>
                <input type="text" id="searchInput" placeholder="Search Package Name" onkeyup="filterPackages()">
            </div>

            <div class="filter">
                <select id="statusFilter" onchange="filterPackages()">
                    <option value="ALL">All Status</option>
                    <option value="ACTIVE">ACTIVE</option>
                    <option value="UNACTIVE">UNACTIVE</option>
                </select>
            </div>
        </div>

        <div class="table-wrap">
            <div class="table">
                <div class="row head" style="grid-template-columns: 1.7fr .8fr 2.5fr 1fr .9fr;">
                    <div>Package</div>
                    <div>Price</div>
                    <div>Description</div>
                    <div>Duration</div>
                    <div>Status</div>
                </div>

                <% for (Package p : packageList) {
                    String pName = p.getPackageName() != null ? p.getPackageName() : "";
                    String pDesc = p.getPackageDesc() != null ? p.getPackageDesc() : "";
                    String pStatus = "UNACTIVE".equals(p.getPackageStatus()) ? "UNACTIVE" : "ACTIVE";
                %>
                <div class="row item package-row"
                     style="grid-template-columns: 1.7fr .8fr 2.5fr 1fr .9fr;"
                     data-name="<%= esc(pName.toLowerCase()) %>"
                     data-status="<%= esc(pStatus) %>">
                    <div class="pkg-name">
                        <%= esc(pName) %>
                        <span class="pkg-id">#<%= p.getPackageID() %></span>
                    </div>
                    <div>RM <%= String.format(Locale.US, "%.2f", p.getPackagePrice()) %></div>
                    <div><%= esc(pDesc) %></div>
                    <div><%= p.getDurationDays() %> days</div>
                    <div><span class="badge <%= esc(pStatus.toLowerCase()) %>"><%= esc(pStatus) %></span></div>
                </div>
                <% } %>

                <div class="empty" id="emptyMsg">No package found.</div>
            </div>
        </div>
    </main>

    <script>
        function filterPackages() {
            var keyword = document.getElementById('searchInput').value.toLowerCase();
            var status  = document.getElementById('statusFilter').value;
            var rows    = document.querySelectorAll('.package-row');
            var shown   = 0;

            rows.forEach(function (r) {
                var show = r.dataset.name.indexOf(keyword) !== -1 &&
                           (status === 'ALL' || r.dataset.status === status);
                r.style.display = show ? 'grid' : 'none';
                if (show) shown++;
            });
            document.getElementById('emptyMsg').style.display = shown === 0 ? 'block' : 'none';
        }
    </script>
</body>
</html>