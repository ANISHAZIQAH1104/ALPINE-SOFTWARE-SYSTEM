<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List, model.Company, model.Package" %>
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
    List<model.Package> packageList = (List<model.Package>) request.getAttribute("packageList");
    if (packageList == null) {
        String qs = request.getQueryString();
        response.sendRedirect(request.getContextPath() + "/CompanyServlet?action=addForm" + (qs != null ? "&" + qs : ""));
        return;
    }

    Company existingCompany = (Company) request.getAttribute("company");
    String compIdParam = request.getParameter("companyId");
    if (compIdParam == null) compIdParam = request.getParameter("compID");

    boolean isAddPackageOnly = (existingCompany != null) || (compIdParam != null && !compIdParam.trim().isEmpty());
    String compID = (existingCompany != null && existingCompany.getCompID() != null)
            ? existingCompany.getCompID()
            : (compIdParam != null ? compIdParam.trim() : "");

    String preName    = (existingCompany != null && existingCompany.getCompName() != null) ? existingCompany.getCompName() : "";
    String prePhone   = (existingCompany != null && existingCompany.getCompNoPhone() != null) ? existingCompany.getCompNoPhone() : "";
    String preAddress = (existingCompany != null && existingCompany.getCompAddress() != null) ? existingCompany.getCompAddress() : "";
    String preContact = (existingCompany != null && existingCompany.getContactPerson() != null) ? existingCompany.getContactPerson() : "";
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title><%= isAddPackageOnly ? "Add Package" : "Add Company & Package" %> - Alpine Software Solutions</title>
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/css/companyPackage.css?v=5">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        /* HCI Styling — Kekal statik tanpa animasi hover */
        .btn-navy:hover, .btn-back:hover, .btn-back-square:hover, .form-card:hover {
            transform: none !important;
            transition: none !important;
        }
        .step-hint {
            font-size: 12.5px;
            color: #4a4e7a;
            margin: -6px 0 18px 0;
        }
        .req-star {
            color: #d93025;
            font-weight: 700;
            margin-left: 2px;
        }
        .field-hint {
            display: block;
            font-size: 11px;
            color: #5b6088;
            margin-top: 4px;
            padding-left: 4px;
        }
        .inline-error {
            display: none;
            background: #fdecec;
            color: #b42318;
            border: 1px solid #f5c2c0;
            border-radius: 10px;
            padding: 10px 14px;
            font-size: 12.5px;
            font-weight: 600;
            margin-bottom: 16px;
        }
        .inline-error i {
            margin-right: 6px;
        }
        .company-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 0 20px;
        }
        .company-grid .full-width {
            grid-column: 1 / -1;
        }
        .form-input:focus {
            outline: none;
            border-color: #292678;
            box-shadow: 0 0 0 3px rgba(41, 38, 120, 0.12);
        }
        .form-input.invalid-field,
        .chunk-input-group.invalid-field {
            border-color: #d93025 !important;
        }
        .form-input[readonly] {
            background-color: #eef1fb;
            color: #3a3d66;
            cursor: default;
        }
        .confirm-section-title {
            font-size: 12px;
            font-weight: 700;
            color: #292678;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            margin-bottom: 10px;
            border-bottom: 1px solid #b8c2f2;
            padding-bottom: 4px;
        }
        .readonly-note {
            font-size: 11.5px;
            color: #4a4e7a;
            margin-top: 4px;
        }

        /* HCI Chunking untuk Company Account Code (Short Package Name - Custom Code) */
        .chunk-input-group {
            display: flex;
            align-items: stretch;
            border: 1.5px solid #cbd5e1;
            border-radius: 12px;
            overflow: hidden;
            background-color: #FFFFFF;
        }
        .chunk-input-group:focus-within {
            border-color: #292678;
            box-shadow: 0 0 0 3px rgba(41, 38, 120, 0.12);
        }
        .chunk-prefix {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            background-color: #EEF2FF;
            color: #292678;
            font-weight: 800;
            font-size: 13px;
            padding: 0 12px;
            border-right: 1.5px solid #cbd5e1;
            white-space: nowrap;
            letter-spacing: 0.5px;
            user-select: none;
            min-width: 78px;
        }
        .chunk-prefix.empty-prefix {
            color: #8b93b5;
            font-weight: 600;
        }
        .chunk-suffix {
            flex: 1;
            border: none !important;
            border-radius: 0 !important;
            box-shadow: none !important;
            margin: 0 !important;
            padding: 10px 12px;
            font-size: 13.5px;
            font-weight: 600;
            color: #1E1B4B;
            text-transform: uppercase;
            outline: none;
            width: 100%;
            background: transparent;
        }
        .chunk-preview {
            display: inline-flex;
            align-items: center;
            gap: 5px;
            font-size: 11px;
            color: #4a4e7a;
            margin-top: 5px;
            padding-left: 4px;
        }
        .chunk-preview strong {
            color: #292678;
            background-color: #EEF2FF;
            padding: 1px 6px;
            border-radius: 6px;
            letter-spacing: 0.4px;
        }

        /* Style spinner */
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

        @media (max-width: 768px) {
            .company-grid {
                grid-template-columns: 1fr;
            }
        }
    </style>

    <!-- Auto loading indicator untuk semua form (kecuali AJAX inline) -->
    <script>
        document.addEventListener('DOMContentLoaded', function() {
            document.querySelectorAll('form').forEach(function(form) {
                if (form.classList.contains('vc-inline-form')) return;

                form.addEventListener('submit', function() {
                    const submitBtn = form.querySelector('button[type="submit"], input[type="submit"]');
                    if (submitBtn && !submitBtn.disabled) {
                        submitBtn.disabled = true;
                        submitBtn.innerHTML = '<span class="btn-spinner"></span> PROCESSING...';
                    }
                });
            });
        });
    </script>
