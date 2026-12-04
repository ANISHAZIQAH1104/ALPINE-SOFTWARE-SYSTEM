<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="model.Company" %>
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
    String loggedUser = (String) session.getAttribute("username");
    if (loggedUser == null || loggedUser.trim().isEmpty()) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    Company company = (Company) request.getAttribute("company");
    if (company == null) {
        response.sendRedirect(request.getContextPath() + "/CompanyServlet");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Edit Company - Alpine Software Solutions</title>
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/css/companyPackage.css?v=<%= System.currentTimeMillis() %>">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
</head>
<body>

    <!-- CALL SIDEBAR -->
    <jsp:include page="/includes/sidebar.jsp">
        <jsp:param name="activeMenu" value="company" />
    </jsp:include>

    <!-- MAIN CONTENT -->
    <main class="main-content">
        <div class="title-header">
            <a href="${pageContext.request.contextPath}/CompanyServlet" class="btn-back-square" title="Back to Company List">
                <i class="fa-solid fa-arrow-left"></i>
            </a>
            <h1 class="page-title">EDIT COMPANY DETAILS</h1>
        </div>

        <form action="${pageContext.request.contextPath}/CompanyServlet" method="post" class="form-card">
            <div>
                <h3>COMPANY INFORMATION</h3>

                <input type="hidden" name="action" value="updateCompany">
                <input type="hidden" name="compID" value="<%= company.getCompID() %>">

                <div class="form-group">
                    <label>Company ID</label>
                    <input type="text" class="form-input" value="<%= company.getCompID() %>" readonly>
                </div>

                <div class="form-group">
                    <label for="compName">Company Name <span style="color: #DC2626;">*</span></label>
                    <input type="text" id="compName" name="compName" class="form-input" required
                           value="<%= escHtml(company.getCompName()) %>">
                </div>

                <div class="form-group">
                    <label for="compNoPhone">Phone Number <span style="color: #DC2626;">*</span></label>
                    <input type="text" id="compNoPhone" name="compNoPhone" class="form-input" required
                           value="<%= escHtml(company.getCompNoPhone()) %>">
                </div>

                <div class="form-group">
                    <label for="contactPerson">Contact Person <span style="color: #DC2626;">*</span></label>
                    <input type="text" id="contactPerson" name="contactPerson" class="form-input" required
                           value="<%= escHtml(company.getContactPerson()) %>">
                </div>

                <div class="form-group">
                    <label for="compAddress">Company Address <span style="color: #DC2626;">*</span></label>
                    <textarea id="compAddress" name="compAddress" class="form-input" rows="3" required
                              style="width: 100%; max-width: 520px; border-radius: 16px; resize: vertical;"><%= escHtml(company.getCompAddress()) %></textarea>
                </div>
            </div>

            <div class="form-footer">
                <a href="${pageContext.request.contextPath}/CompanyServlet" class="btn-back" style="text-decoration: none; display: inline-flex; align-items: center;">CANCEL</a>
                <button type="submit" class="btn-navy">SAVE CHANGES</button>
            </div>
        </form>
    </main>

</body>
</html> 