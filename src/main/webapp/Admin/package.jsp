<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*, model.Package" %>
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
    String activePage = "package";

    @SuppressWarnings("unchecked")
    List<Package> packageList = (List<Package>) request.getAttribute("packageList");
    if (packageList == null) {
        packageList = new ArrayList<>();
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
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title><%= esc(pageTitle) %> - Alpine</title>
    <link rel="stylesheet" href="<%= ctx %>/css/package.css?v=<%= System.currentTimeMillis() %>">
    <% if (!"list".equals(view)) { %>
    <link rel="stylesheet" href="<%= ctx %>/css/addPackage.css?v=<%= System.currentTimeMillis() %>">
    <% } %>
</head>
<body>

    <%@ include file="/WEB-INF/includes/sidebar.jspf" %>

    <main class="main">

<% if (isForm) { %>
        <!-- ===================== ADD / EDIT FORM ===================== -->
        <div class="title-row">
            <a href="<%= servletUrl %>" class="btn-back" title="Back to packages">
                <svg viewBox="0 0 24 24" width="16" height="16"><path d="M15 5l-7 7 7 7"/></svg>
            </a>
            <h2>Package Management</h2>
        </div>

        <% if (!isEdit) { %>
        <div class="stepper">
            <div class="step current"><span class="dot"></span><small>add package details</small></div>
            <div class="line"></div>
            <div class="step"><span class="dot"></span><small>confirmation</small></div>
        </div>
        <% } %>

        <div class="form-card">
            <h3><%= isEdit ? "Edit Package" : "Add New Package" %></h3>

            <% if (flashError != null) { %>
            <div class="flash error"><%= esc(flashError) %></div>
            <% } %>

            <% if (isEdit) { %>
            <form action="<%= servletUrl %>" method="post">
                <input type="hidden" name="action" value="update">
                <input type="hidden" name="packageID" value="<%= vPackageID %>">

                <div class="form-grid">
                    <div class="field">
                        <label for="packageIDView">Package ID</label>
                        <input type="text" id="packageIDView" value="#<%= vPackageID %>" readonly>
                    </div>

                    <div class="field">
                        <label for="packageName">Package Name</label>
                        <input type="text" id="packageName" name="packageName" placeholder="e.g. SQL Account"
                               value="<%= esc(vPackageName) %>" maxlength="60" required>
                    </div>

                    <div class="field">
                        <label for="packagePrice">Package Price (RM)</label>
                        <input type="number" id="packagePrice" name="packagePrice" min="0" step="0.01"
                               value="<%= esc(vPackagePrice) %>" required>
                    </div>

                    <div class="field">
                        <label for="durationDays">Duration (Days)</label>
                        <select id="durationDays" name="durationDays" required>
                            <%
                                boolean knownDur = false;
                                for (int d : presetDurations) {
                                    if (String.valueOf(d).equals(vDurationDays)) { knownDur = true; break; }
                                }
                                if (!knownDur && !vDurationDays.isEmpty()) {
                            %>
                            <option value="<%= esc(vDurationDays) %>" selected><%= esc(vDurationDays) %> days</option>
                            <% } %>
                            <% for (int d : presetDurations) {
                                String val = String.valueOf(d);
                            %>
                            <option value="<%= val %>" <%= sel(vDurationDays, val) %>><%= d %> days</option>
                            <% } %>
                        </select>
                    </div>

                    <div class="field">
                        <label for="packageStatus">Package Status</label>
                        <select id="packageStatus" name="packageStatus">
                            <option value="ACTIVE" <%= sel(vPackageStatus, "ACTIVE") %>>ACTIVE</option>
                            <option value="UNACTIVE" <%= sel(vPackageStatus, "UNACTIVE") %>>UNACTIVE</option>
                        </select>
                    </div>

                    <div class="field full">
                        <label for="packageDesc">Package Description</label>
                        <textarea id="packageDesc" name="packageDesc" maxlength="200" required><%= esc(vPackageDesc) %></textarea>
                    </div>
                </div>

                <div class="form-actions">
                    <a href="<%= servletUrl %>" class="btn-outline">Cancel</a>
                    <button type="submit" class="btn-primary">Save changes</button>
                </div>
            </form>
            <% } else { %>
            <form id="addDraftForm" action="<%= servletUrl %>?view=confirm" method="post">
                <div class="form-grid">
                    <div class="field">
                        <label for="packageName">Package Name</label>
                        <input type="text" id="packageName" name="packageName" placeholder="e.g. SQL Account"
                               value="<%= esc(vPackageName) %>" maxlength="60" required>
                    </div>

                    <div class="field">
                        <label for="packagePrice">Package Price (RM)</label>
                        <input type="number" id="packagePrice" name="packagePrice" min="0" step="0.01"
                               value="<%= esc(vPackagePrice) %>" required>
                    </div>

                    <div class="field">
                        <label for="durationDays">Duration (Days)</label>
                        <select id="durationDays" name="durationDays" required>
                            <% for (int d : presetDurations) {
                                String val = String.valueOf(d);
                            %>
                            <option value="<%= val %>" <%= sel(vDurationDays, val) %>><%= d %> days</option>
                            <% } %>
                        </select>
                    </div>

                    <div class="field">
                        <label for="packageStatus">Package Status</label>
                        <select id="packageStatus" name="packageStatus">
                            <option value="ACTIVE" <%= sel(vPackageStatus, "ACTIVE") %>>ACTIVE</option>
                            <option value="UNACTIVE" <%= sel(vPackageStatus, "UNACTIVE") %>>UNACTIVE</option>
                        </select>
                    </div>

                    <div class="field full">
                        <label for="packageDesc">Package Description</label>
                        <textarea id="packageDesc" name="packageDesc" maxlength="200" required><%= esc(vPackageDesc) %></textarea>
                    </div>
                </div>

                <div class="form-actions">
                    <button type="submit" class="btn-primary">Next</button>
                </div>
            </form>

            <%
                if ("POST".equalsIgnoreCase(request.getMethod()) && "add".equals(request.getParameter("stage"))) {
                    try {
                        String n = request.getParameter("packageName");
                        String desc = request.getParameter("packageDesc");
                        double pr = Double.parseDouble(request.getParameter("packagePrice"));
                        int days = Integer.parseInt(request.getParameter("durationDays"));
                        String st = "UNACTIVE".equals(request.getParameter("packageStatus")) ? "UNACTIVE" : "ACTIVE";
                        int uid = (session.getAttribute("userID") != null) ? (int) session.getAttribute("userID") : 1;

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
                    }
                }
            %>
            <% } %>
        </div>

<% } else if ("confirm".equals(view)) { %>
        <!-- ===================== CONFIRMATION ===================== -->
        <div class="title-row">
            <a href="<%= servletUrl %>?view=add" class="btn-back" title="Previous">
                <svg viewBox="0 0 24 24" width="16" height="16"><path d="M15 5l-7 7 7 7"/></svg>
            </a>
            <h2>Package Management</h2>
        </div>

        <div class="stepper">
            <div class="step done"><span class="dot"></span><small>add package details</small></div>
            <div class="line done"></div>
            <div class="step current"><span class="dot"></span><small>confirmation</small></div>
        </div>

        <div class="form-card">
            <h3>Confirmation</h3>

            <div class="confirm-grid">
                <div class="c-item span2"><span>Package Name</span><strong><%= esc(draft.getPackageName()) %></strong></div>
                <div class="c-item"><span>Price (RM)</span><strong>RM <%= String.format(Locale.US, "%.2f", draft.getPackagePrice()) %></strong></div>
                <div class="c-item"><span>Duration</span><strong><%= draft.getDurationDays() %> days</strong></div>
                <div class="c-item"><span>Status</span><strong><%= esc(draft.getPackageStatus()) %></strong></div>
                <div class="c-item span3"><span>Description</span><strong><%= esc(draft.getPackageDesc()) %></strong></div>
            </div>

            <form action="<%= servletUrl %>" method="post" class="form-actions">
                <input type="hidden" name="action" value="add">
                <input type="hidden" name="packageName" value="<%= esc(draft.getPackageName()) %>">
                <input type="hidden" name="packagePrice" value="<%= String.format(Locale.US, "%.2f", draft.getPackagePrice()) %>">
                <input type="hidden" name="durationDays" value="<%= draft.getDurationDays() %>">
                <input type="hidden" name="packageStatus" value="<%= esc(draft.getPackageStatus()) %>">
                <input type="hidden" name="packageDesc" value="<%= esc(draft.getPackageDesc()) %>">
                <a href="<%= servletUrl %>?view=add" class="btn-outline">Previous</a>
                <button type="submit" class="btn-primary">Confirm</button>
            </form>
        </div>

<% } else { %>
        <!-- ===================== PACKAGE LIST ===================== -->
        <h2>Package Management</h2>

        <% if (flashSuccess != null) { %>
        <div class="flash"><%= esc(flashSuccess) %></div>
        <% } %>
        <% if (flashError != null) { %>
        <div class="flash error"><%= esc(flashError) %></div>
        <% } %>

        <div class="toolbar">
            <div class="search-box">
                <svg viewBox="0 0 24 24" width="18" height="24"><circle cx="11" cy="11" r="7"/><path d="M20 20l-4-4"/></svg>
                <input type="text" id="searchInput" placeholder="Search Package Name" onkeyup="filterPackages()">
            </div>

            <div class="filter">
                <select id="statusFilter" onchange="filterPackages()">
                    <option value="ALL">All Status</option>
                    <option value="ACTIVE">ACTIVE</option>
                    <option value="UNACTIVE">UNACTIVE</option>
                </select>
            </div>

            <a href="<%= servletUrl %>?view=add&new=1" class="btn-add">
                <svg viewBox="0 0 24 24" width="22" height="20"><circle cx="12" cy="12" r="10"/><path d="M12 7v10M7 12h10"/></svg>
                <span>Add<br>Package</span>
            </a>
        </div>

        <div class="table-wrap">
            <div class="table">
                <div class="row head">
                    <div>Package</div>
                    <div>Price</div>
                    <div>Description</div>
                    <div>Duration</div>
                    <div>Status</div>
                    <div></div>
                </div>

                <% for (Package p : packageList) {
                    String pName = p.getPackageName() != null ? p.getPackageName() : "";
                    String pDesc = p.getPackageDesc() != null ? p.getPackageDesc() : "";
                    String pStatus = "UNACTIVE".equals(p.getPackageStatus()) ? "UNACTIVE" : "ACTIVE";
                %>
                <div class="row item package-row"
                     data-name="<%= esc(pName.toLowerCase()) %>"
                     data-status="<%= esc(pStatus) %>">
                    <div class="pkg-name">
                        <%= esc(pName) %>
                        <span class="pkg-id">#<%= p.getPackageID() %></span>
                    </div>
                    <div>RM <%= String.format(Locale.US, "%.2f", p.getPackagePrice()) %></div>
                    <div><%= esc(pDesc) %></div>
                    <div><%= p.getDurationDays() %> days</div>
                    <div><span class="badge <%= esc(pStatus.toLowerCase()) %>"><%= esc(pStatus) %></span></div>
                    <div class="actions">
                        <a href="<%= servletUrl %>?view=edit&id=<%= p.getPackageID() %>" class="btn edit">
                            <svg viewBox="0 0 24 24"><path d="M12 20h9"/><path d="M16.5 3.5a2.1 2.1 0 0 1 3 3L7 19l-4 1 1-4z"/></svg>Edit
                        </a>
                        <button type="button" class="btn delete"
                                data-id="<%= p.getPackageID() %>"
                                data-name="<%= esc(pName) %>"
                                onclick="openDelete(this)">
                            <svg viewBox="0 0 24 24"><path d="M3 6h18M8 6V4h8v2M6 6l1 14h10l1-14"/></svg>Delete
                        </button>
                    </div>
                </div>
                <% } %>

                <div class="empty" id="emptyMsg">No package found.</div>
            </div>
        </div>
<% } %>

    </main>

<% if ("list".equals(view)) { %>
    <!-- ===== DELETE POPUP ===== -->
    <div class="modal" id="deleteModal" onclick="if (event.target === this) closeDelete();">
        <div class="modal-box" role="dialog" aria-modal="true" aria-labelledby="delTitle">
            <div class="modal-icon">
                <svg viewBox="0 0 24 24" width="26" height="26"><path d="M3 6h18M8 6V4h8v2M6 6l1 14h10l1-14"/></svg>
            </div>
            <h3 id="delTitle">Delete Package?</h3>
            <p>Are you sure to delete? <strong id="delName"></strong> (<span id="delId"></span>).</p>
            <form id="deleteForm" action="<%= servletUrl %>" method="post" class="modal-actions">
                <input type="hidden" name="action" value="delete">
                <input type="hidden" id="delPackageID" name="packageID" value="">
                <button type="button" class="modal-btn cancel" onclick="closeDelete()">Cancel</button>
                <button type="submit" class="modal-btn confirm">Delete</button>
            </form>
        </div>
    </div>

    <script>
        (function () {
            var addForm = document.getElementById('addDraftForm');
            if (addForm) {
                addForm.action = '<%= servletUrl %>?view=add&stage=draft';
            }
        })();

        function filterPackages() {
            var keyword = document.getElementById('searchInput').value.toLowerCase();
            var status  = document.getElementById('statusFilter').value;
            var rows    = document.querySelectorAll('.package-row');
            var shown   = 0;

            rows.forEach(function (r) {
                var show = r.dataset.name.indexOf(keyword) !== -1 &&
                           (status === 'ALL' || r.dataset.status === status);
                r.style.display = show ? 'grid' : 'none';
                if (show) shown++;
            });
            document.getElementById('emptyMsg').style.display = shown === 0 ? 'block' : 'none';
        }

        function openDelete(btn) {
            var id = btn.dataset.id;
            document.getElementById('delName').textContent = btn.dataset.name;
            document.getElementById('delId').textContent   = '#' + id;
            document.getElementById('delPackageID').value  = id;
            document.getElementById('deleteModal').classList.add('show');
        }

        function closeDelete() {
            var modal = document.getElementById('deleteModal');
            if (modal) modal.classList.remove('show');
        }

        document.addEventListener('keydown', function (e) {
            if (e.key === 'Escape') closeDelete();
        });
    </script>
<% } %>
</body>
</html>