</head>
<body>

    <!-- CALL SIDEBAR -->
    <jsp:include page="/includes/sidebar.jsp">
        <jsp:param name="activeMenu" value="company" />
    </jsp:include>

    <!-- MAIN CONTENT -->
    <main class="main-content">
        
        <!-- BUTTON BACK (<) TEPI COMPANY PACKAGE -->
        <div class="title-header">
            <a href="<%= isAddPackageOnly ? (request.getContextPath() + "/CompanyServlet?action=view&id=" + escHtml(compID)) : (request.getContextPath() + "/CompanyServlet") %>" 
               class="btn-back-square" title="Back to previous page">
                <i class="fa-solid fa-chevron-left"></i>
            </a>
            <h1 class="page-title">COMPANY PACKAGE</h1>
        </div>

        <!-- STEPPER PROGRESS BAR -->
        <div class="stepper-container">
            <div class="step-item active" id="step-ind-1">
                <div class="step-dot"></div>
                <span class="step-label">company<br>details</span>
            </div>
            <div class="step-line <%= isAddPackageOnly ? "active" : "" %>" id="line-1"></div>
            <div class="step-item <%= isAddPackageOnly ? "active" : "" %>" id="step-ind-2">
                <div class="step-dot"></div>
                <span class="step-label">package<br>details</span>
            </div>
            <div class="step-line" id="line-2"></div>
            <div class="step-item" id="step-ind-3">
                <div class="step-dot"></div>
                <span class="step-label">confirmation</span>
            </div>
        </div>

        <!-- MAIN FORM -->
        <form action="${pageContext.request.contextPath}/CompanyServlet" method="post" id="companyPackageForm" novalidate>
            <input type="hidden" name="action" value="<%= isAddPackageOnly ? "addPackage" : "addCompanyAndPackage" %>">
            <% if (isAddPackageOnly) { %>
                <input type="hidden" name="compID" value="<%= escHtml(compID) %>">
            <% } %>
            <!-- Hidden input untuk hantar gabungan NAMA_PENDEK_PAKEJ-ACCCODE ke Servlet -->
            <input type="hidden" name="compAcc" id="in-compacc-full" value="">

            <!-- STEP 1: COMPANY DETAILS -->
            <div class="form-card" id="step-1" style="<%= isAddPackageOnly ? "display: none;" : "" %>">
                <div>
                    <h3>COMPANY DETAILS</h3>
                    <p class="step-hint">Step 1 of 3 — Enter the client company information. Fields marked with <span class="req-star">*</span> are required.</p>

                    <div class="inline-error" id="err-step-1"><i class="fa-solid fa-circle-exclamation"></i><span></span></div>

                    <div class="company-grid">
                        <div class="form-group">
                            <label for="in-name">Company Name <span class="req-star">*</span></label>
                            <input type="text" name="compName" id="in-name" class="form-input"
                                   placeholder="e.g. Alpine Tech Sdn Bhd"
                                   value="<%= escHtml(preName) %>" <%= isAddPackageOnly ? "readonly" : "required" %>>
                        </div>
                        <div class="form-group">
                            <label for="in-contact">Contact Person <span class="req-star">*</span></label>
                            <input type="text" name="contactPerson" id="in-contact" class="form-input"
                                   placeholder="e.g. Encik Ahmad"
                                   value="<%= escHtml(preContact) %>" <%= isAddPackageOnly ? "readonly" : "required" %>>
                        </div>
                        <div class="form-group">
                            <label for="in-phone">Phone Number <span class="req-star">*</span></label>
                            <input type="tel" name="compNoPhone" id="in-phone" class="form-input"
                                   placeholder="e.g. 0123456789"
                                   pattern="[0-9+\-\s]{7,15}"
                                   value="<%= escHtml(prePhone) %>" <%= isAddPackageOnly ? "readonly" : "required" %>>
                            <span class="field-hint">Numbers only.</span>
                        </div>
                        <div class="form-group">
                            <label for="in-address">Address <span class="req-star">*</span></label>
                            <input type="text" name="compAddress" id="in-address" class="form-input"
                                   placeholder="e.g. No. 12, Jalan Tun Razak, Kuala Lumpur"
                                   value="<%= escHtml(preAddress) %>" <%= isAddPackageOnly ? "readonly" : "required" %>>
                        </div>
                    </div>
                </div>
                <div class="form-footer">
                    <button type="button" class="btn-navy" onclick="goToStep(2)">NEXT <i class="fa-solid fa-arrow-right" style="margin-left:6px; font-size:11px;"></i></button>
                </div>
            </div>

            <!-- STEP 2: PACKAGE DETAILS -->
            <div class="form-card" id="step-2" style="<%= isAddPackageOnly ? "display: flex;" : "display: none;" %>">
                <div>
                    <h3>PACKAGE DETAILS</h3>
                    <p class="step-hint">Step 2 of 3 — Select a software package and subscription details. Fields marked with <span class="req-star">*</span> are required.</p>

                    <% if (isAddPackageOnly) { %>
                        <p style="font-size: 12.5px; color: #292678; font-weight: 600; margin-bottom: 16px;">
                            Adding new package for: <strong><%= escHtml(preName) %> (ID: <%= escHtml(compID) %>)</strong>
                        </p>
                    <% } %>

                    <div class="inline-error" id="err-step-2"><i class="fa-solid fa-circle-exclamation"></i><span></span></div>

                    <div class="form-group">
                        <label for="in-package">Software Package <span class="req-star">*</span></label>
                        <select name="packageID" id="in-package" class="form-input" onchange="onPackageChange()" required>
                            <option value="" disabled selected>-- Select Package --</option>
                            <% for (model.Package pkg : packageList) { %>
                                <option value="<%= escHtml(pkg.getPackageID()) %>"
                                        data-pkgname="<%= escHtml(pkg.getPackageName()) %>"
                                        data-duration="<%= pkg.getDurationDays() %>">
                                    <%= escHtml(pkg.getPackageID()) %> — <%= escHtml(pkg.getPackageName()) %> (<%= pkg.getDurationDays() %> days)
                                </option>
                            <% } %>
                        </select>
                        <span class="field-hint">Expiry date and Account Code prefix will auto-fill based on the selected package.</span>
                    </div>
                    <div class="date-row">
                        <div class="form-group">
                            <label for="in-compacc-suffix">Company Account Code <span class="req-star">*</span></label>
                            <div class="chunk-input-group" id="chunk-acc-group">
                                <span class="chunk-prefix empty-prefix" id="acc-prefix-badge">PKG -</span>
                                <input type="text" id="in-compacc-suffix" class="chunk-suffix"
                                       placeholder="e.g. 001 or ALP01"
                                       maxlength="20"
                                       oninput="syncAccountCode()" required>
                            </div>
                            <span class="chunk-preview">
                                <i class="fa-solid fa-link" style="font-size:10px;"></i>
                                Combined Code: <strong id="acc-preview-text">—</strong>
                            </span>
                        </div>
                        <div class="form-group">
                            <label for="in-accuser">Account Username <span class="req-star">*</span></label>
                            <input type="text" name="accUsername" id="in-accuser" class="form-input" placeholder="e.g. admin_abc" required>
                        </div>
                    </div>
                    <div class="date-row">
                        <div class="form-group">
                            <label for="in-start">Start Date <span class="req-star">*</span></label>
                            <input type="date" name="startDate" id="in-start" class="form-input" onchange="autoCalculateExpiry()" required>
                        </div>
                        <div class="form-group">
                            <label for="in-expired">Expiry Date <span class="req-star">*</span></label>
                            <input type="date" name="expiredDate" id="in-expired" class="form-input" required>
                            <span class="field-hint">Auto-filled; can be adjusted manually if needed.</span>
                        </div>
                    </div>
                    <div class="form-group">
                        <label for="in-qty">Quantity Account <span class="req-star">*</span></label>
                        <input type="number" name="quantity" id="in-qty" class="form-input qty-input" min="1" value="1" required>
                        <span class="field-hint">Minimum 1 acc.</span>
                    </div>
                </div>
                <div class="form-footer">
                    <% if (isAddPackageOnly) { %>
                        <a href="${pageContext.request.contextPath}/CompanyServlet?action=view&id=<%= escHtml(compID) %>" class="btn-back" style="text-decoration:none;">CANCEL</a>
                    <% } else { %>
                        <button type="button" class="btn-back" onclick="goToStep(1)">BACK</button>
                    <% } %>
                    <button type="button" class="btn-navy" onclick="goToStep(3)">NEXT <i class="fa-solid fa-arrow-right" style="margin-left:6px; font-size:11px;"></i></button>
                </div>
            </div>

            <!-- STEP 3: CONFIRMATION -->
            <div class="form-card" id="step-3" style="display: none;">
                <div>
                    <h3>COMPANY PACKAGE — CONFIRMATION</h3>
                    <p class="step-hint">Step 3 of 3 — Please review all details carefully before clicking <strong>SUBMIT</strong>.</p>
                    <div class="confirm-grid">
                        <!-- Lajur Kiri: Butiran Company -->
                        <div>
                            <div class="confirm-section-title">Company Information</div>
                            <div class="form-group">
                                <label>Company Name</label>
                                <input type="text" id="conf-name" class="form-input" readonly>
                            </div>
                            <div class="form-group">
                                <label>Phone Number</label>
                                <input type="text" id="conf-phone" class="form-input" readonly>
                            </div>
                            <div class="form-group">
                                <label>Address</label>
                                <input type="text" id="conf-address" class="form-input" readonly>
                            </div>
                            <div class="form-group">
                                <label>Contact Person</label>
                                <input type="text" id="conf-contact" class="form-input" readonly>
                            </div>
                        </div>

                        <!-- Lajur Kanan: Butiran Pakej Baharu -->
                        <div>
                            <div class="confirm-section-title">Package & Subscription</div>
                            <div class="form-group">
                                <label>Software Package</label>
                                <input type="text" id="conf-package" class="form-input" readonly>
                            </div>
                            <div class="date-row">
                                <div class="form-group">
                                    <label>Account Code</label>
                                    <input type="text" id="conf-compacc" class="form-input" readonly style="font-weight:700; color:#292678; letter-spacing:0.5px;">
                                </div>
                                <div class="form-group">
                                    <label>Username</label>
                                    <input type="text" id="conf-accuser" class="form-input" readonly>
                                </div>
                            </div>
                            <div class="date-row">
                                <div class="form-group">
                                    <label>Start Date</label>
                                    <input type="date" id="conf-start" class="form-input" readonly>
                                </div>
                                <div class="form-group">
                                    <label>Expiry Date</label>
                                    <input type="date" id="conf-expired" class="form-input" readonly>
                                </div>
                            </div>
                            <div class="form-group">
                                <label>Quantity Account</label>
                                <input type="text" id="conf-qty" class="form-input qty-input" readonly>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="form-footer">
                    <button type="button" class="btn-back" onclick="goToStep(2)">BACK</button>
                    <button type="submit" class="btn-navy">SUBMIT <i class="fa-solid fa-check" style="margin-left:6px; font-size:11px;"></i></button>
                </div>
            </div>

        </form>
    </main>

