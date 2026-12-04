<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List" %>
<%@ page import="java.lang.reflect.Method" %>
<%!
// Escape text for HTML body and HTML attribute values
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

// Escape text for use inside a single-quoted JavaScript string in a <script> block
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

// Read a getter (e.g. "getCategoryName") from the Category bean by reflection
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
String staffUsername = session.getAttribute("username") != null
? String.valueOf(session.getAttribute("username"))
: "STAFF_CHAQI";

List<?> categoryList = (List<?>) request.getAttribute("categoryList");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Alpine Software Solutions - Staff Category Management</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/category.css">
</head>
<body>
<!-- ================================================================== -->
<!-- PERSISTENT FIXED LEFT SIDEBAR                                      -->
<!-- ================================================================== -->
<aside class="alpine-sidebar">
    <div>
        <!-- Brand Header -->
        <div class="alpine-brand">
            <div class="alpine-brand-logo">
                <span class="alpine-brand-title">ALPINE</span>
                <svg class="alpine-brand-swoosh" viewBox="0 0 36 16" fill="none">
                    <path d="M2 13C9 6 20 5 32 9" stroke="#f97316" stroke-width="2.5" stroke-linecap="round"/>
                </svg>
            </div>
            <p class="alpine-brand-subtitle">SOFTWARE SOLUTIONS</p>
        </div>

        <!-- Staff Sidebar Navigation Links -->
        <nav class="alpine-nav" aria-label="Staff Sidebar Navigation">
            <a href="${pageContext.request.contextPath}/StaffDashboardServlet" class="alpine-nav-link">DASHBOARD</a>
            <a href="${pageContext.request.contextPath}/StaffCompanyServlet" class="alpine-nav-link">COMPANY<br>MANAGEMENT</a>
            <a href="${pageContext.request.contextPath}/StaffServiceRequestServlet" class="alpine-nav-link">SERVICE<br>REQUEST</a>
            <a href="${pageContext.request.contextPath}/CategoryStaffServlet" onclick="resetSearch(); return false;" class="alpine-nav-link active">CATEGORY</a>
            <a href="${pageContext.request.contextPath}/StaffPackageServlet" class="alpine-nav-link">PACKAGE</a>
            <a href="${pageContext.request.contextPath}/StaffListServlet" class="alpine-nav-link">STAFF</a>
        </nav>
    </div>

    <!-- Bottom Staff Profile Card -->
    <div class="alpine-profile-wrapper">
        <div class="alpine-profile-card">
            <div class="alpine-profile-avatar">
                <svg fill="currentColor" viewBox="0 0 20 20">
                    <path fill-rule="evenodd" d="M10 9a3 3 0 100-6 3 3 0 000 6zm-7 9a7 7 0 1114 0H3z" clip-rule="evenodd"/>
                </svg>
            </div>
            <div class="alpine-profile-info">
                <p class="alpine-profile-name"><%= esc(staffUsername) %></p>
                <p class="alpine-profile-role">Staff Account &bull;<br>Profile</p>
            </div>
        </div>
    </div>
</aside>

