<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.lang.reflect.Method, java.util.*" %>
<%!
    private String escHtml(String text) {
        if (text == null) return "";
        return text.replace("&", "&amp;")
                   .replace("<", "&lt;")
                   .replace(">", "&gt;")
                   .replace("\"", "&quot;")
                   .replace("'", "&#x27;");
    }

    private String formatDate(String rawDate) {
        if (rawDate == null || rawDate.trim().isEmpty()) return "-";
        String iso = rawDate.length() >= 10 ? rawDate.substring(0, 10) : rawDate;
        if (iso.contains("-")) {
            String[] p = iso.split("-");
            if (p.length == 3) return p[2] + "/" + p[1] + "/" + p[0];
        }
        return iso;
    }

    private String safeVal(String[] arr, int idx, String fallback) {
        if (arr != null && idx >= 0 && idx < arr.length && arr[idx] != null && !arr[idx].trim().isEmpty()) {
            return arr[idx].trim();
        }
        return fallback;
    }

    private String safeSessionStr(HttpSession sess, String... keys) {
        if (sess == null) return "";
        for (String key : keys) {
            Object val = sess.getAttribute(key);
            if (val != null && !val.toString().trim().isEmpty()) {
                return val.toString().trim();
            }
        }
        return "";
    }

    private boolean isAssignedToStaff(String assignedVal, List<String> staffIdentifiers) {
        if (assignedVal == null || assignedVal.trim().isEmpty() || "-".equals(assignedVal.trim())) {
            return false;
        }
        String cleanAssigned = assignedVal.trim().toLowerCase();

        for (String id : staffIdentifiers) {
            if (id == null || id.trim().isEmpty()) continue;
            String cleanId = id.trim().toLowerCase();
            if (cleanAssigned.equals(cleanId)) return true;
            if (cleanId.length() >= 3 && (cleanAssigned.contains(cleanId) || cleanId.contains(cleanAssigned))) {
                return true;
            }
        }
        return false;
    }

    private String getProp(Object obj, String... methodNames) {
        if (obj == null) return "";
        for (String name : methodNames) {
            try {
                Method m = obj.getClass().getMethod(name);
                Object res = m.invoke(obj);
                if (res != null && !res.toString().trim().isEmpty()) {
                    return res.toString().trim();
                }
            } catch (Exception ignore) { }
        }
        return "";
    }