<script>
        function showError(stepNum, msg) {
            const errBox = document.getElementById('err-step-' + stepNum);
            if (!errBox) return;
            errBox.querySelector('span').textContent = msg;
            errBox.style.display = 'block';
        }

        function clearErrors(stepNum) {
            const errBox = document.getElementById('err-step-' + stepNum);
            if (errBox) errBox.style.display = 'none';
            const card = document.getElementById('step-' + stepNum);
            if (card) {
                card.querySelectorAll('.invalid-field').forEach(el => el.classList.remove('invalid-field'));
            }
        }

        function onPackageChange() {
            autoCalculateExpiry();
            syncAccountCode();
        }

        function getShortPackagePrefix(pkgName, fallbackId) {
            if (!pkgName) return (fallbackId || '').trim().toUpperCase();
            // Pecahkan nama pakej mengikut ruang kosong & buang simbol bukan huruf/nombor
            const words = pkgName.trim().split(/\s+/).filter(Boolean);
            let chosen = '';
            if (words.length >= 2) {
                // Ambil perkataan kedua (contoh: "Alpine Accounting" -> "ACCOUNTING")
                chosen = words[1];
            } else if (words.length === 1) {
                // Jika hanya 1 perkataan, ambil perkataan tersebut
                chosen = words[0];
            } else {
                chosen = fallbackId || '';
            }
            return chosen.replace(/[^a-zA-Z0-9]/g, '').toUpperCase();
        }

        function syncAccountCode() {
            const pkgSel     = document.getElementById('in-package');
            const prefixEl   = document.getElementById('acc-prefix-badge');
            const suffixInp  = document.getElementById('in-compacc-suffix');
            const previewEl  = document.getElementById('acc-preview-text');
            const fullHidden = document.getElementById('in-compacc-full');

            const selectedOpt = (pkgSel && pkgSel.selectedIndex >= 0) ? pkgSel.options[pkgSel.selectedIndex] : null;
            const pkgId       = (pkgSel && pkgSel.value) ? pkgSel.value.trim().toUpperCase() : '';
            const pkgName     = (selectedOpt && selectedOpt.getAttribute('data-pkgname')) ? selectedOpt.getAttribute('data-pkgname') : '';
            const shortPrefix = pkgId ? getShortPackagePrefix(pkgName, pkgId) : '';

            // Bersihkan input pengguna: huruf besar & buang ruang kosong
            const suffixVal = suffixInp ? suffixInp.value.replace(/\s+/g, '').toUpperCase() : '';
            if (suffixInp && suffixInp.value !== suffixVal) {
                suffixInp.value = suffixVal;
            }

            if (shortPrefix) {
                prefixEl.textContent = shortPrefix + '-';
                prefixEl.classList.remove('empty-prefix');
            } else {
                prefixEl.textContent = 'PKG -';
                prefixEl.classList.add('empty-prefix');
            }

            if (shortPrefix && suffixVal) {
                const combined = shortPrefix + '-' + suffixVal;
                fullHidden.value = combined;
                previewEl.textContent = combined;
            } else if (shortPrefix) {
                fullHidden.value = '';
                previewEl.textContent = shortPrefix + '-...';
            } else {
                fullHidden.value = '';
                previewEl.textContent = '—';
            }
        }

        function autoCalculateExpiry() {
            const pkgSel   = document.getElementById('in-package');
            const startInp = document.getElementById('in-start');
            const expInp   = document.getElementById('in-expired');

            if (!pkgSel || !startInp || !expInp) return;

            const selectedOpt = pkgSel.options[pkgSel.selectedIndex];
            if (!selectedOpt || !selectedOpt.value) return;

            const days = parseInt(selectedOpt.getAttribute('data-duration'), 10);
            if (isNaN(days) || days <= 0) return;

            // Jika Start Date masih kosong, auto-set kepada tarikh hari ini
            if (!startInp.value) {
                const today = new Date();
                const y = today.getFullYear();
                const m = String(today.getMonth() + 1).padStart(2, '0');
                const d = String(today.getDate()).padStart(2, '0');
                startInp.value = y + '-' + m + '-' + d;
            }

            // Kira Expiry Date = Start Date + durationDays
            const parts = startInp.value.split('-');
            if (parts.length !== 3) return;

            const expiryDate = new Date(
                parseInt(parts[0], 10),
                parseInt(parts[1], 10) - 1,
                parseInt(parts[2], 10)
            );
            expiryDate.setDate(expiryDate.getDate() + days);

            const ey = expiryDate.getFullYear();
            const em = String(expiryDate.getMonth() + 1).padStart(2, '0');
            const ed = String(expiryDate.getDate()).padStart(2, '0');
            expInp.value = ey + '-' + em + '-' + ed;
        }

        function validatePhoneNumber(rawVal) {
            const cleaned = rawVal.trim();
            // Hanya benarkan nombor, +, -, dan ruang kosong
            if (!/^[0-9+\-\s]+$/.test(cleaned)) {
                return 'Phone number can only contain digits, +, -, or spaces.';
            }

            let digits = cleaned.replace(/\D+/g, '');
            // Jika mula dengan +60 / 60, tukar kepada format tempatan 0...
            if (digits.startsWith('60') && digits.length >= 3) {
                digits = '0' + digits.substring(2);
            }

            // Semak mengikut jenis nombor Malaysia
            if (digits.startsWith('011')) {
                if (digits.length < 11) {
                    const missing = 11 - digits.length;
                    return 'Phone number is incomplete. Numbers starting with 011 need 11 digits (add ' + missing + ' more digit' + (missing > 1 ? 's' : '') + '). Example: 011-1234 5678';
                }
                if (digits.length > 11) {
                    return 'Phone number is too long. Numbers starting with 011 must have exactly 11 digits.';
                }
            } else if (digits.startsWith('01')) {
                if (digits.length < 10) {
                    const missing = 10 - digits.length;
                    return 'Phone number is incomplete. Mobile numbers (01x) need 10 digits (add ' + missing + ' more digit' + (missing > 1 ? 's' : '') + '). Example: 012-345 6789';
                }
                if (digits.length > 10) {
                    return 'Phone number is too long. Mobile numbers (01x) must have exactly 10 digits.';
                }
            } else if (digits.startsWith('03')) {
                if (digits.length < 10) {
                    const missing = 10 - digits.length;
                    return 'Phone number is incomplete. 03 office numbers need 10 digits (add ' + missing + ' more digit' + (missing > 1 ? 's' : '') + '). Example: 03-1234 5678';
                }
                if (digits.length > 10) {
                    return 'Phone number is too long. 03 office numbers must have exactly 10 digits.';
                }
            } else if (digits.startsWith('0')) {
                if (digits.length < 9) {
                    const missing = 9 - digits.length;
                    return 'Phone number is incomplete. Office numbers need 9–10 digits (add at least ' + missing + ' more digit' + (missing > 1 ? 's' : '') + '). Example: 07-123 4567';
                }
                if (digits.length > 10) {
                    return 'Phone number is too long. Please enter 9–10 digits only.';
                }
            } else if (digits.length < 9) {
                const missing = 9 - digits.length;
                return 'Phone number is incomplete. Please enter at least 9 digits starting with 0 (add ' + missing + ' more digit' + (missing > 1 ? 's' : '') + ').';
            }

            return ''; // Sah
        }

        function goToStep(step) {
            clearErrors(1);
            clearErrors(2);

            // Validasi Step 1
            if (step === 2 && document.getElementById('step-1').style.display !== 'none') {
                const s1Inputs = document.getElementById('step-1').querySelectorAll('[required]');
                for (let inp of s1Inputs) {
                    if (!inp.value.trim()) {
                        inp.classList.add('invalid-field');
                        inp.focus();
                        showError(1, 'Please fill in all required company details.');
                        return;
                    }
                }
                const phoneInp = document.getElementById('in-phone');
                if (!phoneInp.readOnly) {
                    const phoneErr = validatePhoneNumber(phoneInp.value);
                    if (phoneErr) {
                        phoneInp.classList.add('invalid-field');
                        phoneInp.focus();
                        showError(1, phoneErr);
                        return;
                    }
                }
            }

            // Validasi Step 2
            if (step === 3) {
                syncAccountCode();
                const s2Inputs = document.getElementById('step-2').querySelectorAll('[required]');
                for (let inp of s2Inputs) {
                    if (!inp.value.trim()) {
                        if (inp.id === 'in-compacc-suffix') {
                            document.getElementById('chunk-acc-group').classList.add('invalid-field');
                        } else {
                            inp.classList.add('invalid-field');
                        }
                        inp.focus();
                        showError(2, 'Please fill in all required package details.');
                        return;
                    }
                }
                const startVal = document.getElementById('in-start').value;
                const expVal   = document.getElementById('in-expired').value;
                if (startVal && expVal && expVal < startVal) {
                    document.getElementById('in-expired').classList.add('invalid-field');
                    document.getElementById('in-expired').focus();
                    showError(2, 'Expiry Date cannot be earlier than Start Date.');
                    return;
                }
                const qtyVal = parseInt(document.getElementById('in-qty').value, 10);
                if (isNaN(qtyVal) || qtyVal < 1) {
                    document.getElementById('in-qty').classList.add('invalid-field');
                    document.getElementById('in-qty').focus();
                    showError(2, 'Quantity account must be at least 1 acc.');
                    return;
                }
            }

            document.getElementById('step-1').style.display = 'none';
            document.getElementById('step-2').style.display = 'none';
            document.getElementById('step-3').style.display = 'none';

            document.getElementById('step-' + step).style.display = 'flex';

            document.getElementById('step-ind-2').classList.toggle('active', step >= 2);
            document.getElementById('line-1').classList.toggle('active', step >= 2);
            
            document.getElementById('step-ind-3').classList.toggle('active', step >= 3);
            document.getElementById('line-2').classList.toggle('active', step >= 3);

            if (step === 3) {
                document.getElementById('conf-name').value    = document.getElementById('in-name').value;
                document.getElementById('conf-phone').value   = document.getElementById('in-phone').value;
                document.getElementById('conf-address').value = document.getElementById('in-address').value;
                document.getElementById('conf-contact').value = document.getElementById('in-contact').value;

                const pkgSel = document.getElementById('in-package');
                const pkgOpt = pkgSel.options[pkgSel.selectedIndex];
                document.getElementById('conf-package').value = pkgOpt ? pkgOpt.getAttribute('data-pkgname') : pkgSel.value;

                document.getElementById('conf-compacc').value = document.getElementById('in-compacc-full').value;
                document.getElementById('conf-accuser').value = document.getElementById('in-accuser').value;
                document.getElementById('conf-start').value   = document.getElementById('in-start').value;
                document.getElementById('conf-expired').value = document.getElementById('in-expired').value;
                document.getElementById('conf-qty').value     = document.getElementById('in-qty').value;
            }
        }
    </script>

</body>
</html>