<!-- ================================================================== -->
<!-- MAIN CONTENT AREA                                                  -->
<!-- ================================================================== -->
<main class="alpine-main">
    <div class="alpine-container view-fade">

        <!-- Top Header Row -->
        <div class="page-header-row" style="margin-bottom: 1.5rem;">
            <div>
                <h1 class="page-title">CATEGORY MANAGEMENT</h1>
                <p class="page-subtitle staff">Browse support request categories</p>
            </div>
        </div>

        <!-- Search Filter Row (White Background) -->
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

        <!-- Category Cards Container -->
        <div id="categoryListContainer" class="category-list">
            <% if (categoryList != null && !categoryList.isEmpty()) {
                for (Object cat : categoryList) {
                    String cId = getProp(cat, "getCategoryID");
                    String cName = getProp(cat, "getCategoryName");
                    String cDesc = getProp(cat, "getCategoryDesc");
                    String searchAttr = (cId + " " + cName + " " + cDesc).toLowerCase();
            %>
                <article class="category-card" data-search="<%= esc(searchAttr) %>">
                    <div class="category-card-left">
                        <h2 class="category-card-title"><%= esc(cName) %></h2>
                        <span class="category-id-badge"><%= esc(cId) %></span>
                    </div>

                    <div class="category-card-divider"></div>

                    <div class="category-card-desc">
                        <%= esc(cDesc) %>
                    </div>

                    <div class="category-card-actions">
                        <button type="button"
                            data-id="<%= esc(cId) %>"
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
                <!-- Default Sample Data jika dibuka terus tanpa Servlet -->
                <article class="category-card" data-search="cat001 technical support issue related to system errors, bugs and technical problem">
                    <div class="category-card-left">
                        <h2 class="category-card-title">Technical Support</h2>
                        <span class="category-id-badge">CAT001</span>
                    </div>
                    <div class="category-card-divider"></div>
                    <div class="category-card-desc">Issue related to system errors, bugs and technical problem</div>
                    <div class="category-card-actions">
                        <button type="button" data-id="CAT001" data-name="Technical Support" data-desc="Issue related to system errors, bugs and technical problem" onclick="openDetailModalFromDataset(this)" class="btn-view-details">
                            <span>VIEW DETAILS</span>
                        </button>
                    </div>
                </article>

                <article class="category-card" data-search="cat002 installation request for software installation and setup">
                    <div class="category-card-left">
                        <h2 class="category-card-title">Installation</h2>
                        <span class="category-id-badge">CAT002</span>
                    </div>
                    <div class="category-card-divider"></div>
                    <div class="category-card-desc">Request for software installation and setup</div>
                    <div class="category-card-actions">
                        <button type="button" data-id="CAT002" data-name="Installation" data-desc="Request for software installation and setup" onclick="openDetailModalFromDataset(this)" class="btn-view-details">
                            <span>VIEW DETAILS</span>
                        </button>
                    </div>
                </article>

                <article class="category-card" data-search="cat003 account issues questions or issues related to payments and invoices">
                    <div class="category-card-left">
                        <h2 class="category-card-title">Account Issues</h2>
                        <span class="category-id-badge">CAT003</span>
                    </div>
                    <div class="category-card-divider"></div>
                    <div class="category-card-desc">Questions or issues related to payments and invoices</div>
                    <div class="category-card-actions">
                        <button type="button" data-id="CAT003" data-name="Account Issues" data-desc="Questions or issues related to payments and invoices" onclick="openDetailModalFromDataset(this)" class="btn-view-details">
                            <span>VIEW DETAILS</span>
                        </button>
                    </div>
                </article>

                <article class="category-card" data-search="cat004 general inquiry general questions about product and services">
                    <div class="category-card-left">
                        <h2 class="category-card-title">General Inquiry</h2>
                        <span class="category-id-badge">CAT004</span>
                    </div>
                    <div class="category-card-divider"></div>
                    <div class="category-card-desc">General questions about product and services</div>
                    <div class="category-card-actions">
                        <button type="button" data-id="CAT004" data-name="General Inquiry" data-desc="General questions about product and services" onclick="openDetailModalFromDataset(this)" class="btn-view-details">
                            <span>VIEW DETAILS</span>
                        </button>
                    </div>
                </article>
            <% } %>

            <!-- Empty Search State -->
            <div id="emptySearchState" class="empty-state-box hidden">
                <p style="font-size: 1rem; font-weight: 700; color: var(--alpine-navy); margin: 0;">No matching categories found</p>
                <p style="font-size: 0.875rem; color: var(--alpine-muted-indigo); margin: 0.25rem 0 1rem;">Try searching with a different category ID, name, or keyword.</p>
                <button type="button" onclick="resetSearch()" class="btn-view-details">Clear Search</button>
            </div>
        </div>

    </div>
</main>

<!-- ================================================================== -->
<!-- CATEGORY DETAILS MODAL (CLOSE BUTTON ONLY)                         -->
<!-- ================================================================== -->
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

        <div class="review-box" style="margin-bottom: 1.5rem;">
            <div>
                <p class="review-field-label">Category ID</p>
                <span id="modalCatCode" class="category-id-badge">CAT001</span>
            </div>

            <div style="border-top: 1px solid #e0e7ff; padding-top: 0.75rem;">
                <p class="review-field-label">Category Name</p>
                <p id="modalCatName" class="review-field-value">-</p>
            </div>

            <div style="border-top: 1px solid #e0e7ff; padding-top: 0.75rem;">
                <p class="review-field-label">Full Description</p>
                <p id="modalCatDesc" class="review-field-value" style="font-size: 0.875rem; font-weight: 500;">-</p>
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

        document.getElementById('emptySearchState').classList.toggle('hidden', visibleCount > 0);
    }

    function resetSearch() {
        document.getElementById('searchInput').value = '';
        filterCategories();
    }

    function openDetailModalFromDataset(btn) {
        document.getElementById('modalCatCode').textContent = btn.dataset.id;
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