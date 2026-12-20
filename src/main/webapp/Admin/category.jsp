<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*" %>
<%@ page import="java.lang.reflect.Method" %>
<%@ page import="controller.AuthServlet" %>
<%!
public String esc(Object val) {
    if (val == null) return "";
    String str = String.valueOf(val);
    StringBuilder sb = new StringBuilder(str.length() + 16);
    for (int i = 0; i < str.length(); i++) {
        char c = str.charAt(i);
        switch (c) {
            case '&':  sb.append("&amp;");  break;
            case '<':  sb.append("&lt;");   break;
            case '>':  sb.append("&gt;");   break;
            case '"':  sb.append("&quot;"); break;
            case '\'': sb.append("&#39;");  break;
            default:   sb.append(c);
        }
    }
    return sb.toString();
}

public String jsEsc(Object val) {
    if (val == null) return "";
    String str = String.valueOf(val);
    StringBuilder sb = new StringBuilder(str.length() + 16);
    for (int i = 0; i < str.length(); i++) {
        char c = str.charAt(i);
        switch (c) {
            case '\\': sb.append("\\\\"); break;
            case '\'': sb.append("\\'");  break;
            case '"':  sb.append("\\\"");  break;
            case '<':  sb.append("\\u003c"); break;
            case '>':  sb.append("\\u003e"); break;
            case '&':  sb.append("\\u0026"); break;
            case '\n': sb.append("\\n");  break;
            case '\r': sb.append("\\r");  break;
            default:   sb.append(c);
        }
    }
    return sb.toString();
}

public String getProp(Object obj, String getterName) {
    if (obj == null) return "";
    try {
        Method m = obj.getClass().getMethod(getterName);
        Object res = m.invoke(obj);
        return res != null ? String.valueOf(res) : "";
    } catch (Exception e) {
        return "";
    }
}
%>
<%
    request.setCharacterEncoding("UTF-8");
    String ctx = request.getContextPath();

    // 1. Sahkan sesi & peranan Admin Level 3
    if (session == null || session.getAttribute("username") == null) {
        response.sendRedirect(ctx + "/login.jsp");
        return;
    }
    if (!AuthServlet.isAdminLevel3(session)) {
        response.sendRedirect(ctx + "/CategoryServlet");
        return;
    }

    // 2. Pastikan sentiasa melalui CategoryServlet untuk data daripada PostgreSQL
    @SuppressWarnings("unchecked")
    List<Object> categoryList = (List<Object>) request.getAttribute("categoryList");
    if (categoryList == null) {
        response.sendRedirect(ctx + "/CategoryServlet");
        return;
    }

    String successMessage = session.getAttribute("successMessage") != null 
        ? String.valueOf(session.getAttribute("successMessage")) 
        : null;
    if (successMessage != null) {
        session.removeAttribute("successMessage");
    }

    // Guna ID auto-jana daripada CategoryServlet (cth: CAT001, CAT002, ...)
    String nextDisplayId = request.getAttribute("nextCategoryId") != null
        ? String.valueOf(request.getAttribute("nextCategoryId"))
        : String.format("CAT%03d", categoryList.size() + 1);
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Alpine Software Solutions - Category Management</title>
    <link rel="stylesheet" type="text/css" href="<%= ctx %>/css/companyPackage.css">
    <link rel="stylesheet" type="text/css" href="<%= ctx %>/css/category.css?v=<%= System.currentTimeMillis() %>">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">
</head>
<body>

    <jsp:include page="/includes/sidebar.jsp">
        <jsp:param name="activeMenu" value="category" />
    </jsp:include>

