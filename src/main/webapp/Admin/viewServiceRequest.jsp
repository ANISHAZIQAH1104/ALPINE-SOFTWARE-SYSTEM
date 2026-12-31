<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*, model.ServiceRequest, model.NewRequest, model.FollowUpRequest, model.User" %>
<%!
    private String escHtml(String text) {
        if (text == null) return "";
        return text.replace("&", "&amp;")
                   .replace("<", "&lt;")
                   .replace(">", "&gt;")
                   .replace("\"", "&quot;")
                   .replace("'", "&#x27;");
    }

    private String formatDisplayDate(String rawDate) {
        if (rawDate == null || rawDate.trim().isEmpty()) return "-";
        String iso = rawDate.length() >= 10 ? rawDate.substring(0, 10) : rawDate;
        if (iso.contains("-")) {
            String[] p = iso.split("-");
            if (p.length == 3) return p[2] + "/" + p[1] + "/" + p[0];
        }
        return iso;
    }

    private String toIsoDate(String rawDate) {
        if (rawDate == null || rawDate.trim().isEmpty()) return "";
        String clean = rawDate.trim();
        return clean.length() >= 10 ? clean.substring(0, 10) : clean;
    }

    private String getFileIcon(String fileName) {
        if (fileName == null) return "fa-paperclip";
        String lower = fileName.trim().toLowerCase();
        if (lower.endsWith(".pdf")) return "fa-file-pdf";
        if (lower.endsWith(".jpg") || lower.endsWith(".jpeg") || lower.endsWith(".png") || lower.endsWith(".gif") || lower.endsWith(".webp")) return "fa-file-image";
        if (lower.endsWith(".doc") || lower.endsWith(".docx")) return "fa-file-word";
        if (lower.endsWith(".xls") || lower.endsWith(".xlsx")) return "fa-file-excel";
        return "fa-paperclip";
    }
%>
<%
    String loggedUser = (String) session.getAttribute("username");
    if (loggedUser == null || loggedUser.trim().isEmpty()) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    ServiceRequest sr = (ServiceRequest) request.getAttribute("serviceRequest");
    if (sr == null) {
        String idParam = request.getParameter("id");
        if (idParam != null && !idParam.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/ServiceRequestServlet?action=view&id=" + escHtml(idParam));
        } else {
            response.sendRedirect(request.getContextPath() + "/ServiceRequestServlet");
        }
        return;
    }

    @SuppressWarnings("unchecked")
    List<User> staffList = (List<User>) request.getAttribute("staffList");

    String reqId            = sr.getRequestID() != null ? sr.getRequestID() : "";
    String displayId        = reqId;
    String title            = sr.getRequestTitle() != null ? sr.getRequestTitle() : "-";
    String category         = sr.getCategoryName() != null ? sr.getCategoryName() : ("Category #" + sr.getCategoryID());
    String companyName      = sr.getCompName() != null ? sr.getCompName() : ("Company Package #" + sr.getCompanyPackageID());
    String assignPerson     = sr.getAssignedTo() != null ? sr.getAssignedTo() : "-";
    String requestType      = sr.getRequestType() != null ? sr.getRequestType().toUpperCase() : "NEW REQUEST";
    String status           = sr.getAssignStatus() != null ? sr.getAssignStatus().toUpperCase() : "PENDING";
    String assignedDate     = formatDisplayDate(sr.getAssignedDate());
    String completeDate     = formatDisplayDate(sr.getCompleteDate());
    String requestRemark    = sr.getRequestRemark() != null && !sr.getRequestRemark().trim().isEmpty() ? sr.getRequestRemark() : "-";
    String rawReqEvidence   = sr.getRequestEvidence() != null ? sr.getRequestEvidence().trim() : "";
    String proofFile        = sr.getCompletionEvidence() != null ? sr.getCompletionEvidence().trim() : "";

    // Medan khusus sub-entiti (NewRequest / FollowUpRequest)
    String priorityLevel    = "Medium";
    String preferredDate    = "-";
    String preferredDateIso = "";
    int followUpCount       = 0;
    String followUpReason   = "";

    if (sr instanceof NewRequest) {
        NewRequest nr = (NewRequest) sr;
        if (nr.getPriorityLevel() != null && !nr.getPriorityLevel().trim().isEmpty()) {
            priorityLevel = nr.getPriorityLevel();
        }
        preferredDate = formatDisplayDate(nr.getPreferredCompletionDate());
        preferredDateIso = toIsoDate(nr.getPreferredCompletionDate());
    } else if (sr instanceof FollowUpRequest) {
        FollowUpRequest fur = (FollowUpRequest) sr;
        followUpCount  = fur.getFollowUpCount();
        followUpReason = fur.getFollowUpReason() != null ? fur.getFollowUpReason() : "";
    }

    boolean isCompleted = "COMPLETED".equalsIgnoreCase(status);
    boolean isFollowUp  = status.contains("FOLLOW") || requestType.contains("FOLLOW");

    String priorityBg    = "#FEF3C7";
    String priorityColor = "#B45309";
    if ("High".equalsIgnoreCase(priorityLevel)) {
        priorityBg    = "#FEE2E2";
        priorityColor = "#B91C1C";
    } else if ("Low".equalsIgnoreCase(priorityLevel)) {
        priorityBg    = "#DCFCE7";
        priorityColor = "#15803D";
    }

    // Pecahkan nama fail jika lebih daripada 1 (diasingkan dengan koma)
    String[] reqEvFiles = rawReqEvidence.isEmpty() ? new String[0] : rawReqEvidence.split("\\s*,\\s*");
    String[] proofFiles = proofFile.isEmpty() ? new String[0] : proofFile.split("\\s*,\\s*");

    String followUpUrl = request.getContextPath() + "/ServiceRequestServlet?action=newForm&mode=followup&prevId=" + escHtml(reqId);
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Service Request Details - Alpine Software Solutions</title>
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/css/companyPackage.css">
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/css/serviceRequest.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        .file-chip-wrap {
            display: flex;
            flex-wrap: wrap;
            gap: 8px;
            margin-top: 4px;
        }
        .btn-edit-inline {
            background-color: #EEF2FF;
            color: #292678;
            border: 1.5px solid #292678;
            padding: 8px 18px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 700;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 7px;
            transition: 0.18s ease;
        }
        .btn-edit-inline:hover {
            background-color: #292678;
            color: #FFFFFF;
        }
        .upload-multi-box {
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            gap: 4px;
            background-color: #FFFFFF;
            border: 1.5px dashed #292678;
            border-radius: 14px;
            padding: 14px 16px;
            cursor: pointer;
            text-align: center;
            transition: 0.18s ease;
        }
        .upload-multi-box:hover {
            background-color: #EEF2FF;
        }
        .upload-multi-box i {
            font-size: 20px;
            color: #292678;
        }
    </style>
