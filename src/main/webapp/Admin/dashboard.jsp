<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="controller.AuthServlet" %>
<%@ page import="java.util.*, java.time.*, java.time.format.*, java.net.URLEncoder" %>
<%!
    private String safeVal(String[] arr, int idx, String fallback) {
        if (arr != null && idx >= 0 && idx < arr.length && arr[idx] != null && !arr[idx].trim().isEmpty()) {
            return arr[idx].trim();
        }
        return fallback;
    }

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
    String loggedUser = (session != null) ? (String) session.getAttribute("username") : null;
    if (loggedUser == null || loggedUser.trim().isEmpty()) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    if (!AuthServlet.isAdminLevel3(session)) {
        response.sendRedirect(request.getContextPath() + "/DashboardServlet");
        return;
    }

    // Pastikan sentiasa melalui DashboardServlet untuk data sebenar dari Oracle DB
    @SuppressWarnings("unchecked")
    List<String[]> srList = (List<String[]>) request.getAttribute("recentSrList");
    if (srList == null) {
        response.sendRedirect(request.getContextPath() + "/DashboardServlet");
        return;
    }

    LocalDate today = LocalDate.now();
    String todayHeader = today.format(DateTimeFormatter.ofPattern("EEEE, dd MMM yyyy", Locale.ENGLISH));

    int pendingCount  = request.getAttribute("pendingCount") != null ? (Integer) request.getAttribute("pendingCount") : 0;
    int followUpCount = request.getAttribute("followUpCount") != null ? (Integer) request.getAttribute("followUpCount") : 0;
    int inProcCount   = request.getAttribute("inProcCount") != null ? (Integer) request.getAttribute("inProcCount") : 0;
    int activeStaff   = request.getAttribute("activeStaffCount") != null ? (Integer) request.getAttribute("activeStaffCount") : 0;
%>