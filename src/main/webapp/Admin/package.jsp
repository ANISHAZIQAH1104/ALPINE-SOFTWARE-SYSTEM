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
    if (!"add".equals(view) && !"edit".equals(view) && !"confirm".equals(view)) {
        view = "list";
    }

    boolean isForm = "add".equals(view) || "edit".equals(view);
    boolean isEdit = "edit".equals(view);

    String flashSuccess = (String) session.getAttribute("flashSuccess");
    String flashError   = (String) session.getAttribute("flashError");
    session.removeAttribute("flashSuccess");
    session.removeAttribute("flashError");

    if ("add".equals(view) && request.getParameter("new") != null) {
        session.removeAttribute("draftPackage");
    }

    if ("POST".equalsIgnoreCase(request.getMethod()) && "draft".equals(request.getParameter("stage"))) {
        try {
            String n = request.getParameter("packageName");
            String desc = request.getParameter("packageDesc");
            double pr = Double.parseDouble(request.getParameter("packagePrice"));
            int days = Integer.parseInt(request.getParameter("durationDays"));
            String st = "UNACTIVE".equals(request.getParameter("packageStatus")) ? "UNACTIVE" : "ACTIVE";
            int uid = (int) session.getAttribute("userID");

            Package dObj = new Package();
            dObj.setPackageName(n != null ? n.trim() : "");
            dObj.setPackagePrice(pr);
            dObj.setPackageDesc(desc != null ? desc.trim() : "");
            dObj.setDurationDays(days);
            dObj.setPackageStatus(st);
            dObj.setUserID(uid);
            session.setAttribute("draftPackage", dObj);
            response.sendRedirect(servletUrl + "?view=confirm");
            return;
        } catch (Exception ex) {
            flashError = "Please enter valid values before proceeding.";
            view = "add";
            isForm = true;
            isEdit = false;
        }
    }

    Package draft = (Package) session.getAttribute("draftPackage");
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
        vPackageStatus = "UNACTIVE".equals(editTarget.getPackageStatus()) ? "UNACTIVE" : "ACTIVE";
        vDurationDays  = String.valueOf(editTarget.getDurationDays());
    } else if ("add".equals(view) && draft != null) {
        vPackageName   = draft.getPackageName() != null ? draft.getPackageName() : "";
        vPackagePrice  = String.format(Locale.US, "%.2f", draft.getPackagePrice());
        vPackageDesc   = draft.getPackageDesc() != null ? draft.getPackageDesc() : "";
        vPackageStatus = "UNACTIVE".equals(draft.getPackageStatus()) ? "UNACTIVE" : "ACTIVE";
        vDurationDays  = String.valueOf(draft.getDurationDays());
    }

    if ("confirm".equals(view) && draft == null) {
        response.sendRedirect(servletUrl + "?view=add&new=1");
        return;
    }

    String pageTitle = "add".equals(view) ? "Add Package"
                     : isEdit ? "Edit Package"
                     : "confirm".equals(view) ? "Confirm Package"
                     : "Package Management";
%>