</head>
<body>

    <jsp:include page="/includes/sidebar.jsp">
        <jsp:param name="activeMenu" value="service" />
    </jsp:include>

    <main class="main-content">

        <div class="title-header" style="margin-bottom: 18px; display: flex; align-items: flex-start; gap: 14px;">
            <a href="${pageContext.request.contextPath}/ServiceRequestServlet" class="btn-back-square" title="Back to Service Request" style="margin-top: 4px;">
                <i class="fa-solid fa-chevron-left"></i>
            </a>
            <div>
                <h1 class="page-title" style="margin-bottom: 2px;">SERVICE REQUEST DETAILS</h1>
                <p style="margin: 0; font-size: 13.5px; font-weight: 500; color: #5A6599;">
                    Request ID: <%= escHtml(displayId) %> &bull; <%= escHtml(requestType) %>
                </p>
            </div>
        </div>

        <div class="sr-wizard-card wide-confirm" style="min-height: auto;">
            <div>
                <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 22px; padding-bottom: 16px; border-bottom: 1.5px solid rgba(41, 38, 120, 0.15); flex-wrap: wrap; gap: 14px;">
                    <div>
                        <h3 style="margin-bottom: 4px; font-size: 17px; font-weight: 700; color: #000000;"><%= escHtml(title) %></h3>
                        <span style="font-size: 13px; color: #4B5589; font-weight: 500;">Client: <strong style="color: #292678;"><%= escHtml(companyName) %></strong></span>
                    </div>

                    <div style="display: flex; gap: 10px; flex-wrap: wrap; align-items: center;">
                        <% if (!isCompleted) { %>
                            <button type="button" id="toggleEditBtn" class="btn-edit-inline" onclick="toggleEditDetails()">
                                <i class="fa-solid fa-pen-to-square"></i> EDIT DETAILS
                            </button>
                        <% } %>

                        <% if (isFollowUp || isCompleted) { %>
                            <a href="<%= followUpUrl %>"
                               style="background-color: #DC2626; color: #FFFFFF; text-decoration: none; padding: 10px 24px; border-radius: 22px; font-size: 12.5px; font-weight: 700; letter-spacing: 0.5px; display: inline-flex; align-items: center; gap: 8px; box-shadow: 0 4px 12px rgba(220, 38, 38, 0.28); transition: 0.2s ease; text-transform: uppercase;"
                               onmouseover="this.style.backgroundColor='#B91C1C'; this.style.transform='translateY(-1px)';"
                               onmouseout="this.style.backgroundColor='#DC2626'; this.style.transform='translateY(0)';">
                                <i class="fa-solid fa-rotate-right"></i> FOLLOW UP REQUEST
                            </a>
                        <% } %>
                    </div>
                </div>

                <!-- ==================== MOD PAPARAN BIASA ==================== -->
                <div class="sr-confirm-grid" id="viewDetailsGrid">
                    <!-- 1. COMPANY DETAILS -->
                    <div>
                        <div class="detail-section-title">1. Company Details</div>

                        <div class="sr-summary-item">
                            <span class="sr-summary-label">Company Name</span>
                            <div class="sr-summary-value"><%= escHtml(companyName) %></div>
                        </div>

                        <div class="sr-summary-item">
                            <span class="sr-summary-label">Company Package ID</span>
                            <div class="sr-summary-value"><%= escHtml(sr.getCompanyPackageID()) %></div>
                        </div>
                    </div>

                    <!-- 2. REQUEST DETAILS -->
                    <div>
                        <div class="detail-section-title">2. Request Details</div>

                        <div class="sr-summary-item">
                            <span class="sr-summary-label">Request Type</span>
                            <div class="sr-summary-value"><%= escHtml(requestType) %></div>
                        </div>

                        <% if (followUpCount > 0) { %>
                        <div class="sr-summary-item">
                            <span class="sr-summary-label">Follow-up Count</span>
                            <div class="sr-summary-value">Follow-up #<%= followUpCount %></div>
                        </div>
                        <% } %>

                        <div class="sr-summary-item">
                            <span class="sr-summary-label">Category</span>
                            <div class="sr-summary-value"><%= escHtml(category) %></div>
                        </div>

                        <div class="sr-summary-item">
                            <span class="sr-summary-label">Request Remark</span>
                            <div class="sr-summary-value sr-summary-remark"><%= escHtml(requestRemark) %></div>
                        </div>

                        <% if (!followUpReason.isEmpty()) { %>
                        <div class="sr-summary-item">
                            <span class="sr-summary-label">Follow-up Reason</span>
                            <div class="sr-summary-value sr-summary-remark"><%= escHtml(followUpReason) %></div>
                        </div>
                        <% } %>

                        <div class="sr-summary-item">
                            <span class="sr-summary-label">Request Evidence</span>
                            <div class="file-chip-wrap">
                                <% if (reqEvFiles.length == 0) { %>
                                    <span class="file-chip"><i class="fa-solid fa-paperclip"></i> No file attached</span>
                                <% } else {
                                    for (String fName : reqEvFiles) {
                                        if (fName.trim().isEmpty()) continue;
                                %>
                                    <span class="file-chip">
                                        <i class="fa-solid <%= getFileIcon(fName) %>"></i> <%= escHtml(fName.trim()) %>
                                    </span>
                                <%  }
                                } %>
                            </div>
                        </div>
                    </div>

                    <!-- 3. ASSIGNMENT DETAILS -->
                    <div>
                        <div class="detail-section-title">3. Assignment Details</div>

                        <div class="sr-summary-item">
                            <span class="sr-summary-label">Assign Person</span>
                            <div class="sr-summary-value"><%= escHtml(assignPerson) %></div>
                        </div>

                        <div class="sr-summary-item">
                            <span class="sr-summary-label">Assigned Date</span>
                            <div class="sr-summary-value"><%= escHtml(assignedDate) %></div>
                        </div>

                        <div class="sr-summary-item">
                            <span class="sr-summary-label">Assign Level</span>
                            <div class="sr-summary-value">Level <%= sr.getAssignLevel() %></div>
                        </div>

                        <% if (sr instanceof NewRequest) { %>
                        <div class="sr-summary-item">
                            <span class="sr-summary-label">Priority Level</span>
                            <div class="sr-summary-value" style="background-color: <%= priorityBg %>; color: <%= priorityColor %>; text-align: center; width: 120px; justify-content: center;">
                                <%= escHtml(priorityLevel.toUpperCase()) %>
                            </div>
                        </div>

                        <div class="sr-summary-item">
                            <span class="sr-summary-label">Preferred Completion Date</span>
                            <div class="sr-summary-value"><%= escHtml(preferredDate) %></div>
                        </div>
                        <% } %>
                    </div>
                </div>

                <hr style="border: 0; border-top: 1.5px solid rgba(41, 38, 120, 0.15); margin: 24px 0;">

                <% if (isCompleted) { %>
                    <div class="detail-section-title">4. Completion Summary &amp; Proof</div>
                    <div class="sr-two-col">
                        <div class="sr-summary-item">
                            <span class="sr-summary-label">Completed Date</span>
                            <div class="sr-summary-value"><%= escHtml(completeDate) %></div>
                        </div>
                        <div class="sr-summary-item">
                            <span class="sr-summary-label">Uploaded Proof</span>
                            <div class="file-chip-wrap">
                                <% if (proofFiles.length == 0) { %>
                                    <span class="file-chip proof-verified">
                                        <i class="fa-solid fa-file-circle-check"></i> No proof uploaded
                                    </span>
                                <% } else {
                                    for (String pf : proofFiles) {
                                        if (pf.trim().isEmpty()) continue;
                                %>
                                    <span class="file-chip proof-verified">
                                        <i class="fa-solid <%= getFileIcon(pf) %>"></i> <%= escHtml(pf.trim()) %>
                                    </span>
                                <%  }
                                } %>
                            </div>
                        </div>
                    </div>
                <% } else { %>
                    <form action="${pageContext.request.contextPath}/ServiceRequestServlet" method="post" enctype="multipart/form-data">
                        <input type="hidden" name="action" value="updateSR">
                        <input type="hidden" name="requestID" value="<%= escHtml(reqId) %>">
                        <input type="hidden" name="completionEvidence" id="completion-evidence-names" value="<%= escHtml(proofFile) %>">

                        <!-- ==================== MOD EDIT DETAILS (TERSEMBUNYI SEHINGGA KLIK EDIT DETAILS) ==================== -->
                        <div id="editDetailsSection" style="display: none; background-color: #EEF2FF; border: 1.5px solid #C7D2FE; border-radius: 16px; padding: 18px 20px; margin-bottom: 22px;">
                            <div class="detail-section-title" style="margin-bottom: 14px;">Edit Request Details</div>

                            <div class="sr-field">
                                <label>Request Title</label>
                                <input type="text" name="requestTitle" class="sr-pill-input" value="<%= escHtml(title) %>" required>
                            </div>

                            <div class="sr-field">
                                <label>Request Remark</label>
                                <textarea name="requestRemark" class="sr-textarea" style="height: 85px;" required><%= escHtml(sr.getRequestRemark() != null ? sr.getRequestRemark() : "") %></textarea>
                            </div>

                            <% if (sr instanceof FollowUpRequest) { %>
                                <div class="sr-field" style="margin-bottom: 0;">
                                    <label>Follow-up Reason</label>
                                    <textarea name="followUpReason" class="sr-textarea" style="height: 75px;"><%= escHtml(followUpReason) %></textarea>
                                </div>
                            <% } else if (sr instanceof NewRequest) { %>
                                <div class="sr-two-col">
                                    <div class="sr-field" style="margin-bottom: 0;">
                                        <label>Priority Level</label>
                                        <select name="priorityLevel" class="sr-pill-input">
                                            <option value="Low" <%= "Low".equalsIgnoreCase(priorityLevel) ? "selected" : "" %>>Low</option>
                                            <option value="Medium" <%= "Medium".equalsIgnoreCase(priorityLevel) ? "selected" : "" %>>Medium</option>
                                            <option value="High" <%= "High".equalsIgnoreCase(priorityLevel) ? "selected" : "" %>>High</option>
                                        </select>
                                    </div>
                                    <div class="sr-field" style="margin-bottom: 0;">
                                        <label>Preferred Completion Date</label>
                                        <input type="date" name="preferredCompletionDate" class="sr-pill-input sr-date-input" value="<%= escHtml(preferredDateIso) %>">
                                    </div>
                                </div>
                            <% } %>
                        </div>

                        <div class="detail-section-title">4. Admin Assignment &amp; Status Control</div>

                        <div class="sr-two-col" style="align-items: end;">
                            <div class="sr-field" style="margin-bottom: 0;">
                                <label>Re-assign Staff</label>
                                <select name="assignedTo" class="sr-pill-input">
                                    <% if (staffList != null && !staffList.isEmpty()) {
                                        for (User u : staffList) {
                                            String uName = u.getUsername();
                                    %>
                                        <option value="<%= escHtml(uName) %>" <%= uName.equalsIgnoreCase(assignPerson) ? "selected" : "" %>>
                                            <%= escHtml(uName) %>
                                        </option>
                                    <%  }
                                    } else { %>
                                        <option value="<%= escHtml(assignPerson) %>" selected><%= escHtml(assignPerson) %></option>
                                    <% } %>
                                </select>
                            </div>

                            <div class="sr-field" style="margin-bottom: 0;">
                                <label>Update Status</label>
                                <select name="assignStatus" class="sr-pill-input">
                                    <option value="PENDING" <%= "PENDING".equalsIgnoreCase(status) ? "selected" : "" %>>PENDING</option>
                                    <option value="IN PROCESS" <%= "IN PROCESS".equalsIgnoreCase(status) ? "selected" : "" %>>IN PROCESS</option>
                                    <option value="FOLLOW UP" <%= "FOLLOW UP".equalsIgnoreCase(status) ? "selected" : "" %>>FOLLOW UP</option>
                                    <option value="COMPLETED" <%= "COMPLETED".equalsIgnoreCase(status) ? "selected" : "" %>>COMPLETED</option>
                                </select>
                            </div>
                        </div>

                        <!-- MUAT NAIK BANYAK FAIL COMPLETION EVIDENCE (PDF / IMAGE / DOC) -->
                        <div class="sr-field" style="margin-top: 16px; margin-bottom: 0;">
                            <label>Completion Evidence / Proof Files <span style="font-weight: 400; color: #5A6599;">(Optional unless COMPLETED &bull; Multiple PDF, images or documents allowed)</span></label>

                            <% if (proofFiles.length > 0) { %>
                                <div class="file-chip-wrap" style="margin-bottom: 10px;">
                                    <% for (String pf : proofFiles) {
                                        if (pf.trim().isEmpty()) continue;
                                    %>
                                        <span class="file-chip proof-verified">
                                            <i class="fa-solid <%= getFileIcon(pf) %>"></i> <%= escHtml(pf.trim()) %>
                                        </span>
                                    <% } %>
                                </div>
                            <% } %>

                            <label for="completionEvidenceInput" class="upload-multi-box">
                                <i class="fa-solid fa-cloud-arrow-up"></i>
                                <span id="completion-upload-label" style="font-size: 13px; font-weight: 700; color: #1E1B4B;">
                                    Click to upload completion proof files
                                </span>
                                <span style="font-size: 11px; color: #5A6599;">PDF, PNG, JPG, DOC, DOCX, XLS, XLSX</span>
                            </label>
                            <input type="file"
                                   id="completionEvidenceInput"
                                   name="completionEvidenceFiles"
                                   accept=".pdf,image/*,.doc,.docx,.xls,.xlsx,.txt"
                                   multiple
                                   style="display: none;"
                                   onchange="updateCompletionFiles(this)">
                        </div>

                        <div style="text-align: right; margin-top: 18px;">
                            <button type="submit" class="btn-wizard-next">SAVE CHANGES</button>
                        </div>
                    </form>
                <% } %>
            </div>
        </div>

    </main>

    <script>
        function toggleEditDetails() {
            const editBox = document.getElementById("editDetailsSection");
            const btn = document.getElementById("toggleEditBtn");
            if (!editBox || !btn) return;

            const isHidden = (editBox.style.display === "none" || editBox.style.display === "");
            editBox.style.display = isHidden ? "block" : "none";
            btn.innerHTML = isHidden
                ? '<i class="fa-solid fa-xmark"></i> CANCEL EDIT'
                : '<i class="fa-solid fa-pen-to-square"></i> EDIT DETAILS';
        }

        function updateCompletionFiles(input) {
            const labelEl = document.getElementById("completion-upload-label");
            const hiddenEl = document.getElementById("completion-evidence-names");
            if (!input || !input.files || input.files.length === 0) {
                if (labelEl) labelEl.textContent = "Click to upload completion proof files";
                return;
            }
            const names = Array.from(input.files).map(f => f.name);
            const joined = names.join(", ");
            if (labelEl) {
                labelEl.textContent = names.length === 1
                    ? names[0]
                    : names.length + " files selected: " + joined;
            }
            if (hiddenEl) {
                hiddenEl.value = joined;
            }
        }
    </script>

</body>
</html>