<main class="main-content">
    <div class="alpine-container">

        <!-- Session Success Alert -->
        <% if (successMessage != null) { %>
            <div class="alert-success view-fade">
                <%= esc(successMessage) %>
            </div>
        <% } %>

        <!-- ========================================================== -->
        <!-- VIEW 1: CATEGORY LIST VIEW                                 -->
        <!-- ========================================================== -->
        <section id="viewList" class="view-fade">
            <div class="page-header-row">
                <div>
                    <h1 class="page-title">CATEGORY MANAGEMENT</h1>
                    <p class="page-subtitle">Manage support request categories</p>
                </div>
                <button type="button" onclick="openAddView()" class="btn-add-primary">
                    <svg width="16" height="16" fill="none" stroke="currentColor" stroke-width="2.5" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" d="M12 4v16m8-8H4"/>
                    </svg>
                    <span>Add Category</span>
                </button>
            </div>

            <!-- Category Cards List -->
            <div class="category-list">
                <% if (!categoryList.isEmpty()) { 
                    for (Object cat : categoryList) {
                        String cId = getProp(cat, "getCategoryID");              // ID sebenar PostgreSQL (cth: CAT001)
                        String cName = getProp(cat, "getCategoryName");
                        String cDesc = getProp(cat, "getCategoryDescription");   // Selari dengan Category.java
                        String badgeLabel = !cId.isEmpty() ? cId : "CAT000";
                %>
                    <div class="category-card">
                        <div class="category-card-left">
                            <h3 class="category-card-title"><%= esc(cName) %></h3>
                            <span class="category-id-badge"><%= esc(badgeLabel) %></span>
                        </div>

                        <div class="category-card-divider"></div>

                        <div class="category-card-desc">
                            <%= esc(cDesc) %>
                        </div>

                        <div class="category-card-actions">
                            <button type="button"
                                data-id="<%= esc(cId) %>"
                                data-display-id="<%= esc(badgeLabel) %>"
                                data-name="<%= esc(cName) %>"
                                data-desc="<%= esc(cDesc) %>"
                                onclick="openEditViewFromDataset(this)"
                                class="btn-edit">
                                <svg width="14" height="14" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24">
                                    <path stroke-linecap="round" stroke-linejoin="round" d="M11 5H6a2 2 0 00-2 2v11a2 2 0 002 2h11a2 2 0 002-2v-5m-1.414-9.414a2 2 0 112.828 2.828L11.828 15H9v-2.828l8.586-8.586z"/>
                                </svg>
                                <span>Edit</span>
                            </button>

                            <button type="button"
                                data-id="<%= esc(cId) %>"
                                data-display-id="<%= esc(badgeLabel) %>"
                                data-name="<%= esc(cName) %>"
                                onclick="openDeleteModalFromDataset(this)"
                                class="btn-delete">
                                <svg width="14" height="14" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24">
                                    <path stroke-linecap="round" stroke-linejoin="round" d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16"/>
                                </svg>
                                <span>Delete</span>
                            </button>
                        </div>
                    </div>
                <%  } 
                   } else { %>
                    <div class="category-card" style="justify-content: center; padding: 32px; color: #4B5589; font-weight: 600;">
                        No categories found in database. Click "Add Category" to create one.
                    </div>
                <% } %>
            </div>
        </section>

        <!-- ========================================================== -->
        <!-- VIEW 2A: ADD CATEGORY FORM VIEW                            -->
        <!-- ========================================================== -->
        <section id="viewAddForm" class="hidden view-fade">
            <div class="page-header-left">
                <button type="button" onclick="switchView('list')" title="Back to Category List" class="btn-back-square">
                    <svg width="16" height="16" fill="none" stroke="currentColor" stroke-width="2.5" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" d="M15 19l-7-7 7-7"/>
                    </svg>
                </button>
                <div>
                    <h1 class="page-title">CATEGORY MANAGEMENT</h1>
                    <p class="page-subtitle">New Category</p>
                </div>
            </div>

            <div class="stepper-wrapper">
                <div class="stepper-track">
                    <div class="step-dot-active"></div>
                    <div class="stepper-line-inactive"></div>
                    <div class="step-dot-inactive"></div>
                </div>
                <div class="stepper-labels">
                    <div class="stepper-label-left">
                        <span class="stepper-label-text">add category<br>details</span>
                    </div>
                    <div class="stepper-label-right">
                        <span class="stepper-label-text">confirmation</span>
                    </div>
                </div>
            </div>

            <div class="periwinkle-card">
                <h2 class="form-card-heading">Add New Category</h2>

                <form id="addCategoryForm" onsubmit="submitAddForm(event)" novalidate>
                    <div class="form-group">
                        <label for="addCatNameInput" class="form-label">
                            Category Name <span class="required-star">*</span>
                        </label>
                        <input type="text" id="addCatNameInput" required placeholder="e.g. Technical Support" class="form-input-pill">
                        <p id="addNameErrorMsg" class="form-error-text hidden">Please enter a category name.</p>
                    </div>

                    <div class="form-group-lg">
                        <label for="addCatDescInput" class="form-label">
                            Category Description <span class="required-star">*</span>
                        </label>
                        <textarea id="addCatDescInput" rows="4" required placeholder="Enter category description..." class="form-textarea-rounded"></textarea>
                        <p id="addDescErrorMsg" class="form-error-text hidden">Please enter a category description.</p>
                    </div>

                    <div class="form-actions-row">
                        <button type="button" onclick="switchView('list')" class="btn-pill-outline">BACK</button>
                        <button type="submit" class="btn-pill-navy">NEXT</button>
                    </div>
                </form>
            </div>
        </section>

        <!-- ========================================================== -->
        <!-- VIEW 2B: EDIT CATEGORY FORM VIEW                           -->
        <!-- ========================================================== -->
        <section id="viewEditForm" class="hidden view-fade">
            <div class="page-header-left">
                <button type="button" onclick="switchView('list')" title="Back to Category List" class="btn-back-square">
                    <svg width="16" height="16" fill="none" stroke="currentColor" stroke-width="2.5" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" d="M15 19l-7-7 7-7"/>
                    </svg>
                </button>
                <div>
                    <h1 class="page-title">CATEGORY MANAGEMENT</h1>
                    <p class="page-subtitle">Edit Category</p>
                </div>
            </div>

            <div class="stepper-wrapper">
                <div class="stepper-track">
                    <div class="step-dot-active"></div>
                    <div class="stepper-line-inactive"></div>
                    <div class="step-dot-inactive"></div>
                </div>
                <div class="stepper-labels">
                    <div class="stepper-label-left">
                        <span class="stepper-label-text">edit category<br>details</span>
                    </div>
                    <div class="stepper-label-right">
                        <span class="stepper-label-text">confirmation</span>
                    </div>
                </div>
            </div>

            <div class="periwinkle-card">
                <h2 class="form-card-heading">Edit Category</h2>

                <form id="editCategoryForm" onsubmit="submitEditForm(event)" novalidate>
                    <input type="hidden" id="editCatIdHidden">
                    <input type="hidden" id="editCatDisplayIdHidden">

                    <div class="form-group">
                        <label for="editCatNameInput" class="form-label">
                            Category Name <span class="required-star">*</span>
                        </label>
                        <input type="text" id="editCatNameInput" required placeholder="e.g. Technical Support" class="form-input-pill">
                        <p id="editNameErrorMsg" class="form-error-text hidden">Please enter a category name.</p>
                    </div>

                    <div class="form-group-lg">
                        <label for="editCatDescInput" class="form-label">
                            Category Description <span class="required-star">*</span>
                        </label>
                        <textarea id="editCatDescInput" rows="4" required placeholder="Enter category description..." class="form-textarea-rounded"></textarea>
                        <p id="editDescErrorMsg" class="form-error-text hidden">Please enter a category description.</p>
                    </div>

                    <div class="form-actions-row">
                        <button type="button" onclick="switchView('list')" class="btn-pill-outline">BACK</button>
                        <button type="submit" class="btn-pill-navy">NEXT</button>
                    </div>
                </form>
            </div>
        </section>

        <!-- ========================================================== -->
        <!-- VIEW 3: CONFIRMATION VIEW (POST TO SERVLET)                -->
        <!-- ========================================================== -->
        <section id="viewConfirm" class="hidden view-fade">
            <div class="page-header-left">
                <button type="button" onclick="backFromConfirmation()" title="Back to Form" class="btn-back-square">
                    <svg width="16" height="16" fill="none" stroke="currentColor" stroke-width="2.5" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" d="M15 19l-7-7 7-7"/>
                    </svg>
                </button>
                <div>
                    <h1 class="page-title">CATEGORY MANAGEMENT</h1>
                    <p class="page-subtitle">Confirmation</p>
                </div>
            </div>

            <div class="stepper-wrapper">
                <div class="stepper-track">
                    <div class="step-dot-active"></div>
                    <div class="stepper-line-active"></div>
                    <div class="step-dot-active"></div>
                </div>
                <div class="stepper-labels">
                    <div class="stepper-label-left">
                        <span id="confirmStep1Label" class="stepper-label-text">add category<br>details</span>
                    </div>
                    <div class="stepper-label-right">
                        <span class="stepper-label-text">confirmation</span>
                    </div>
                </div>
            </div>

            <form action="<%= ctx %>/CategoryServlet" method="post" class="periwinkle-card">
                <input type="hidden" name="action" id="servletActionInput" value="add">
                <input type="hidden" name="categoryId" id="servletCatIdInput" value="">
                <input type="hidden" name="categoryName" id="servletCatNameInput" value="">
                <input type="hidden" name="categoryDesc" id="servletCatDescInput" value="">

                <h2 id="confirmCardHeading" class="modal-title">New Category</h2>
                <p style="font-size: 13px; color: #1e293b; margin: 4px 0 20px;">
                    Please review the category details before saving
                </p>

                <div class="review-box">
                    <h3 class="review-box-title">Category Details</h3>

                    <div>
                        <p class="review-field-label">Category ID</p>
                        <p id="reviewCatId" class="review-field-value"><%= esc(nextDisplayId) %></p>
                    </div>

                    <div>
                        <p class="review-field-label">Category Name</p>
                        <p id="reviewCatName" class="review-field-value">-</p>
                    </div>

                    <div>
                        <p class="review-field-label">Category Description</p>
                        <p id="reviewCatDesc" class="review-field-value">-</p>
                    </div>
                </div>

                <div class="form-actions-row">
                    <button type="button" onclick="backFromConfirmation()" class="btn-pill-outline">BACK</button>
                    <button type="submit" class="btn-pill-navy">CONFIRM</button>
                </div>
            </form>
        </section>

    </div>
