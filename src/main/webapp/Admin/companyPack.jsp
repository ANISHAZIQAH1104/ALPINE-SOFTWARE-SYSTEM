<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List, model.Company" %>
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

    @SuppressWarnings("unchecked")
    List<Company> companyList = (List<Company>) request.getAttribute("companyList");
    if (companyList == null) {
        response.sendRedirect(request.getContextPath() + "/CompanyServlet");
        return;
    }

    String msg = request.getParameter("msg");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Company Management - Alpine Software Solutions</title>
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
        <h1 class="page-title">COMPANY MANAGEMENT</h1>

        <% if (msg != null && !msg.trim().isEmpty()) { %>
            <div style="max-width: 950px; background-color: #DCFCE7; border: 1.5px solid #22C55E; color: #15803D; padding: 12px 20px; border-radius: 16px; font-size: 13px; font-weight: 600; margin-bottom: 18px; display: flex; align-items: center; gap: 10px;">
                <i class="fa-solid fa-circle-check" style="font-size: 16px;"></i>
                <span><%= escHtml(msg) %></span>
            </div>
        <% } %>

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
                for (Company c : companyList) {
            %>
            <div class="company-card">
                <div class="company-info">
                    <h4><%= escHtml(c.getCompName()) %></h4>
                    <p>Company ID: <%= c.getCompID() %></p>
                    <p>Phone Number: <%= escHtml(c.getCompNoPhone() != null ? c.getCompNoPhone() : "-") %></p>
                    <p>Contact Person : <%= escHtml(c.getContactPerson() != null ? c.getContactPerson() : "-") %></p>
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

</body>
</html>