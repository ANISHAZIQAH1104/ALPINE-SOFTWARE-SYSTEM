<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List, java.util.ArrayList, model.Company, dao.CompanyDAO" %>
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
        // Format antarabangsa Malaysia (+60 / 60)
        if (digits.startsWith("60") && digits.length() >= 11) {
            return formatPhoneChunk("0" + digits.substring(2));
        }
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
        return rawPhone.trim();
    }
%>
<%
    String loggedUser = (String) session.getAttribute("username");
    if (loggedUser == null || loggedUser.trim().isEmpty()) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Company Management (Staff) - Alpine Software Solutions</title>
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/css/companyPackage.css?v=10">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
</head>
<body>

    <!-- call sidebar -->
    <jsp:include page="/includes/sidebar.jsp">
        <jsp:param name="activeMenu" value="company" />
    </jsp:include>

    <!-- MAIN CONTENT -->
    <main class="main-content">
        <h1 class="page-title">COMPANY MANAGEMENT</h1>

        <!-- Search Bar  -->
        <form action="${pageContext.request.contextPath}/Staff/companyPack.jsp" method="get" class="search-container">
            <div class="search-wrapper">
                <i class="fa-solid fa-magnifying-glass search-icon" style="font-size: 15px;"></i>
                <input type="text" name="search" class="search-input" placeholder="Search company name" 
                       value="<%= request.getParameter("search") != null ? escHtml(request.getParameter("search")) : "" %>">
            </div>
        </form>

        <div class="list-header">
            <h3>COMPANY LIST</h3>
        </div>

        <div class="company-list">
            <%
                @SuppressWarnings("unchecked")
                List<Company> companyList = (List<Company>) request.getAttribute("companyList");
                
                if (companyList == null) {
                    CompanyDAO dao = new CompanyDAO();
                    companyList = dao.getAllCompanies();
                }

                String searchKeyword = request.getParameter("search");
                if (searchKeyword != null && !searchKeyword.trim().isEmpty()) {
                    String kw = searchKeyword.trim().toLowerCase();
                    List<Company> filtered = new ArrayList<>();
                    for (Company item : companyList) {
                        if (item.getCompName() != null && item.getCompName().toLowerCase().contains(kw)) {
                            filtered.add(item);
                        }
                    }
                    companyList = filtered;
                }

                for (Company c : companyList) {
                    // Kolum status tiada dalam Company.java / table Company, jadi set default "ACTIVE"
                    String status = "ACTIVE";
                    boolean isActive = "ACTIVE".equalsIgnoreCase(status);
            %>
            <div class="company-card">
                <div class="company-info">
                    <h4><%= escHtml(c.getCompName()) %></h4>
                    <p>Company ID: <%= c.getCompID() %></p>
                    <p>Phone Number: <%= escHtml(c.getCompNoPhone() != null ? formatPhoneChunk(c.getCompNoPhone()) : "-") %></p>
                    <p>Sales Person : <%= escHtml(c.getContactPerson() != null ? c.getContactPerson() : "-") %></p>
                </div>
                <div class="company-actions">
                    <span class="badge <%= isActive ? "badge-active" : "badge-inactive" %>">
                        <%= status %>
                    </span>
                    <a href="${pageContext.request.contextPath}/Staff/viewCompany.jsp?id=<%= c.getCompID() %>" class="btn-action">VIEW</a>
                </div>
            </div>
            <% } %>
        </div>
    </main>

</body>
</html>