<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*, model.Company, dao.CompanyDAO" %>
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
    String compIdParam = request.getParameter("id");
    String compId = (compIdParam != null && !compIdParam.trim().isEmpty()) ? compIdParam.trim() : "";

    CompanyDAO dao = new CompanyDAO();
    Company company = null;
    if (!compId.isEmpty()) {
        for (Company c : dao.getAllCompanies()) {
            if (compId.equalsIgnoreCase(c.getCompID())) {
                company = c;
                break;
            }
        }
    }

    String compName    = (company != null) ? company.getCompName()      : "ABC Sdn Bhd";
    String phoneNumber = (company != null) ? company.getCompNoPhone()   : "019-2404247";
    String address     = (company != null && company.getCompAddress() != null) 
                         ? company.getCompAddress() 
                         : "Lot 12, Jalan Teknologi 3/4, Taman Sains Selangor, 47810 Petaling Jaya, Selangor";
    String salesPerson = (company != null) ? company.getContactPerson() : "Admin Natra";
    
    // Kolum status tiada dalam Company.java / table Company, guna default "ACTIVE"
    String status      = "ACTIVE";
    boolean isActive   = "ACTIVE".equalsIgnoreCase(status);

    @SuppressWarnings("unchecked")
    Map<String, List<String[]>> companyPackages = (Map<String, List<String[]>>) session.getAttribute("companyPackages");
    List<String[]> pkgList = (companyPackages != null && companyPackages.containsKey(compId)) 
                             ? companyPackages.get(compId) 
                             : new ArrayList<>();

    if (pkgList.isEmpty()) {
        pkgList.add(new String[]{"PKG001", "SQL ACCOUNT", "01/01/2026", "31/12/2026", "5"});
        pkgList.add(new String[]{"PKG002", "SQL PAYROLL", "01/03/2026", "28/02/2027", "3"});
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>View Company (Staff) - Alpine Software Solutions</title>
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/css/companyPackage.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
</head>
<body>

    <jsp:include page="/includes/sidebar.jsp">
        <jsp:param name="activeMenu" value="company" />
    </jsp:include>

    <main class="main-content">
        <!-- Butang Kembali ke Senarai Syarikat Staff -->
        <div class="title-header">
            <a href="${pageContext.request.contextPath}/Staff/companyPack.jsp" class="btn-back-square" title="Back to Company List">
                <i class="fa-solid fa-chevron-left"></i>
            </a>
            <h1 class="page-title">COMPANY DETAILS</h1>
        </div>

        <!--Read-Only-->
        <div class="detail-card">
            <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 18px;">
                <h2 style="margin: 0;"><%= escHtml(compName) %> (<%= escHtml(compId) %>)</h2>
                <span class="badge <%= isActive ? "badge-active" : "badge-inactive" %>"><%= status %></span>
            </div>

            <h4>COMPANY INFORMATION</h4>
            <p><strong>Company ID:</strong> <%= escHtml(compId) %></p>
            <p><strong>Phone Number:</strong> <%= escHtml(phoneNumber) %></p>
            <p><strong>Address:</strong> <%= escHtml(address) %></p>
            <p><strong>Sales Person:</strong> <%= escHtml(salesPerson) %></p>
        </div>

     
        <div class="list-header" style="margin-top: 28px;">
            <h3>SUBSCRIBED PACKAGES</h3>
        </div>

        
        <div class="company-list">
            <% for (String[] pkg : pkgList) { %>
            <div class="company-card">
                <div class="company-info">
                    <h4><%= escHtml(pkg[1]) %></h4>
                    <p>Package ID: <%= escHtml(pkg[0]) %></p>
                    <p>Duration: <%= escHtml(pkg[2]) %> – <%= escHtml(pkg[3]) %></p>
                    <p>Quantity: <%= escHtml(pkg[4]) %> Users</p>
                </div>
                <div class="company-actions">
                    <a href="${pageContext.request.contextPath}/Staff/viewAccount.jsp?compId=<%= escHtml(compId) %>&pkgId=<%= escHtml(pkg[0]) %>" 
                       class="btn-action">VIEW ACCOUNTS</a>
                </div>
            </div>
            <% } %>
        </div>
    </main>

</body>
</html>