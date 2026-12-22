<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*" %>
<%@ page import="java.lang.reflect.Method" %>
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

public String getProp(Object obj, String... getterNames) {
    if (obj == null) return "";
    for (String getterName : getterNames) {
        try {
            Method m = obj.getClass().getMethod(getterName);
            Object res = m.invoke(obj);
            if (res != null && !String.valueOf(res).trim().isEmpty()) {
                return String.valueOf(res).trim();
            }
        } catch (Exception ignored) { }
    }
    return "";
}
%>
<%
    request.setCharacterEncoding("UTF-8");
    String ctx = request.getContextPath();

    // 1. Sahkan sesi pengguna
    if (session == null || session.getAttribute("username") == null) {
        response.sendRedirect(ctx + "/login.jsp");
        return;
    }

    // 2. Pastikan halaman sentiasa melalui CategoryServlet untuk data sebenar
    @SuppressWarnings("unchecked")
    List<Object> categoryList = (List<Object>) request.getAttribute("categoryList");
    if (categoryList == null) {
        response.sendRedirect(ctx + "/CategoryServlet");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Alpine Software Solutions - Staff Category Management</title>
    <link rel="stylesheet" type="text/css" href="<%= ctx %>/css/companyPackage.css">
    <link rel="stylesheet" type="text/css" href="<%= ctx %>/css/category.css?v=<%= System.currentTimeMillis() %>">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">
    <style>
        /* Matikan semua pergerakan & hover effect pada card kategori */
        .alpine-container .category-card,
        .alpine-container .category-card:hover,
        .alpine-container .category-card:focus,
        .alpine-container .category-card:active {
            transform: none !important;
            -webkit-transform: none !important;
            transition: none !important;
            -webkit-transition: none !important;
            animation: none !important;
            top: auto !important;
            margin-top: 0 !important;
            cursor: default !important;
        }
    </style>
</head>
<body>

    <jsp:include page="/includes/sidebar.jsp">
        <jsp:param name="activeMenu" value="category" />
    </jsp:include>

<main class="main-content">
    <div class="alpine-container view-fade">

        <!-- Top Header Row -->
        <div class="page-header-row" style="margin-bottom: 1.5rem;">
            <div>
                <h1 class="page-title">CATEGORY MANAGEMENT</h1>
                <p class="page-subtitle staff">Browse support request categories (View Only)</p>
            </div>
        </div>

        <!-- Search Filter Row -->
        <div class="search-bar-row">
            <div class="search-input-wrap">
                <span class="search-icon">
                    <svg width="16" height="16" fill="none" stroke="currentColor" stroke-width="2.3" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" d="M21 21l-4.35-4.35M17 10.5a6.5 6.5 0 11-13 0 6.5 6.5 0 0113 0z"/>
                    </svg>
                </span>
                <input
                    type="text"
                    id="searchInput"
                    oninput="filterCategories()"
                    placeholder="Search category ID, name"
                    aria-label="Search category ID, name"
                    class="search-input-white"
                >
                <button
                    type="button"
                    id="clearSearchBtn"
                    onclick="resetSearch()"
                    title="Clear search"
                    class="search-clear-btn hidden"
                >
                    <svg width="16" height="16" fill="none" stroke="currentColor" stroke-width="2.2" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" d="M6 18L18 6M6 6l12 12"/>
                    </svg>
                </button>
            </div>
        </div>

        <!-- Category Cards Container (Urutan Paparan CAT-1, CAT-2, ...) -->
        <div id="categoryListContainer" class="category-list">
            <% if (!categoryList.isEmpty()) {
                int displayNo = 1;
                for (Object cat : categoryList) {
                    String cId   = getProp(cat, "getCategoryID", "getCategoryId");
                    String cName = getProp(cat, "getCategoryName");
                    String cDesc = getProp(cat, "getCategoryDescription", "getCategoryDesc");
                    String badgeLabel = "CAT-" + (displayNo++);
                    String searchAttr = (badgeLabel + " " + cId + " " + cName + " " + cDesc).toLowerCase();
            %>
                <article class="category-card" data-search="<%= esc(searchAttr) %>">
                    <div class="category-card-left">
                        <h2 class="category-card-title"><%= esc(cName) %></h2>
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
                            onclick="openDetailModalFromDataset(this)"
                            class="btn-view-details">
                            <span>VIEW DETAILS</span>
                        </button>
                    </div>
                </article>
            <%  }
               } else { %>
                <div class="empty-state-box" style="display: block;">
                    <p style="font-size: 14px; font-weight: 700; color: var(--alpine-navy); margin: 0;">No categories available</p>
                    <p style="font-size: 13px; color: var(--alpine-muted-indigo); margin: 4px 0 0;">No support request categories were found in the database.</p>
                </div>
            <% } %>

            <!-- Empty Search State -->
            <div id="emptySearchState" class="empty-state-box hidden">
                <p style="font-size: 14px; font-weight: 700; color: var(--alpine-navy); margin: 0;">No matching categories found</p>
                <p style="font-size: 13px; color: var(--alpine-muted-indigo); margin: 4px 0 16px;">Try searching with a different category ID, name, or keyword.</p>
                <button type="button" onclick="resetSearch()" class="btn-view-details">Clear Search</button>
            </div>
        </div>

    </div>
</main>

<!-- CATEGORY DETAILS MODAL (VIEW ONLY) -->
<div id="detailModal" class="modal-backdrop hidden" onclick="handleBackdropClick(event)">
    <div class="modal-card view-fade" role="dialog" aria-modal="true" aria-labelledby="modalTitle">
        <div class="modal-header">
            <h2 id="modalTitle" class="modal-title">Category Details</h2>
            <button type="button" onclick="closeDetailModal()" aria-label="Close details modal" class="modal-close-icon">
                <svg width="16" height="16" fill="none" stroke="currentColor" stroke-width="2.4" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" d="M6 18L18 6M6 6l12 12"/>
                </svg>
            </button>
        </div>

        <div class="review-box" style="margin-bottom: 20px;">
            <div>
                <p class="review-field-label">Category ID</p>
                <span id="modalCatCode" class="category-id-badge">-</span>
            </div>

            <div style="border-top: 1px solid rgba(41, 38, 120, 0.16); padding-top: 12px;">
                <p class="review-field-label">Category Name</p>
                <p id="modalCatName" class="review-field-value">-</p>
            </div>

            <div style="border-top: 1px solid rgba(41, 38, 120, 0.16); padding-top: 12px;">
                <p class="review-field-label">Full Description</p>
                <p id="modalCatDesc" class="review-field-value" style="font-size: 13px; font-weight: 500;">-</p>
            </div>
        </div>

        <div style="display: flex; justify-content: flex-end;">
            <button type="button" onclick="closeDetailModal()" class="btn-pill-navy">CLOSE</button>
        </div>
    </div>
</div>

<script>
    function filterCategories() {
        const query = document.getElementById('searchInput').value.trim().toLowerCase();
        const clearBtn = document.getElementById('clearSearchBtn');
        const cards = document.querySelectorAll('.category-card');
        let visibleCount = 0;

        clearBtn.classList.toggle('hidden', query.length === 0);

        cards.forEach(card => {
            const haystack = card.dataset.search || '';
            const match = haystack.includes(query);
            card.classList.toggle('hidden', !match);
            if (match) visibleCount++;
        });

        const emptySearchEl = document.getElementById('emptySearchState');
        if (cards.length > 0) {
            emptySearchEl.classList.toggle('hidden', visibleCount > 0);
        }
    }

    function resetSearch() {
        document.getElementById('searchInput').value = '';
        filterCategories();
    }

    function openDetailModalFromDataset(btn) {
        document.getElementById('modalCatCode').textContent = btn.dataset.displayId;
        document.getElementById('modalCatName').textContent = btn.dataset.name;
        document.getElementById('modalCatDesc').textContent = btn.dataset.desc;
        document.getElementById('detailModal').classList.remove('hidden');
    }

    function closeDetailModal() {
        document.getElementById('detailModal').classList.add('hidden');
    }

    function handleBackdropClick(event) {
        if (event.target.id === 'detailModal') {
            closeDetailModal();
        }
    }

    document.addEventListener('keydown', (e) => {
        if (e.key === 'Escape') {
            closeDetailModal();
        }
    });
</script>
</body>
</html>