</main>

<!-- DELETE CONFIRMATION MODAL -->
<div id="deleteModal" class="modal-backdrop hidden">
    <form action="<%= ctx %>/CategoryServlet" method="post" class="modal-card view-fade">
        <input type="hidden" name="action" value="delete">
        <input type="hidden" name="categoryId" id="deleteCatIdInput" value="">

        <div class="modal-header">
            <h3 class="modal-title">Delete Category</h3>
        </div>
        <div class="review-box" style="margin-bottom: 20px;">
            <p style="font-size: 13px; color: #1e293b; margin: 0; line-height: 1.6;">
                Are you sure you want to delete <strong id="deleteTargetName" style="color: var(--alpine-navy);">this category</strong>? This action cannot be undone.
            </p>
        </div>
        <div style="display: flex; justify-content: flex-end; gap: 12px;">
            <button type="button" onclick="closeDeleteModal()" class="btn-pill-outline">Cancel</button>
            <button type="submit" class="btn-pill-danger">Confirm Delete</button>
        </div>
    </form>
</div>

<script>
    let currentMode = 'add';
    const defaultNextDisplayId = '<%= jsEsc(nextDisplayId) %>';

    function switchView(viewName) {
        document.getElementById('viewList').classList.toggle('hidden', viewName !== 'list');
        document.getElementById('viewAddForm').classList.toggle('hidden', viewName !== 'add');
        document.getElementById('viewEditForm').classList.toggle('hidden', viewName !== 'edit');
        document.getElementById('viewConfirm').classList.toggle('hidden', viewName !== 'confirm');
        window.scrollTo({ top: 0, behavior: 'smooth' });
    }

    function openAddView() {
        currentMode = 'add';
        document.getElementById('addCatNameInput').value = '';
        document.getElementById('addCatDescInput').value = '';
        document.getElementById('addNameErrorMsg').classList.add('hidden');
        document.getElementById('addDescErrorMsg').classList.add('hidden');
        switchView('add');
    }

    function submitAddForm(event) {
        event.preventDefault();
        const nameVal = document.getElementById('addCatNameInput').value.trim();
        const descVal = document.getElementById('addCatDescInput').value.trim();
        const nameErr = document.getElementById('addNameErrorMsg');
        const descErr = document.getElementById('addDescErrorMsg');

        nameErr.classList.toggle('hidden', nameVal !== '');
        descErr.classList.toggle('hidden', descVal !== '');
        if (!nameVal || !descVal) return;

        currentMode = 'add';
        document.getElementById('servletActionInput').value = 'add';
        document.getElementById('servletCatIdInput').value = '';
        document.getElementById('servletCatNameInput').value = nameVal;
        document.getElementById('servletCatDescInput').value = descVal;

        document.getElementById('confirmStep1Label').innerHTML = 'add category<br>details';
        document.getElementById('confirmCardHeading').textContent = 'New Category';
        document.getElementById('reviewCatId').textContent = defaultNextDisplayId;
        document.getElementById('reviewCatName').textContent = nameVal;
        document.getElementById('reviewCatDesc').textContent = descVal;

        switchView('confirm');
    }

    function openEditViewFromDataset(btn) {
        currentMode = 'edit';
        document.getElementById('editCatIdHidden').value = btn.dataset.id;
        document.getElementById('editCatDisplayIdHidden').value = btn.dataset.displayId;
        document.getElementById('editCatNameInput').value = btn.dataset.name;
        document.getElementById('editCatDescInput').value = btn.dataset.desc;
        document.getElementById('editNameErrorMsg').classList.add('hidden');
        document.getElementById('editDescErrorMsg').classList.add('hidden');
        switchView('edit');
    }

    function submitEditForm(event) {
        event.preventDefault();
        const realIdVal = document.getElementById('editCatIdHidden').value;
        const displayIdVal = document.getElementById('editCatDisplayIdHidden').value;
        const nameVal = document.getElementById('editCatNameInput').value.trim();
        const descVal = document.getElementById('editCatDescInput').value.trim();
        const nameErr = document.getElementById('editNameErrorMsg');
        const descErr = document.getElementById('editDescErrorMsg');

        nameErr.classList.toggle('hidden', nameVal !== '');
        descErr.classList.toggle('hidden', descVal !== '');
        if (!nameVal || !descVal) return;

        currentMode = 'edit';
        document.getElementById('servletActionInput').value = 'edit';
        document.getElementById('servletCatIdInput').value = realIdVal; // ID sebenar ke PostgreSQL
        document.getElementById('servletCatNameInput').value = nameVal;
        document.getElementById('servletCatDescInput').value = descVal;

        document.getElementById('confirmStep1Label').innerHTML = 'edit category<br>details';
        document.getElementById('confirmCardHeading').textContent = 'Update Category';
        document.getElementById('reviewCatId').textContent = displayIdVal; // Paparan CAT001, CAT002
        document.getElementById('reviewCatName').textContent = nameVal;
        document.getElementById('reviewCatDesc').textContent = descVal;

        switchView('confirm');
    }

    function backFromConfirmation() {
        switchView(currentMode === 'edit' ? 'edit' : 'add');
    }

    function openDeleteModalFromDataset(btn) {
        document.getElementById('deleteCatIdInput').value = btn.dataset.id; // ID sebenar ke PostgreSQL
        document.getElementById('deleteTargetName').textContent = btn.dataset.name + ' (' + btn.dataset.displayId + ')';
        document.getElementById('deleteModal').classList.remove('hidden');
    }

    function closeDeleteModal() {
        document.getElementById('deleteModal').classList.add('hidden');
    }
</script>
</body>
</html>