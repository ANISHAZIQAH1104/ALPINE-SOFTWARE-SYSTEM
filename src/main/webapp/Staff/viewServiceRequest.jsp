<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*" %>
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
    request.setCharacterEncoding("UTF-8");

    String loggedStaff = (String) session.getAttribute("username");
    if (loggedStaff == null || loggedStaff.trim().isEmpty()) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    String srId = request.getParameter("id");
    if (srId == null || srId.trim().isEmpty()) {
        srId = request.getParameter("srId");
    }
    if (srId == null || srId.trim().isEmpty()) {
        response.sendRedirect(request.getContextPath() + "/Staff/serviceRequest.jsp");
        return;
    }

    @SuppressWarnings("unchecked")
    List<String[]> srList = (List<String[]>) request.getAttribute("serviceRequestList");
    if (srList == null) {
        @SuppressWarnings("unchecked")
        List<String[]> sessionSrList = (List<String[]>) session.getAttribute("serviceRequestList");
        srList = (sessionSrList != null) ? sessionSrList : new ArrayList<>();
    }

    String action = request.getParameter("action");
    String toastMessage = null;

    if ("POST".equalsIgnoreCase(request.getMethod()) && action != null) {
        for (int i = 0; i < srList.size(); i++) {
            String[] item = srList.get(i);
            if (item != null && item.length > 0 && srId.equalsIgnoreCase(item[0])) {
                String[] updated = Arrays.copyOf(item, 20);

                if ("acceptTask".equals(action)) {
                    updated[6] = "IN PROCESS";
                    srList.set(i, updated);
                    session.setAttribute("serviceRequestList", srList);
                    toastMessage = "Task accepted! Status is now IN PROCESS. Please fill in your update and proof below.";

                } else if ("completeTask".equals(action) || "staffUpdateSR".equals(action)) {
                    String newStatus = request.getParameter("status");
                    if (newStatus == null || newStatus.trim().isEmpty()) {
                        newStatus = "COMPLETED";
                    }
                    String remarkVal = request.getParameter("completionRemark");
                    String proofVal  = request.getParameter("proofFileName");

                    updated[6] = newStatus.trim().toUpperCase();
                    if (proofVal != null && !proofVal.trim().isEmpty()) {
                        updated[10] = proofVal.trim();
                    }
                    if (remarkVal != null && !remarkVal.trim().isEmpty()) {
                        updated[11] = remarkVal.trim();
                    }
                    srList.set(i, updated);
                    session.setAttribute("serviceRequestList", srList);
                    toastMessage = "Task updated successfully! Status marked as " + updated[6] + ".";
                }
                break;
            }
        }
    }

    // Cari rekod semasa daripada senarai sebenar
    String[] currentSR = null;
    for (String[] item : srList) {
        if (item != null && item.length > 0 && srId.equalsIgnoreCase(item[0])) {
            currentSR = Arrays.copyOf(item, 20);
            break;
        }
    }

    if (currentSR == null) {
        response.sendRedirect(request.getContextPath() + "/Staff/serviceRequest.jsp");
        return;
    }

    String reqId            = safeVal(currentSR, 0, "-");
    String dateRequested    = safeVal(currentSR, 1, "-");
    String reqTitle         = safeVal(currentSR, 3, "-");
    String assignedStaff    = safeVal(currentSR, 4, "-");
    String reqType          = safeVal(currentSR, 5, "NEW REQUEST");
    String reqStatus        = safeVal(currentSR, 6, "PENDING");
    String companyName      = safeVal(currentSR, 7, "-");
    String initialRemark    = safeVal(currentSR, 8, "-");
    String dueDate          = safeVal(currentSR, 9, dateRequested);
    String proofFile        = safeVal(currentSR, 10, "");
    String completionRemark = safeVal(currentSR, 11, "");
    String prevReqId        = safeVal(currentSR, 17, "");
    String followUpCount    = safeVal(currentSR, 18, "");
    String followUpReason   = safeVal(currentSR, 19, "");

    boolean isMyTask    = assignedStaff.equalsIgnoreCase(loggedStaff);
    boolean isPending   = "PENDING".equalsIgnoreCase(reqStatus);
    boolean isInProcess = "IN PROCESS".equalsIgnoreCase(reqStatus);
    boolean isFollowUp  = "FOLLOW UP".equalsIgnoreCase(reqStatus) || "FOLLOW-UP".equalsIgnoreCase(reqStatus);
    boolean isCompleted = "COMPLETED".equalsIgnoreCase(reqStatus);

    String badgeClass = "status-pending";
    String badgeStyle = "font-size: 12px !important; padding: 6px 16px;";
    if (isInProcess) {
        badgeClass = "status-process";
    } else if (isCompleted) {
        badgeClass = "status-completed";
    } else if (isFollowUp) {
        badgeClass = "status-followup";
        badgeStyle += " background-color: #FEE2E2; color: #B91C1C; border: 1.5px solid #EF4444;";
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
</head>
<body>

    <jsp:include page="/includes/sidebar.jsp">
        <jsp:param name="activeMenu" value="service" />
    </jsp:include>

    <main class="main-content">
        <div class="title-header">
            <a href="${pageContext.request.contextPath}/Staff/serviceRequest.jsp" class="btn-back-square" title="Back to Service Request">
                <i class="fa-solid fa-chevron-left"></i>
            </a>
            <h1 class="page-title">SERVICE REQUEST DETAILS</h1>
        </div>

        <% if (toastMessage != null) { %>
            <div class="toast-banner">
                <i class="fa-solid fa-circle-check"></i>
                <span><%= escHtml(toastMessage) %></span>
            </div>
        <% } %>

        <div class="detail-card">
            <!-- Header Tajuk & Status Semasa -->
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

            <% if (!isMyTask) { %>
                <!-- PAPARAN READ-ONLY JIKA BUKAN TUGASAN STAFF INI -->
                <div style="background-color: rgba(255,255,255,0.65); padding: 14px 18px; border-radius: 16px; font-size: 13px; color: #292678; font-weight: 600;">
                    <i class="fa-solid fa-lock"></i> Read-Only Mode: This task belongs to <strong><%= escHtml(assignedStaff) %></strong>.
                </div>

            <% } else if (isPending) { %>

                <h4>TASK ACTION REQUIRED</h4>
                <p style="font-size: 13px; color: #292678; margin-bottom: 16px;">
                    Click <strong>Accept Task</strong> to start working on this request. The status will automatically update to <strong>IN PROCESS</strong> and unlock the task update form.
                </p>
                <form action="${pageContext.request.contextPath}/Staff/viewServiceRequest.jsp?id=<%= escHtml(reqId) %>" method="post" style="text-align: right;">
                    <input type="hidden" name="action" value="acceptTask">
                    <input type="hidden" name="srId" value="<%= escHtml(reqId) %>">
                    <button type="submit" class="btn-navy" style="background-color: #15803D;">
                        <i class="fa-solid fa-check"></i> ACCEPT TASK
                    </button>
                </form>

            <% } else if (isInProcess || isFollowUp) { %>

                <h4><%= isFollowUp ? "UPDATE FOLLOW-UP TASK & UPLOAD PROOF" : "UPDATE TASK & UPLOAD PROOF" %></h4>
                <p style="font-size: 12.5px; color: #4B5589; margin-bottom: 16px;">
                    Fill in your completion remark and attach proof (screenshot, photo, or signed document). Submitting this form will automatically update the request status to <strong>COMPLETED</strong>.
                </p>

                <form action="${pageContext.request.contextPath}/Staff/viewServiceRequest.jsp?id=<%= escHtml(reqId) %>" method="post" onsubmit="return validateAndSyncProof()">
                    <input type="hidden" name="action" value="completeTask">
                    <input type="hidden" name="status" value="COMPLETED">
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
                                <span class="sr-upload-title" id="proofLabelText">Upload Proof Image or File</span>
                                <span class="sr-upload-hint">JPG, PNG, PDF or signed service sheet</span>
                            </label>
                            <input type="file" id="proofFileInput" accept="image/*,.pdf,.doc,.docx" style="display: none;" onchange="updateProofLabel(this)">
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
                        <div class="summary-proof-pill">
                            <i class="fa-solid fa-file-circle-check" style="font-size: 16px;"></i>
                            <span><%= proofFile.isEmpty() ? "No proof attached" : escHtml(proofFile) %></span>
                        </div>
                    </div>
                </div>
            <% } %>
        </div>
    </main>

    <script>
        function updateProofLabel(input) {
            const label = document.getElementById("proofLabelText");
            const hiddenInput = document.getElementById("hiddenProofName");
            if (input.files && input.files.length > 0) {
                label.textContent = input.files[0].name;
                label.style.color = "#15803D";
                hiddenInput.value = input.files[0].name;
            } else {
                label.textContent = "Upload Proof Image or File";
                label.style.color = "#111111";
                hiddenInput.value = "";
            }
        }

        function validateAndSyncProof() {
            const remark = document.getElementById("completionRemarkInput").value.trim();
            const input  = document.getElementById("proofFileInput");
            const hiddenInput = document.getElementById("hiddenProofName");

            if (!remark) {
                alert("Please enter your Completion Remark before submitting.");
                document.getElementById("completionRemarkInput").focus();
                return false;
            }

            if (input && input.files && input.files.length > 0) {
                hiddenInput.value = input.files[0].name;
            } else if (!hiddenInput.value) {
                alert("Please upload a proof image or document before completing this task.");
                return false;
            }
            return true;
        }
    </script>

</body>
</html>