%>
<%
    request.setCharacterEncoding("UTF-8");

    String loggedStaff = safeSessionStr(session, "username", "staffName", "fullName", "name");
    if (loggedStaff.isEmpty()) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    List<String> staffIdentifiers = new ArrayList<>();
    for (String key : new String[]{"username", "userID", "userId", "staffId", "staffID", "staffName", "fullName", "name"}) {
        Object val = session.getAttribute(key);
        if (val != null) {
            String s = val.toString().trim();
            if (!s.isEmpty() && !staffIdentifiers.contains(s)) {
                staffIdentifiers.add(s);
            }
        }
    }

    Object sr = request.getAttribute("serviceRequest");
    if (sr == null) sr = request.getAttribute("sr");
    if (sr == null) sr = request.getAttribute("selectedSR");

    String reqId = "-", dateRequested = "-", reqTitle = "-", assignedStaff = "-";
    String reqType = "NEW REQUEST", reqStatus = "PENDING", companyName = "-";
    String initialRemark = "-", dueDate = "-", proofFile = "", prevReqId = "";
    String followUpCount = "", followUpReason = "", completionRemark = "";
    boolean isMyTask = false, isPending = false, isInProcess = false, isFollowUp = false, isCompleted = false;
    String badgeClass = "status-pending";
    String badgeStyle = "font-size: 12px !important; padding: 6px 16px;";
    String toastMessage = request.getParameter("msg");
    if (toastMessage == null || toastMessage.trim().isEmpty()) {
        toastMessage = (String) request.getAttribute("toastMsg");
    }

    if (sr != null) {
        if (sr instanceof String[]) {
            String[] arr     = (String[]) sr;
            reqId            = safeVal(arr, 0, "-");
            dateRequested    = safeVal(arr, 1, "-");
            reqTitle         = safeVal(arr, 3, "-");
            assignedStaff    = safeVal(arr, 4, "-");
            reqType          = safeVal(arr, 5, "NEW REQUEST");
            reqStatus        = safeVal(arr, 6, "PENDING");
            companyName      = safeVal(arr, 7, "-");
            initialRemark    = safeVal(arr, 8, "-");
            dueDate          = safeVal(arr, 9, dateRequested);
            proofFile        = safeVal(arr, 10, "");
            completionRemark = safeVal(arr, 11, "");
            prevReqId        = safeVal(arr, 17, "");
            followUpCount    = safeVal(arr, 18, "");
            followUpReason   = safeVal(arr, 19, "");
        } else {
            reqId            = getProp(sr, "getRequestID", "getRequestId", "getSrId", "getId");
            if (reqId.isEmpty()) reqId = "-";

            String rawDate   = getProp(sr, "getAssignedDate", "getRequestDate", "getDateRequested", "getCreatedDate");
            dateRequested    = rawDate.isEmpty() ? "-" : formatDate(rawDate);

            reqTitle         = getProp(sr, "getRequestTitle", "getTitle", "getSubject");
            if (reqTitle.isEmpty()) reqTitle = "-";

            assignedStaff    = getProp(sr, "getAssignedTo", "getAssignedStaff", "getStaffName", "getStaffID");
            if (assignedStaff.isEmpty()) assignedStaff = "-";

            reqType          = getProp(sr, "getRequestType", "getType");
            if (reqType.isEmpty()) reqType = "NEW REQUEST";

            reqStatus        = getProp(sr, "getAssignStatus", "getRequestStatus", "getStatus");
            if (reqStatus.isEmpty()) reqStatus = "PENDING";

            companyName      = getProp(sr, "getCompName", "getCompanyName");
            if (companyName.isEmpty()) companyName = "-";

            initialRemark    = getProp(sr, "getRequestRemark", "getRemark", "getDescription");
            if (initialRemark.isEmpty()) initialRemark = "-";

            String rawDue    = getProp(sr, "getPreferredCompletionDate", "getDueDate", "getTargetDate");
            dueDate          = rawDue.isEmpty() ? dateRequested : formatDate(rawDue);

            proofFile        = getProp(sr, "getRequestEvidence", "getCompletionEvidence", "getProofFile", "getEvidence");
            prevReqId        = getProp(sr, "getPreviousRequestID", "getPrevRequestId", "getParentRequestId");
            followUpCount    = getProp(sr, "getFollowUpCount");
            followUpReason   = getProp(sr, "getFollowUpReason", "getReason");
            completionRemark = getProp(sr, "getCompletionRemark", "getStaffRemark");
        }

        String modeParam = request.getParameter("mode");
        boolean forceRead = "readonly".equalsIgnoreCase(modeParam);
        isMyTask    = !forceRead && isAssignedToStaff(assignedStaff, staffIdentifiers);
        isPending   = "PENDING".equalsIgnoreCase(reqStatus);
        isInProcess = "IN PROCESS".equalsIgnoreCase(reqStatus);
        isFollowUp  = reqStatus.toUpperCase().contains("FOLLOW") || reqType.toUpperCase().contains("FOLLOW");
        isCompleted = "COMPLETED".equalsIgnoreCase(reqStatus);

        if (isInProcess) {
            badgeClass = "status-process";
        } else if (isCompleted) {
            badgeClass = "status-completed";
        } else if (isFollowUp) {
            badgeClass = "status-followup";
            badgeStyle += " background-color: #FEE2E2; color: #B91C1C; border: 1.5px solid #EF4444;";
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Service Request Details (Staff) - Alpine Software Solutions</title>
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/css/companyPackage.css">
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/css/serviceRequest.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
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
    </style>
</head>
<body>

    <jsp:include page="/includes/sidebar.jsp">
        <jsp:param name="activeMenu" value="service" />
    </jsp:include>

    <main class="main-content">
        <div class="title-header">
            <a href="${pageContext.request.contextPath}/ServiceRequestServlet" class="btn-back-square" title="Back to Service Request">
                <i class="fa-solid fa-chevron-left"></i>
            </a>
            <h1 class="page-title">SERVICE REQUEST DETAILS</h1>
        </div>

        <% if (sr == null) { %>
            <div class="detail-card" style="text-align: center; padding: 40px 24px;">
                <i class="fa-solid fa-circle-exclamation" style="font-size: 36px; color: #B91C1C; margin-bottom: 12px;"></i>
                <h2 style="color: #B91C1C; margin-bottom: 8px;">Service Request Not Found</h2>
                <p style="color: #4B5589; font-size: 13.5px; margin-bottom: 20px;">
                    Unable to load details for this service request. Please go back and try again.
                </p>
                <a href="${pageContext.request.contextPath}/ServiceRequestServlet" class="btn-navy" style="text-decoration: none; display: inline-block;">
                    <i class="fa-solid fa-chevron-left"></i> BACK TO LIST
                </a>
            </div>
        <% } else { %>

            <% if (toastMessage != null && !toastMessage.trim().isEmpty()) { %>
                <div class="toast-banner">
                    <i class="fa-solid fa-circle-check"></i>
                    <span><%= escHtml(toastMessage) %></span>
                </div>
            <% } %>

            <div class="detail-card">
                <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:18px; flex-wrap:wrap; gap:10px;">
                    <h2 style="margin-bottom:0;"><%= escHtml(reqTitle) %> (<%= escHtml(reqId) %>)</h2>
                    <span class="sr-status <%= badgeClass %>" style="<%= badgeStyle %>"><%= escHtml(reqStatus) %></span>
                </div>

                <h4>SERVICE INFORMATION</h4>
                <p><strong>Company:</strong> <%= escHtml(companyName) %></p>
                <p><strong>Request Type:</strong> <%= escHtml(reqType) %></p>

                <% if (!prevReqId.isEmpty() || isFollowUp) { %>
                    <p><strong>Previous Request ID:</strong> <%= prevReqId.isEmpty() ? "-" : escHtml(prevReqId) %> <%= !followUpCount.isEmpty() ? "(Follow-Up #" + escHtml(followUpCount) + ")" : "" %></p>
                <% } %>

                <p><strong>Date Requested:</strong> <%= escHtml(dateRequested) %></p>
                <p><strong>Due Date:</strong> <%= escHtml(dueDate) %></p>
                <p><strong>Assigned Staff:</strong> <%= escHtml(assignedStaff) %></p>
                <p><strong>Initial Request Remark:</strong> <%= escHtml(initialRemark) %></p>

                <% if (!followUpReason.isEmpty()) { %>
                    <div style="background-color: #FEF2F2; border-left: 4px solid #DC2626; padding: 10px 14px; border-radius: 10px; margin-top: 10px; font-size: 13px; color: #7F1D1D;">
                        <strong>Follow-Up Reason:</strong> <%= escHtml(followUpReason) %>
                    </div>
                <% } %>

                <hr style="border:0; border-top:1px solid #A5B4FC; margin:20px 0;">

                <% if (!isMyTask && !isCompleted) { %>
                    <div style="background-color: rgba(255,255,255,0.65); padding: 14px 18px; border-radius: 16px; font-size: 13px; color: #292678; font-weight: 600;">
                        <i class="fa-solid fa-lock"></i> Read-Only Mode: This task belongs to <strong><%= escHtml(assignedStaff) %></strong>. You can only view details.
                    </div>

                <% } else if (isPending) { %>
                    <h4>TASK ACTION REQUIRED</h4>
                    <p style="font-size: 13px; color: #292678; margin-bottom: 16px;">
                        Click <strong>Accept Task</strong> to start working on this request. The status will automatically update to <strong>IN PROCESS</strong> and unlock the task update form.
                    </p>
                    <form action="${pageContext.request.contextPath}/ServiceRequestServlet" method="post" style="text-align: right;">
                        <input type="hidden" name="action" value="acceptTask">
                        <input type="hidden" name="requestID" value="<%= escHtml(reqId) %>">
                        <input type="hidden" name="srId" value="<%= escHtml(reqId) %>">
                        <button type="submit" class="btn-navy" style="background-color: #15803D;">
                            <i class="fa-solid fa-check"></i> ACCEPT TASK
                        </button>
                    </form>

                <% } else if (isInProcess || isFollowUp) { %>
                    <h4><%= isFollowUp ? "UPDATE FOLLOW-UP TASK & UPLOAD PROOF" : "UPDATE TASK & UPLOAD PROOF" %></h4>
                    <p style="font-size: 12.5px; color: #4B5589; margin-bottom: 16px;">
                        Fill in your completion remark and attach one or more proof files (screenshots, photos, PDF, or signed documents). Submitting this form will automatically update the request status to <strong>COMPLETED</strong>.
                    </p>

                    <form action="${pageContext.request.contextPath}/ServiceRequestServlet" method="post" enctype="multipart/form-data" onsubmit="return validateAndSyncProof()">
                        <input type="hidden" name="action" value="completeTask">
                        <input type="hidden" name="status" value="COMPLETED">
                        <input type="hidden" name="requestID" value="<%= escHtml(reqId) %>">
                        <input type="hidden" name="srId" value="<%= escHtml(reqId) %>">
                        <input type="hidden" name="proofFileName" id="hiddenProofName" value="">

                        <div class="sr-two-col" style="margin-bottom: 18px;">
                            <div class="sr-field" style="margin-bottom: 0;">
                                <label><strong><%= isFollowUp ? "Follow-Up Completion Remark *" : "Completion Remark *" %></strong></label>
                                <textarea name="completionRemark" id="completionRemarkInput" class="sr-textarea" placeholder="<%= isFollowUp ? "Describe the follow-up troubleshooting, configuration, or resolution..." : "Describe the work completed, configuration details, or resolution..." %>" required></textarea>
                            </div>

                            <div class="sr-field" style="margin-bottom: 0;">
                                <label><strong>Proof Picture / Document *</strong></label>
                                <label for="proofFileInput" class="sr-upload-box">
                                    <i class="fa-solid fa-cloud-arrow-up"></i>
                                    <span class="sr-upload-title" id="proofLabelText">Upload Proof Images or Files</span>
                                    <span class="sr-upload-hint">Click to add multiple JPG, PNG, PDF or signed sheets</span>
                                </label>
                                <input type="file"
                                       id="proofFileInput"
                                       name="completionEvidenceFiles"
                                       accept="image/*,.pdf,.doc,.docx,.xls,.xlsx,.txt"
                                       multiple
                                       style="display: none;"
                                       onchange="handleProofFiles(this)">
                                <div id="proof-preview-list" class="evidence-preview-wrap"></div>
                            </div>
                        </div>

                        <div style="text-align: right;">
                            <button type="submit" class="btn-navy">
                                <i class="fa-solid fa-circle-check"></i> SUBMIT UPDATE &amp; COMPLETE
                            </button>
                        </div>
                    </form>

                <% } else if (isCompleted) { %>
                    <div class="summary-section-heading">4. COMPLETION SUMMARY &amp; PROOF</div>

                    <div class="summary-grid-2col">
                        <div>
                            <span class="summary-field-label">Staff Completion Remark</span>
                            <div class="summary-remark-box">
                                <%= completionRemark.isEmpty() ? "Task completed as requested." : escHtml(completionRemark) %>
                            </div>
                        </div>

                        <div>
                            <span class="summary-field-label">Uploaded Proof</span>
                            <% if (proofFile.isEmpty()) { %>
                                <div class="summary-proof-pill">
                                    <i class="fa-solid fa-file-circle-check" style="font-size: 16px;"></i>
                                    <span>No proof attached</span>
                                </div>
                            <% } else { %>
                                <div class="evidence-preview-wrap" style="margin-top: 0;">
                                    <%
                                        String[] proofItems = proofFile.split(",");
                                        for (String pf : proofItems) {
                                            String fName = pf.trim();
                                            if (fName.isEmpty()) continue;
                                            String lower = fName.toLowerCase();
                                            String iconCls = "ev-icon-doc";
                                            String iconName = "fa-solid fa-file-lines";
                                            if (lower.endsWith(".pdf")) {
                                                iconCls = "ev-icon-pdf";
                                                iconName = "fa-solid fa-file-pdf";
                                            } else if (lower.matches(".*\\.(jpg|jpeg|png|gif|webp|bmp)$")) {
                                                iconCls = "ev-icon-img";
                                                iconName = "fa-solid fa-file-image";
                                            }
                                    %>
                                    <div class="evidence-file-row">
                                        <div class="ev-file-left">
                                            <div class="ev-file-icon <%= iconCls %>">
                                                <i class="<%= iconName %>"></i>
                                            </div>
                                            <div class="ev-file-info">
                                                <span class="ev-file-name" title="<%= escHtml(fName) %>"><%= escHtml(fName) %></span>
                                            </div>
                                        </div>
                                    </div>
                                    <% } %>
                                </div>
                            <% } %>
                        </div>
                    </div>
                <% } %>
            </div>

        <% } %>
    </main>

    <script>
        let selectedProofFiles = [];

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

        function handleProofFiles(input) {
            if (!input || !input.files || input.files.length === 0) return;

            Array.from(input.files).forEach(file => {
                const exists = selectedProofFiles.some(
                    f => f.name === file.name && f.size === file.size
                );
                if (!exists) {
                    selectedProofFiles.push(file);
                }
            });

            syncProofInputAndUI();
        }

        function removeProofFile(index) {
            selectedProofFiles.splice(index, 1);
            syncProofInputAndUI();
        }

        function syncProofInputAndUI() {
            const input       = document.getElementById("proofFileInput");
            const label       = document.getElementById("proofLabelText");
            const hiddenInput = document.getElementById("hiddenProofName");
            const previewList = document.getElementById("proof-preview-list");

            if (input) {
                const dt = new DataTransfer();
                selectedProofFiles.forEach(file => dt.items.add(file));
                input.files = dt.files;
            }

            if (selectedProofFiles.length === 0) {
                if (label) {
                    label.textContent = "Upload Proof Images or Files";
                    label.style.color = "#111111";
                }
                if (hiddenInput) hiddenInput.value = "";
                if (previewList) previewList.innerHTML = "";
                return;
            }

            const names = selectedProofFiles.map(f => f.name);
            const joined = names.join(", ");

            if (label) {
                label.textContent = names.length === 1
                    ? "1 file attached"
                    : names.length + " files attached";
                label.style.color = "#15803D";
            }
            if (hiddenInput) hiddenInput.value = joined;

            if (previewList) {
                previewList.innerHTML = "";
                selectedProofFiles.forEach((file, idx) => {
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
                        '<button type="button" class="ev-remove-btn" onclick="removeProofFile(' + idx + ')" title="Remove file">' +
                            '<i class="fa-solid fa-xmark"></i>' +
                        '</button>';
                    previewList.appendChild(row);
                });
            }
        }

        function validateAndSyncProof() {
            const remark = document.getElementById("completionRemarkInput").value.trim();
            const hiddenInput = document.getElementById("hiddenProofName");

            if (!remark) {
                alert("Please enter your Completion Remark before submitting.");
                document.getElementById("completionRemarkInput").focus();
                return false;
            }

            if (selectedProofFiles.length === 0 || !hiddenInput.value) {
                alert("Please upload at least one proof image or document before completing this task.");
                return false;
            }
            return true;
        }
    </script>

</body>
</html>