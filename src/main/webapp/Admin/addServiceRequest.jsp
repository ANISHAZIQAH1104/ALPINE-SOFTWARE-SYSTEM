<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="controller.AuthServlet" %>
<%@ page import="java.util.*, model.CompanyPackage, model.Category, model.User, model.ServiceRequest" %>
<%!
    private String escHtml(String text) {
        if (text == null) return "";
        return text.replace("&", "&amp;")
                   .replace("<", "&lt;")
                   .replace(">", "&gt;")
                   .replace("\"", "&quot;")
                   .replace("'", "&#x27;");
    }

    private String escJs(String text) {
        if (text == null) return "";
        return text.replace("\\", "\\\\")
                   .replace("\"", "\\\"")
                   .replace("'", "\\'")
                   .replace("\n", " ")
                   .replace("\r", "");
    }
%>
<%
    String loggedUser = (session != null) ? (String) session.getAttribute("username") : null;
    if (loggedUser == null || loggedUser.trim().isEmpty()) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    if (!AuthServlet.isAdminLevel3(session)) {
        response.sendRedirect(request.getContextPath() + "/ServiceRequestServlet");
        return;
    }

    @SuppressWarnings("unchecked")
    List<CompanyPackage> cpList = (List<CompanyPackage>) request.getAttribute("companyPackageList");
    @SuppressWarnings("unchecked")
    List<Category> catList      = (List<Category>) request.getAttribute("categoryList");
    @SuppressWarnings("unchecked")
    List<User> staffList        = (List<User>) request.getAttribute("staffList");
    @SuppressWarnings("unchecked")
    List<ServiceRequest> srList = (List<ServiceRequest>) request.getAttribute("requestList");

    // Jika dibuka terus tanpa melalui Servlet, muatkan data daripada ServiceRequestServlet
    if (cpList == null || catList == null || staffList == null) {
        String qs = request.getQueryString();
        String target = request.getContextPath() + "/ServiceRequestServlet?action=newForm" + (qs != null ? "&" + qs : "");
        response.sendRedirect(target);
        return;
    }

    boolean hasCategories = !catList.isEmpty();

    String mode   = request.getParameter("mode");
    String prevId = request.getParameter("prevId");
    boolean isFollowUp = "followup".equalsIgnoreCase(mode) || (prevId != null && !prevId.trim().isEmpty());

    ServiceRequest prevSR = (ServiceRequest) request.getAttribute("prevServiceRequest");
    String prevReqId      = (prevSR != null && prevSR.getRequestID() != null) ? prevSR.getRequestID() : (prevId != null ? prevId.trim() : "");
    String prevDisplayId  = !prevReqId.isEmpty() ? prevReqId : "-";
    String prevCpId       = (prevSR != null && prevSR.getCompanyPackageID() != null) ? prevSR.getCompanyPackageID() : "";
    String prevCatId      = (prevSR != null && prevSR.getCategoryID() != null) ? prevSR.getCategoryID() : "";
    String prevCompany    = (prevSR != null && prevSR.getCompName() != null) ? prevSR.getCompName() : "-";
    String prevCategory   = (prevSR != null && prevSR.getCategoryName() != null) ? prevSR.getCategoryName() : "-";
    String prevRemark     = (prevSR != null && prevSR.getRequestRemark() != null) ? prevSR.getRequestRemark() : "-";
    String prevPackage    = "-";
    String prevAccount    = "-";
    String prevPhone      = "-";

    for (CompanyPackage cp : cpList) {
        if (prevCpId.equals(cp.getCompanyPackageID())) {
            prevCompany = cp.getCompName() != null ? cp.getCompName() : prevCompany;
            prevPackage = cp.getPackageName() != null ? cp.getPackageName() : "-";
            prevAccount = (cp.getCompAcc() != null ? cp.getCompAcc() : "") + " - " + (cp.getAccUsername() != null ? cp.getAccUsername() : "");
            break;
        }
    }

    // Kumpulkan senarai nama company yang unik untuk dropdown pertama
    Set<String> uniqueCompanies = new LinkedHashSet<>();
    for (CompanyPackage cp : cpList) {
        String cName = (cp.getCompName() != null && !cp.getCompName().trim().isEmpty())
                ? cp.getCompName().trim()
                : ("Company #" + cp.getCompID());
        uniqueCompanies.add(cName);
    }

    int nextFollowCount = 1;
    if (srList != null) {
        for (ServiceRequest item : srList) {
            if (item.getRequestType() != null && item.getRequestType().toUpperCase().contains("FOLLOW")) {
                nextFollowCount++;
            }
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Service Request Form - Alpine Software Solutions</title>
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/css/companyPackage.css">
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/css/serviceRequest.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        .level-selector-grid {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 10px;
            margin-top: 6px;
        }
        .level-option-card {
            position: relative;
            cursor: pointer;
            margin: 0;
        }
        .level-option-card input[type="radio"] {
            position: absolute;
            opacity: 0;
            pointer-events: none;
        }
        .level-card-body {
            background-color: #FFFFFF;
            border: 1.5px solid #C7D2FE;
            border-radius: 14px;
            padding: 10px 12px;
            text-align: center;
            transition: all 0.18s ease;
        }
        .level-option-card:hover .level-card-body {
            border-color: #292678;
            background-color: #F8FAFF;
        }
        .level-option-card input[type="radio"]:checked + .level-card-body {
            background-color: #292678;
            border-color: #292678;
            color: #FFFFFF;
            box-shadow: 0 4px 12px rgba(41, 38, 120, 0.22);
        }
        .level-num {
            display: block;
            font-size: 12.5px;
            font-weight: 800;
            letter-spacing: 0.3px;
        }
        .level-desc {
            display: block;
            font-size: 10.5px;
            font-weight: 600;
            opacity: 0.8;
            margin-top: 2px;
        }
        .staff-filter-hint {
            display: inline-block;
            font-size: 11px;
            font-weight: 600;
            color: #4B5589;
            margin-top: 5px;
        }

        /* Label bersih satu baris (HCI) */
        .upload-label-row {
            display: flex;
            align-items: baseline;
            gap: 6px;
            margin-bottom: 6px;
        }
        .upload-label-row .opt-tag {
            font-size: 11.5px;
            font-weight: 500;
            color: #5A6599;
        }

        /* Senarai fail berkonsepkan kad baris (HCI Clean List) */
        .evidence-preview-wrap {
            display: flex;
            flex-direction: column;
            gap: 8px;
            margin-top: 10px;
        }
        .evidence-file-row {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 10px;
            background-color: #FFFFFF;
            border: 1.5px solid #E0E7FF;
            border-radius: 12px;
            padding: 8px 12px;
            box-shadow: 0 2px 6px rgba(41, 38, 120, 0.06);
            transition: border-color 0.15s ease, transform 0.15s ease;
        }
        .evidence-file-row:hover {
            border-color: #A5B4FC;
            transform: translateY(-1px);
        }
        .ev-file-left {
            display: flex;
            align-items: center;
            gap: 10px;
            min-width: 0;
        }
        .ev-file-icon {
            width: 32px;
            height: 32px;
            border-radius: 8px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 14px;
            flex-shrink: 0;
        }
        .ev-icon-pdf { background-color: #FEE2E2; color: #DC2626; }
        .ev-icon-img { background-color: #DBEAFE; color: #2563EB; }
        .ev-icon-doc { background-color: #EEF2FF; color: #292678; }

        .ev-file-info {
            display: flex;
            flex-direction: column;
            min-width: 0;
        }
        .ev-file-name {
            font-size: 12.5px;
            font-weight: 700;
            color: #1E1B4B;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }
        .ev-file-size {
            font-size: 11px;
            font-weight: 500;
            color: #64748B;
        }
        .ev-remove-btn {
            width: 26px;
            height: 26px;
            border-radius: 50%;
            border: none;
            background-color: #FEE2E2;
            color: #DC2626;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 12px;
            cursor: pointer;
            flex-shrink: 0;
            transition: background-color 0.15s ease, color 0.15s ease;
        }
        .ev-remove-btn:hover {
            background-color: #DC2626;
            color: #FFFFFF;
        }

        /* Loading spinner untuk butang SUBMIT */
        .btn-spinner {
            display: inline-block;
            width: 14px;
            height: 14px;
            border: 2px solid rgba(255, 255, 255, 0.35);
            border-top-color: #FFFFFF;
            border-radius: 50%;
            animation: spin 0.7s linear infinite;
            margin-right: 6px;
            vertical-align: middle;
        }
        @keyframes spin {
            to { transform: rotate(360deg); }
        }

        @media (max-width: 640px) {
            .level-selector-grid { grid-template-columns: 1fr; }
        }
    </style>
</head>
<body>

    <jsp:include page="/includes/sidebar.jsp">
        <jsp:param name="activeMenu" value="service" />
    </jsp:include>

    <main class="main-content">

        <div class="title-header" style="margin-bottom: 14px; display: flex; align-items: flex-start; gap: 14px;">
            <a href="<%= isFollowUp ? (request.getContextPath() + "/ServiceRequestServlet?action=view&id=" + escHtml(prevReqId)) : (request.getContextPath() + "/ServiceRequestServlet") %>" 
               class="btn-back-square" title="Back" style="margin-top: 4px;">
                <i class="fa-solid fa-chevron-left"></i>
            </a>
            <div>
                <h1 class="page-title" style="margin-bottom: 2px;">SERVICE REQUEST FORM</h1>
                <% if (isFollowUp) { %>
                    <p style="margin: 0; font-size: 13.5px; font-weight: 700; color: #B91C1C;">
                        Follow-Up Request
                    </p>
                <% } else { %>
                    <p style="margin: 0; font-size: 13.5px; font-weight: 500; color: #5A6599;">
                        New Request
                    </p>
                <% } %>
            </div>
        </div>

        <% if (!hasCategories) { %>
            <div style="max-width: 960px; background-color: #FEE2E2; border: 1.5px solid #EF4444; color: #B91C1C; padding: 14px 20px; border-radius: 16px; font-size: 13px; font-weight: 600; margin-bottom: 18px; display: flex; align-items: center; justify-content: space-between; gap: 14px; flex-wrap: wrap;">
                <div style="display: flex; align-items: center; gap: 10px;">
                    <i class="fa-solid fa-triangle-exclamation" style="font-size: 17px;"></i>
                    <span>No Category exists in the database yet. You cannot submit a Service Request until at least one Category is created.</span>
                </div>
                <a href="${pageContext.request.contextPath}/CategoryServlet" style="background-color: #B91C1C; color: #FFFFFF; padding: 8px 16px; border-radius: 12px; font-size: 11.5px; font-weight: 700; text-decoration: none; white-space: nowrap;">
                    + CREATE CATEGORY NOW
                </a>
            </div>
        <% } %>

        <!-- STEP PROGRESS BAR -->
        <div class="sr-stepper">
            <div class="sr-step-item active" id="ind-1">
                <div class="sr-step-dot"></div>
                <span class="sr-step-label">company<br>details</span>
            </div>
            <div class="sr-step-line <%= isFollowUp ? "active" : "" %>" id="line-1"></div>
            <div class="sr-step-item <%= isFollowUp ? "active" : "" %>" id="ind-2">
                <div class="sr-step-dot"></div>
                <span class="sr-step-label">request<br>details</span>
            </div>
            <div class="sr-step-line" id="line-2"></div>
            <div class="sr-step-item" id="ind-3">
                <div class="sr-step-dot"></div>
                <span class="sr-step-label">assignment<br>details</span>
            </div>
            <div class="sr-step-line" id="line-3"></div>
            <div class="sr-step-item" id="ind-4">
                <div class="sr-step-dot"></div>
                <span class="sr-step-label">confirmation</span>
            </div>
        </div>

        <!-- MAIN FORM -->
        <form action="${pageContext.request.contextPath}/ServiceRequestServlet" method="post" enctype="multipart/form-data" id="srWizardForm" onsubmit="return validateBeforeSubmit();">
            <input type="hidden" name="action" value="<%= isFollowUp ? "createFollowUp" : "createNew" %>">
            <input type="hidden" name="requestEvidence" id="in-evidence-name" value="">

            <!-- ==================== STEP 1: COMPANY DETAILS ==================== -->
            <div class="sr-wizard-card" id="step-1" style="<%= isFollowUp ? "display: none;" : "" %>">
                <div>
                    <h3 style="margin-bottom: 22px;">COMPANY DETAILS</h3>

                    <!-- 1. PILIH NAMA COMPANY SAHAJA -->
                    <div class="sr-field">
                        <label>Company Name</label>
                        <select id="in-company-name" class="sr-pill-input" onchange="filterAccountsByCompany()" required>
                            <option value="" disabled <%= !isFollowUp ? "selected" : "" %>>Select Company Name</option>
                            <% for (String cName : uniqueCompanies) { %>
                                <option value="<%= escHtml(cName) %>" <%= (isFollowUp && cName.equals(prevCompany)) ? "selected" : "" %>>
                                    <%= escHtml(cName) %>
                                </option>
                            <% } %>
                        </select>
                    </div>

                    <!-- 2. PILIH AKAUN MANA SATU (HANYA KELUAR AKAUN COMPANY DI ATAS) -->
                    <div class="sr-field">
                        <label>Selected Company Account</label>
                        <select name="companyPackageID" id="in-cp" class="sr-pill-input" onchange="syncCompanyInfo()" required <%= !isFollowUp ? "disabled" : "" %>>
                            <option value="" disabled <%= !isFollowUp ? "selected" : "" %>>Select Company Name First</option>
                            <% for (CompanyPackage cp : cpList) {
                                String cpId = cp.getCompanyPackageID() != null ? cp.getCompanyPackageID() : "";
                                String cName = (cp.getCompName() != null && !cp.getCompName().trim().isEmpty()) ? cp.getCompName().trim() : "Company #" + cp.getCompID();
                                String pName = cp.getPackageName() != null ? cp.getPackageName() : "Package #" + cp.getPackageID();
                                String accStr = (cp.getCompAcc() != null ? cp.getCompAcc() : "") + " - " + (cp.getAccUsername() != null ? cp.getAccUsername() : "");
                            %>
                                <option value="<%= escHtml(cpId) %>"
                                        data-company="<%= escHtml(cName) %>"
                                        data-package="<%= escHtml(pName) %>"
                                        data-account="<%= escHtml(accStr) %>"
                                        <%= (isFollowUp && cpId.equals(prevCpId)) ? "selected" : "" %>>
                                    <%= escHtml(accStr) %>
                                </option>
                            <% } %>
                        </select>
                    </div>

                    <!-- 3. AUTO-FILLED PACKAGE -->
                    <div class="sr-field">
                        <label>Selected Package</label>
                        <input type="text" id="in-package-display" class="sr-pill-input" value="<%= isFollowUp ? escHtml(prevPackage) : "" %>" placeholder="Auto-filled from selected account" readonly>
                    </div>
                </div>

                <div class="sr-wizard-footer">
                    <button type="button" class="btn-wizard-next" onclick="nextStep(1, 2)">NEXT</button>
                </div>
            </div>
            
            <!-- ==================== STEP 2: REQUEST DETAILS ==================== -->
            <div class="sr-wizard-card <%= isFollowUp ? "wide-confirm" : "" %>" id="step-2" style="<%= isFollowUp ? "display: flex;" : "display: none;" %>">
                <div>
                    <div style="display: flex; justify-content: space-between; align-items: flex-start; flex-wrap: wrap; gap: 8px; margin-bottom: 16px;">
                        <div>
                            <h3 style="margin-bottom: 2px;">REQUEST DETAILS</h3>
                            <span style="font-size: 12px; font-weight: 700; color: <%= isFollowUp ? "#B91C1C" : "#5A6599" %>; letter-spacing: 0.4px;">
                                <%= isFollowUp ? "FOLLOW-UP REQUEST" : "NEW REQUEST" %>
                            </span>
                        </div>
                        <% if (isFollowUp) { %>
                            <span style="font-size: 12px; font-weight: 600; color: #292678; background: rgba(255,255,255,0.65); padding: 6px 14px; border-radius: 14px;">
                                <i class="fa-solid fa-building"></i> <%= escHtml(prevCompany) %> &bull; <%= escHtml(prevPackage) %>
                            </span>
                        <% } %>
                    </div>

                    <% if (isFollowUp) { %>
                        <input type="hidden" name="categoryID" value="<%= escHtml(prevCatId) %>">
                        <input type="hidden" name="requestTitle" id="in-title" value="<%= escHtml(prevCategory) %>">
                        <input type="hidden" name="requestRemark" value="<%= escHtml(prevRemark) %>">

                        <div class="hci-followup-grid">
                            <div>
                                <div style="display: grid; grid-template-columns: 1.4fr 0.8fr; gap: 14px;">
                                    <div class="sr-field">
                                        <label for="in-prev-id">Previous Request ID</label>
                                        <input type="text" id="in-prev-id" class="sr-pill-input sr-pill-locked" value="<%= escHtml(prevDisplayId) %>" readonly>
                                    </div>

                                    <div class="sr-field">
                                        <label for="in-followup-count">Follow-up count</label>
                                        <input type="number" name="followUpCount" id="in-followup-count" class="sr-pill-input sr-pill-locked" style="width: 100%; text-align: center;" value="<%= nextFollowCount %>" readonly>
                                    </div>
                                </div>

                                <div class="sr-field">
                                    <label for="in-remark">Follow-up reason <span style="color:#DC2626;">*</span></label>
                                    <textarea name="followUpReason" id="in-remark" class="sr-textarea" style="height: 100px;" placeholder="State the specific reason for this follow-up request..." required></textarea>
                                </div>

                                <div class="sr-field" style="margin-bottom: 0;">
                                    <div class="upload-label-row">
                                        <label style="margin: 0;">Request Evidence</label>
                                        <span class="opt-tag">(Optional)</span>
                                    </div>
                                    <label for="in-evidence" class="hci-upload-clean">
                                        <i class="fa-solid fa-cloud-arrow-up"></i>
                                        <span class="up-main" id="upload-filename">Upload files</span>
                                        <span class="up-sub">Click to add screenshots, PDF or supporting documents</span>
                                    </label>
                                    <input type="file"
                                           id="in-evidence"
                                           name="requestEvidenceFiles"
                                           accept=".pdf,image/*,.doc,.docx,.xls,.xlsx,.txt"
                                           multiple
                                           style="display: none;"
                                           onchange="handleMultipleFiles(this)">
                                    <div id="evidence-preview-list" class="evidence-preview-wrap"></div>
                                </div>
                            </div>

                            <div class="hci-ref-panel">
                                <div class="hci-ref-header">
                                    <i class="fa-solid fa-lock"></i> Original Request Details (Read-Only)
                                </div>

                                <div style="margin-bottom: 14px;">
                                    <span style="display: block; font-size: 11px; font-weight: 700; text-transform: uppercase; letter-spacing: 0.7px; color: #5A6599; margin-bottom: 4px;">Phone Number</span>
                                    <div class="phone-chunk" style="background-color: #FFFFFF; border-left: 4px solid #292678; padding: 9px 14px; border-radius: 10px; font-size: 14px; font-weight: 700; color: #111827;">
                                        <%= escHtml(prevPhone) %>
                                    </div>
                                </div>

                                <div style="margin-bottom: 14px;">
                                    <span style="display: block; font-size: 11px; font-weight: 700; text-transform: uppercase; letter-spacing: 0.7px; color: #5A6599; margin-bottom: 4px;">Category</span>
                                    <div style="background-color: #FFFFFF; border-left: 4px solid #292678; padding: 9px 14px; border-radius: 10px; font-size: 14px; font-weight: 700; color: #111827;">
                                        <%= escHtml(prevCategory) %>
                                    </div>
                                </div>

                                <div style="margin-bottom: 0;">
                                    <span style="display: block; font-size: 11px; font-weight: 700; text-transform: uppercase; letter-spacing: 0.7px; color: #5A6599; margin-bottom: 4px;">Request Remark</span>
                                    <div style="background-color: #FFFFFF; border-left: 4px solid #292678; padding: 10px 14px; border-radius: 10px; font-size: 13.5px; font-weight: 600; color: #1F2937; line-height: 1.45;">
                                        <%= escHtml(prevRemark) %>
                                    </div>
                                </div>
                            </div>
                        </div>

                    <% } else { %>
                        <!-- FORM NEW REQUEST -->
                        <div class="sr-field">
                            <label>Category <span style="color:#DC2626;">*</span></label>
                            <select name="categoryID" id="in-category" class="sr-pill-input" onchange="syncCategoryTitle()" required <%= !hasCategories ? "disabled" : "" %>>
                                <% if (!hasCategories) { %>
                                    <option value="" disabled selected>No Category Available — Create a Category First</option>
                                <% } else { %>
                                    <option value="" disabled selected>Select Category</option>
                                    <% for (Category cat : catList) { %>
                                        <option value="<%= escHtml(cat.getCategoryID()) %>" data-catname="<%= escHtml(cat.getCategoryName()) %>">
                                            <%= escHtml(cat.getCategoryName()) %>
                                        </option>
                                    <% } %>
                                <% } %>
                            </select>
                        </div>

                        <div class="sr-field">
                            <label>Request Title <span style="color:#DC2626;">*</span></label>
                            <input type="text" name="requestTitle" id="in-title" class="sr-pill-input" placeholder="e.g. INSTALLATION SQL ACCOUNTING" required>
                        </div>

                        <div class="sr-two-col">
                            <div class="sr-field">
                                <label>Request remark <span style="color:#DC2626;">*</span></label>
                                <textarea name="requestRemark" id="in-remark" class="sr-textarea" placeholder="Write service request details or issues..." required></textarea>
                            </div>

                            <div class="sr-field">
                                <div class="upload-label-row">
                                    <label style="margin: 0;">Request Evidence</label>
                                    <span class="opt-tag">(Optional)</span>
                                </div>
                                <label for="in-evidence" class="hci-upload-clean">
                                    <i class="fa-solid fa-cloud-arrow-up"></i>
                                    <span class="up-main" id="upload-filename">Upload files</span>
                                    <span class="up-sub">Click to add screenshots, PDF or supporting documents</span>
                                </label>
                                <input type="file"
                                       id="in-evidence"
                                       name="requestEvidenceFiles"
                                       accept=".pdf,image/*,.doc,.docx,.xls,.xlsx,.txt"
                                       multiple
                                       style="display: none;"
                                       onchange="handleMultipleFiles(this)">
                                <div id="evidence-preview-list" class="evidence-preview-wrap"></div>
                            </div>
                        </div>
                    <% } %>
                </div>

                <div class="sr-wizard-footer" style="justify-content: space-between;">
                    <% if (isFollowUp) { %>
                        <a href="${pageContext.request.contextPath}/ServiceRequestServlet?action=view&id=<%= escHtml(prevReqId) %>" class="btn-wizard-back" style="text-decoration:none;">CANCEL</a>
                    <% } else { %>
                        <button type="button" class="btn-wizard-back" onclick="showStep(1)">BACK</button>
                    <% } %>
                    <button type="button" class="btn-wizard-next" onclick="nextStep(2, 3)">NEXT</button>
                </div>
            </div>

            <!-- ==================== STEP 3: ASSIGNMENT DETAILS ==================== -->
            <div class="sr-wizard-card" id="step-3" style="display: none;">
                <div>
                    <h3 style="margin-bottom: 18px;">ASSIGNMENT DETAILS</h3>

                    <div class="sr-field">
                        <label>Assign Level <span style="color:#DC2626;">*</span></label>
                        <div class="level-selector-grid">
                            <label class="level-option-card">
                                <input type="radio" name="assignLevel" value="1" checked onchange="filterStaffByLevel(1)">
                                <div class="level-card-body">
                                    <span class="level-num">Level 1</span>
                                    <span class="level-desc">Junior / Standard</span>
                                </div>
                            </label>

                            <label class="level-option-card">
                                <input type="radio" name="assignLevel" value="2" onchange="filterStaffByLevel(2)">
                                <div class="level-card-body">
                                    <span class="level-num">Level 2</span>
                                    <span class="level-desc">Senior Staff</span>
                                </div>
                            </label>

                            <label class="level-option-card">
                                <input type="radio" name="assignLevel" value="3" onchange="filterStaffByLevel(3)">
                                <div class="level-card-body">
                                    <span class="level-num">Level 3</span>
                                    <span class="level-desc">Administrator</span>
                                </div>
                            </label>
                        </div>
                    </div>

                    <div class="sr-field">
                        <label for="in-staff">Assign person <span style="color:#DC2626;">*</span></label>
                        <select name="assignedTo" id="in-staff" class="sr-pill-input" required>
                            <option value="" disabled selected>Select available user</option>
                        </select>
                        <span class="staff-filter-hint" id="staff-level-hint">Showing available staff from database.</span>
                    </div>

                    <% if (!isFollowUp) { %>
                    <div class="sr-field">
                        <label>Preferred Completion Date <span style="color:#DC2626;">*</span></label>
                        <input type="date" name="preferredCompletionDate" id="in-complete-by" class="sr-pill-input sr-date-input" required>
                    </div>

                    <div class="sr-field" style="margin-bottom: 0;">
                        <label>Priority Level</label>
                        <div class="sr-radio-group">
                            <label class="sr-radio-label">
                                <input type="radio" name="priorityLevel" value="Low"> Low
                            </label>
                            <label class="sr-radio-label">
                                <input type="radio" name="priorityLevel" value="Medium" checked> Medium
                            </label>
                            <label class="sr-radio-label">
                                <input type="radio" name="priorityLevel" value="High"> High
                            </label>
                        </div>
                    </div>
                    <% } %>
                </div>

                <div class="sr-wizard-footer" style="justify-content: space-between;">
                    <button type="button" class="btn-wizard-back" onclick="showStep(2)">BACK</button>
                    <button type="button" class="btn-wizard-next" onclick="nextStep(3, 4)">NEXT</button>
                </div>
            </div>

<!-- ==================== STEP 4: CONFIRMATION SUMMARY ==================== -->
            <div class="sr-wizard-card wide-confirm" id="step-4" style="display: none;">
                <div>
                    <h3>SERVICE REQUEST DETAILS</h3>
                    <span class="sr-sub-tag">Please review all information before submitting</span>

                    <div class="sr-confirm-grid">
                        <div>
                            <div class="sr-summary-item">
                                <span class="sr-summary-label">Company name</span>
                                <div class="sr-summary-value" id="sum-company">-</div>
                            </div>
                            <div class="sr-summary-item">
                                <span class="sr-summary-label">Package name</span>
                                <div class="sr-summary-value" id="sum-package">-</div>
                            </div>
                            <div class="sr-summary-item">
                                <span class="sr-summary-label">Company account</span>
                                <div class="sr-summary-value" id="sum-account">-</div>
                            </div>
                        </div>

                        <div>
                            <div class="sr-summary-item">
                                <span class="sr-summary-label">Request Type</span>
                                <div class="sr-summary-value" style="<%= isFollowUp ? "background-color:#FEE2E2; color:#B91C1C;" : "" %>">
                                    <%= isFollowUp ? "FOLLOW-UP REQUEST" : "NEW REQUEST" %>
                                </div>
                            </div>
                            <% if (isFollowUp) { %>
                                <div class="sr-summary-item">
                                    <span class="sr-summary-label">Previous Request ID / Count</span>
                                    <div class="sr-summary-value"><%= escHtml(prevDisplayId) %> (#<%= nextFollowCount %>)</div>
                                </div>
                            <% } %>
                            <div class="sr-summary-item">
                                <span class="sr-summary-label">Category / Title</span>
                                <div class="sr-summary-value" id="sum-category">-</div>
                            </div>
                            <div class="sr-summary-item">
                                <span class="sr-summary-label"><%= isFollowUp ? "Follow-up reason" : "Request remark" %></span>
                                <div class="sr-summary-value sr-summary-remark" id="sum-remark">-</div>
                            </div>
                            <div class="sr-summary-item">
                                <span class="sr-summary-label">Request Evidence</span>
                                <div class="sr-summary-value" id="sum-evidence">No file uploaded</div>
                            </div>
                        </div>

                        <div>
                            <div class="sr-summary-item">
                                <span class="sr-summary-label">Assign Level</span>
                                <div class="sr-summary-value" id="sum-assign-level">-</div>
                            </div>
                            <div class="sr-summary-item">
                                <span class="sr-summary-label">Assign person</span>
                                <div class="sr-summary-value" id="sum-staff">-</div>
                            </div>
                            <% if (!isFollowUp) { %>
                            <div class="sr-summary-item">
                                <span class="sr-summary-label">Priority Level</span>
                                <div class="sr-summary-value" id="sum-priority">-</div>
                            </div>
                            <div class="sr-summary-item">
                                <span class="sr-summary-label">Complete by</span>
                                <div class="sr-summary-value" id="sum-complete-by">-</div>
                            </div>
                            <% } %>
                        </div>
                    </div>
                </div>

                <div class="sr-wizard-footer" style="justify-content: space-between;">
                    <button type="button" class="btn-wizard-back" onclick="showStep(3)">BACK</button>
                    <% if (hasCategories) { %>
                        <button type="submit" class="btn-wizard-next" id="srSubmitBtn">SUBMIT</button>
                    <% } else { %>
                        <button type="button" class="btn-wizard-next" disabled style="opacity: 0.5; cursor: not-allowed;" title="Create at least one Category first">
                            SUBMIT LOCKED
                        </button>
                    <% } %>
                </div>
            </div>

        </form>
    </main>

    <script>
        const isFollowUpMode = <%= isFollowUp %>;
        const hasCategories  = <%= hasCategories %>;

        // Senarai user dari database dengan pemetaan level TEPAT (1=Junior, 2=Senior, 3=Admin)
        const dbUsers = [
            <% for (int i = 0; i < staffList.size(); i++) {
                User u = staffList.get(i);
                String uRole = u.getUserRole() != null ? u.getUserRole().trim().toUpperCase() : "STAFF";
                int lvl = 1;
                if (uRole.contains("ADMIN") || uRole.contains("3")) {
                    lvl = 3;
                } else if (uRole.contains("SENIOR") || uRole.contains("2")) {
                    lvl = 2;
                } else {
                    lvl = 1;
                }
            %>
            {
                username: "<%= escJs(u.getUsername()) %>",
                role: "<%= escJs(uRole) %>",
                level: <%= lvl %>
            }<%= (i < staffList.size() - 1) ? "," : "" %>
            <% } %>
        ];

        const levelDescriptions = {
            1: "Level 1 (Junior / Standard)",
            2: "Level 2 (Senior Staff)",
            3: "Level 3 (Administrator)"
        };

        // Simpan semua option akaun asal sebelum ditapis mengikut Company Name
        const allAccountOptions = [];

        // Simpan semua fail terkumpul (boleh tambah berperingkat & buang satu-satu)
        let selectedEvidenceFiles = [];

        function escapeHtmlJs(str) {
            return String(str)
                .replace(/&/g, "&amp;")
                .replace(/</g, "&lt;")
                .replace(/>/g, "&gt;")
                .replace(/"/g, "&quot;");
        }

        function formatFileSize(bytes) {
            if (!bytes || bytes === 0) return "0 KB";
            if (bytes < 1024) return bytes + " B";
            if (bytes < 1024 * 1024) return (bytes / 1024).toFixed(1) + " KB";
            return (bytes / (1024 * 1024)).toFixed(2) + " MB";
        }

        function getEvidenceIconMeta(fileName) {
            const lower = String(fileName || "").toLowerCase();
            if (lower.endsWith(".pdf")) {
                return { cls: "ev-icon-pdf", icon: "fa-solid fa-file-pdf" };
            }
            if (lower.match(/\.(jpg|jpeg|png|gif|webp|bmp)$/)) {
                return { cls: "ev-icon-img", icon: "fa-solid fa-file-image" };
            }
            return { cls: "ev-icon-doc", icon: "fa-solid fa-file-lines" };
        }

        function handleMultipleFiles(input) {
            if (!input || !input.files || input.files.length === 0) return;

            Array.from(input.files).forEach(file => {
                // Elak fail yang sama dimasukkan dua kali
                const exists = selectedEvidenceFiles.some(
                    f => f.name === file.name && f.size === file.size
                );
                if (!exists) {
                    selectedEvidenceFiles.push(file);
                }
            });

            syncEvidenceInputAndUI();
        }

        function removeEvidenceFile(index) {
            selectedEvidenceFiles.splice(index, 1);
            syncEvidenceInputAndUI();
        }

        function syncEvidenceInputAndUI() {
            const input          = document.getElementById("in-evidence");
            const labelSpan      = document.getElementById("upload-filename");
            const hiddenEvidence = document.getElementById("in-evidence-name");
            const sumEvidence    = document.getElementById("sum-evidence");
            const previewList    = document.getElementById("evidence-preview-list");

            // Masukkan semula semua fail terkumpul ke dalam <input type="file">
            if (input) {
                const dt = new DataTransfer();
                selectedEvidenceFiles.forEach(file => dt.items.add(file));
                input.files = dt.files;
            }

            if (selectedEvidenceFiles.length === 0) {
                if (labelSpan) labelSpan.textContent = "Upload files";
                if (hiddenEvidence) hiddenEvidence.value = "";
                if (sumEvidence) sumEvidence.textContent = "No file uploaded";
                if (previewList) previewList.innerHTML = "";
                return;
            }

            const names = selectedEvidenceFiles.map(f => f.name);
            const joined = names.join(", ");

            if (labelSpan) {
                labelSpan.textContent = names.length === 1
                    ? "1 file attached"
                    : names.length + " files attached";
            }
            if (hiddenEvidence) hiddenEvidence.value = joined;
            if (sumEvidence) sumEvidence.textContent = joined;

            if (previewList) {
                previewList.innerHTML = "";
                selectedEvidenceFiles.forEach((file, idx) => {
                    const meta = getEvidenceIconMeta(file.name);
                    const row = document.createElement("div");
                    row.className = "evidence-file-row";
                    row.innerHTML =
                        '<div class="ev-file-left">' +
                            '<div class="ev-file-icon ' + meta.cls + '">' +
                                '<i class="' + meta.icon + '"></i>' +
                            '</div>' +
                            '<div class="ev-file-info">' +
                                '<span class="ev-file-name" title="' + escapeHtmlJs(file.name) + '">' + escapeHtmlJs(file.name) + '</span>' +
                                '<span class="ev-file-size">' + formatFileSize(file.size) + '</span>' +
                            '</div>' +
                        '</div>' +
                        '<button type="button" class="ev-remove-btn" onclick="removeEvidenceFile(' + idx + ')" title="Remove file">' +
                            '<i class="fa-solid fa-xmark"></i>' +
                        '</button>';
                    previewList.appendChild(row);
                });
            }
        }

        function chunkPhoneNumber(raw) {
            if (!raw) return '-';
            const trimmed = raw.trim();
            if (!trimmed || trimmed === '-') return '-';

            let digits = trimmed.replace(/\D+/g, '');
            if (digits.startsWith('60') && digits.length >= 11) {
                digits = '0' + digits.substring(2);
            }

            if (digits.startsWith('011') && digits.length === 11) {
                return digits.slice(0, 3) + '-' + digits.slice(3, 7) + ' ' + digits.slice(7);
            }
            if (digits.startsWith('01') && digits.length === 10) {
                return digits.slice(0, 3) + '-' + digits.slice(3, 6) + ' ' + digits.slice(6);
            }
            if (digits.startsWith('03') && digits.length === 10) {
                return digits.slice(0, 2) + '-' + digits.slice(2, 6) + ' ' + digits.slice(6);
            }
            if (digits.startsWith('0') && digits.length === 9) {
                return digits.slice(0, 2) + '-' + digits.slice(2, 5) + ' ' + digits.slice(5);
            }
            return digits.replace(/(\d{3})(\d{3,4})(\d{4})/, '$1-$2 $3');
        }

        function filterAccountsByCompany(keepSelected) {
            const compSelect = document.getElementById("in-company-name");
            const cpSelect   = document.getElementById("in-cp");
            const pkgDisplay = document.getElementById("in-package-display");
            if (!compSelect || !cpSelect) return;

            const selectedComp = compSelect.value;
            const prevVal = keepSelected ? cpSelect.value : "";

            cpSelect.innerHTML = "";

            if (!selectedComp) {
                cpSelect.disabled = true;
                cpSelect.innerHTML = '<option value="" disabled selected>Select Company Name First</option>';
                if (pkgDisplay) pkgDisplay.value = "";
                return;
            }

            const matched = allAccountOptions.filter(item => item.company === selectedComp);

            const placeholder = document.createElement("option");
            placeholder.value = "";
            placeholder.disabled = true;
            placeholder.selected = !prevVal;
            placeholder.textContent = matched.length > 0 ? "Select Company Account" : "No accounts found for this company";
            cpSelect.appendChild(placeholder);

            matched.forEach(item => {
                const opt = document.createElement("option");
                opt.value = item.value;
                opt.setAttribute("data-company", item.company);
                opt.setAttribute("data-package", item.packageName);
                opt.setAttribute("data-account", item.account);
                opt.textContent = item.text;
                if (prevVal && item.value === prevVal) {
                    opt.selected = true;
                }
                cpSelect.appendChild(opt);
            });

            cpSelect.disabled = matched.length === 0;
            syncCompanyInfo();
        }

        function syncCompanyInfo() {
            const cpSelect   = document.getElementById("in-cp");
            const pkgDisplay = document.getElementById("in-package-display");
            if (!cpSelect) return;
            const opt = cpSelect.options[cpSelect.selectedIndex];
            if (pkgDisplay) {
                pkgDisplay.value = (opt && opt.value) ? (opt.getAttribute("data-package") || "") : "";
            }
        }

        // TAPIS STAFF TEPAT MENGIKUT LEVEL (1 / 2 / 3)
        function filterStaffByLevel(level) {
            const staffSelect = document.getElementById("in-staff");
            const hintEl      = document.getElementById("staff-level-hint");
            if (!staffSelect) return;

            const targetLvl = parseInt(level, 10);
            const filtered = dbUsers.filter(u => u.level === targetLvl);

            staffSelect.innerHTML = "";

            if (filtered.length === 0) {
                const emptyOpt = document.createElement("option");
                emptyOpt.value = "";
                emptyOpt.disabled = true;
                emptyOpt.selected = true;
                emptyOpt.textContent = "No staff available for " + (levelDescriptions[targetLvl] || ("Level " + targetLvl));
                staffSelect.appendChild(emptyOpt);

                if (hintEl) {
                    hintEl.textContent = "No " + (levelDescriptions[targetLvl] || ("Level " + targetLvl)) + " users found in database.";
                }
                return;
            }

            const placeholder = document.createElement("option");
            placeholder.value = "";
            placeholder.disabled = true;
            placeholder.selected = true;
            placeholder.textContent = "Select available user for Level " + targetLvl;
            staffSelect.appendChild(placeholder);

            filtered.forEach(user => {
                const opt = document.createElement("option");
                opt.value = user.username;
                opt.textContent = user.username + " (" + user.role + ")";
                staffSelect.appendChild(opt);
            });

            if (hintEl) {
                hintEl.textContent = "Showing " + filtered.length + " " + (levelDescriptions[targetLvl] || ("Level " + targetLvl)) + " user(s).";
            }
        }
        function syncCategoryTitle() {
            const catSelect = document.getElementById("in-category");
            const titleInput = document.getElementById("in-title");
            if (!catSelect || !titleInput) return;
            const opt = catSelect.options[catSelect.selectedIndex];
            if (opt && !titleInput.value.trim()) {
                titleInput.value = opt.getAttribute("data-catname") || "";
            }
        }

        function showStep(stepNum) {
            for (let i = 1; i <= 4; i++) {
                const card = document.getElementById("step-" + i);
                if (card) {
                    card.style.display = (i === stepNum) ? "flex" : "none";
                }
                const ind = document.getElementById("ind-" + i);
                if (ind) {
                    ind.classList.toggle("active", i <= stepNum);
                }
                if (i < 4) {
                    const line = document.getElementById("line-" + i);
                    if (line) {
                        line.classList.toggle("active", i < stepNum);
                    }
                }
            }
        }

        function nextStep(current, target) {
            if (current === 1) {
                const compSelect = document.getElementById("in-company-name");
                const cpSelect   = document.getElementById("in-cp");
                if (!compSelect || !compSelect.value) {
                    alert("Please select a Company Name first.");
                    return;
                }
                if (!cpSelect || !cpSelect.value) {
                    alert("Please select a Company Account.");
                    return;
                }
            } else if (current === 2) {
                if (!isFollowUpMode) {
                    if (!hasCategories) {
                        alert("Cannot proceed: Please create at least one Category first.");
                        return;
                    }
                    const catSelect = document.getElementById("in-category");
                    const titleInput = document.getElementById("in-title");
                    if (!catSelect || !catSelect.value) {
                        alert("Please select a Category.");
                        return;
                    }
                    if (!titleInput || !titleInput.value.trim()) {
                        alert("Please enter a Request Title.");
                        return;
                    }
                }
                const remarkInput = document.getElementById("in-remark");
                if (!remarkInput || !remarkInput.value.trim()) {
                    alert("Please enter the request remark / follow-up reason.");
                    return;
                }
            } else if (current === 3) {
                const staffSelect = document.getElementById("in-staff");
                if (!staffSelect || !staffSelect.value) {
                    alert("Please select an assigned person.");
                    return;
                }
                if (!isFollowUpMode) {
                    const dateInput = document.getElementById("in-complete-by");
                    if (!dateInput || !dateInput.value) {
                        alert("Please select a Preferred Completion Date.");
                        return;
                    }
                }
                populateSummary();
            }

            showStep(target);
        }

        function populateSummary() {
            const cpSelect = document.getElementById("in-cp");
            if (cpSelect && cpSelect.selectedIndex >= 0) {
                const opt = cpSelect.options[cpSelect.selectedIndex];
                document.getElementById("sum-company").textContent = opt.getAttribute("data-company") || "-";
                document.getElementById("sum-package").textContent = opt.getAttribute("data-package") || "-";
                document.getElementById("sum-account").textContent = opt.getAttribute("data-account") || "-";
            }

            if (isFollowUpMode) {
                document.getElementById("sum-category").textContent = "<%= escJs(prevCategory) %>";
            } else {
                const catSelect = document.getElementById("in-category");
                const catName = (catSelect && catSelect.selectedIndex >= 0)
                    ? (catSelect.options[catSelect.selectedIndex].getAttribute("data-catname") || "")
                    : "";
                const titleVal = document.getElementById("in-title").value.trim();
                document.getElementById("sum-category").textContent = catName ? (catName + " — " + titleVal) : titleVal;
            }

            document.getElementById("sum-remark").textContent = document.getElementById("in-remark").value.trim() || "-";

            const evVal = document.getElementById("in-evidence-name").value;
            document.getElementById("sum-evidence").textContent = evVal ? evVal : "No file uploaded";

            const lvlRadio = document.querySelector('input[name="assignLevel"]:checked');
            const lvlVal = lvlRadio ? parseInt(lvlRadio.value, 10) : 1;
            document.getElementById("sum-assign-level").textContent = levelDescriptions[lvlVal] || ("Level " + lvlVal);

            const staffSelect = document.getElementById("in-staff");
            document.getElementById("sum-staff").textContent = staffSelect ? staffSelect.value : "-";

            if (!isFollowUpMode) {
                const prioRadio = document.querySelector('input[name="priorityLevel"]:checked');
                document.getElementById("sum-priority").textContent = prioRadio ? prioRadio.value : "Medium";
                document.getElementById("sum-complete-by").textContent = document.getElementById("in-complete-by").value || "-";
            }
        }

        function validateBeforeSubmit() {
            if (!hasCategories) {
                alert("Service Request cannot be created because no Category exists yet.");
                return false;
            }
            return true;
        }

        document.addEventListener("DOMContentLoaded", function () {
            // 1. Format semua nombor telefon (.phone-chunk)
            document.querySelectorAll('.phone-chunk').forEach(function(el) {
                el.textContent = chunkPhoneNumber(el.textContent);
            });

            // 2. Loading spinner bila borang dihantar
            const wizardForm = document.getElementById('srWizardForm');
            if (wizardForm) {
                wizardForm.addEventListener('submit', function() {
                    const submitBtn = document.getElementById('srSubmitBtn');
                    if (submitBtn && !submitBtn.disabled) {
                        submitBtn.disabled = true;
                        submitBtn.innerHTML = '<span class="btn-spinner"></span> SUBMITTING...';
                    }
                });
            }

            // 3. Simpan semua option akaun asal sebelum ditapis
            const cpSelect = document.getElementById("in-cp");
            if (cpSelect) {
                Array.from(cpSelect.options).forEach(opt => {
                    if (opt.value) {
                        allAccountOptions.push({
                            value: opt.value,
                            company: opt.getAttribute("data-company") || "",
                            packageName: opt.getAttribute("data-package") || "",
                            account: opt.getAttribute("data-account") || "",
                            text: opt.textContent.trim()
                        });
                    }
                });

                const compSelect = document.getElementById("in-company-name");
                if (compSelect && compSelect.value) {
                    filterAccountsByCompany(true);
                }
            }

            // 4. Tapis staff mengikut level yang sedang dipilih
            const checkedLvl = document.querySelector('input[name="assignLevel"]:checked');
            filterStaffByLevel(checkedLvl ? checkedLvl.value : 1);
        });
    </script>

</body>
</html>