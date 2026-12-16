package controller;

import model.Category;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.util.ArrayList;
import java.util.List;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

@WebServlet(urlPatterns = {"/CategoryServlet", "/CategoryStaffServlet"})
public class CategoryServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private static final String MICROSERVICE_URL = "https://alpine-category-3c33048af7cd.herokuapp.com/api/categories";

    private final HttpClient httpClient = HttpClient.newBuilder()
            .connectTimeout(Duration.ofSeconds(15))
            .build();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("username") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        List<Category> categoryList = fetchCategoriesFromHeroku();
        int nextId = categoryList.stream()
                .mapToInt(Category::getCategoryID)
                .max()
                .orElse(0) + 1;

        request.setAttribute("categoryList", categoryList);
        request.setAttribute("nextCategoryId", nextId);

        boolean canManage = AuthServlet.isAdminLevel3(session)
                && !request.getServletPath().equalsIgnoreCase("/CategoryStaffServlet");

        String target = canManage
                ? resolveJspPath(request, "/Admin/category.jsp", "/admin/category.jsp")
                : resolveJspPath(request, "/Staff/category.jsp", "/staff/category.jsp");

        request.getRequestDispatcher(target).forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("username") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        if (!AuthServlet.isAdminLevel3(session)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Only Level 3 Admin can modify categories.");
            return;
        }

        String action = request.getParameter("action");

        if ("add".equals(action)) {
            String name = request.getParameter("categoryName");
            String desc = request.getParameter("categoryDesc");

            if (name != null && !name.trim().isEmpty()) {
                if (sendJsonToHeroku(MICROSERVICE_URL, "POST", name.trim(), desc != null ? desc.trim() : "")) {
                    session.setAttribute("successMessage", "Category added successfully via Microservice!");
                }
            }

        } else if ("edit".equals(action)) {
            String idParam = request.getParameter("categoryId");
            String name = request.getParameter("categoryName");
            String desc = request.getParameter("categoryDesc");

            if (idParam != null && idParam.matches("\\d+") && name != null && !name.trim().isEmpty()) {
                String putUrl = MICROSERVICE_URL + "/" + idParam;
                if (sendJsonToHeroku(putUrl, "PUT", name.trim(), desc != null ? desc.trim() : "")) {
                    session.setAttribute("successMessage", "Category updated successfully via Microservice!");
                }
            }

        } else if ("delete".equals(action)) {
            String idParam = request.getParameter("categoryId");
            if (idParam != null && idParam.matches("\\d+")) {
                if (deleteFromHeroku(MICROSERVICE_URL + "/" + idParam)) {
                    session.setAttribute("successMessage", "Category deleted successfully via Microservice!");
                }
            }
        }

        response.sendRedirect(request.getContextPath() + "/CategoryServlet");
    }

    // 1. GET: Tarik senarai JSON kategori dari Heroku dan tukar kepada List<Category>
    private List<Category> fetchCategoriesFromHeroku() {
        List<Category> list = new ArrayList<>();
        try {
            HttpRequest req = HttpRequest.newBuilder()
                    .uri(URI.create(MICROSERVICE_URL))
                    .timeout(Duration.ofSeconds(20))
                    .header("Accept", "application/json")
                    .GET()
                    .build();

            HttpResponse<String> res = httpClient.send(req, HttpResponse.BodyHandlers.ofString(StandardCharsets.UTF_8));
            if (res.statusCode() >= 200 && res.statusCode() < 300) {
                list = parseCategoriesJson(res.body());
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    // 2. POST & PUT: Hantar data JSON kategori ke Heroku
    private boolean sendJsonToHeroku(String targetUrl, String method, String name, String desc) {
        try {
            String jsonBody = String.format(
                    "{\"name\":\"%s\",\"description\":\"%s\",\"status\":\"ACTIVE\"}",
                    escapeJson(name),
                    escapeJson(desc)
            );

            HttpRequest req = HttpRequest.newBuilder()
                    .uri(URI.create(targetUrl))
                    .timeout(Duration.ofSeconds(20))
                    .header("Content-Type", "application/json")
                    .method(method, HttpRequest.BodyPublishers.ofString(jsonBody, StandardCharsets.UTF_8))
                    .build();

            HttpResponse<String> res = httpClient.send(req, HttpResponse.BodyHandlers.ofString(StandardCharsets.UTF_8));
            return res.statusCode() >= 200 && res.statusCode() < 300;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // 3. DELETE: Hantar permintaan DELETE ke Heroku
    private boolean deleteFromHeroku(String targetUrl) {
        try {
            HttpRequest req = HttpRequest.newBuilder()
                    .uri(URI.create(targetUrl))
                    .timeout(Duration.ofSeconds(20))
                    .DELETE()
                    .build();

            HttpResponse<String> res = httpClient.send(req, HttpResponse.BodyHandlers.ofString(StandardCharsets.UTF_8));
            return res.statusCode() >= 200 && res.statusCode() < 300;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // Huraikan JSON array daripada Spring Boot kepada objek model.Category
    private List<Category> parseCategoriesJson(String json) {
        List<Category> categories = new ArrayList<>();
        if (json == null || json.isBlank()) return categories;

        Pattern objPattern = Pattern.compile("\\{[^{}]*\\}");
        Matcher objMatcher = objPattern.matcher(json);

        while (objMatcher.find()) {
            String objStr = objMatcher.group();
            String idStr = extractJsonField(objStr, "id");
            String name = extractJsonField(objStr, "name");
            String desc = extractJsonField(objStr, "description");
            String status = extractJsonField(objStr, "status");

            if (!idStr.isEmpty() && idStr.matches("\\d+") && !"INACTIVE".equalsIgnoreCase(status)) {
                Category c = new Category();
                c.setCategoryID(Integer.parseInt(idStr));
                c.setCategoryName(unescapeJson(name));
                c.setCategoryDesc(unescapeJson(desc));
                categories.add(c);
            }
        }
        return categories;
    }

    private String extractJsonField(String jsonObj, String field) {
        Pattern strPattern = Pattern.compile("\"" + field + "\"\\s*:\\s*\"((?:\\\\.|[^\"\\\\])*)\"");
        Matcher strMatcher = strPattern.matcher(jsonObj);
        if (strMatcher.find()) {
            return strMatcher.group(1);
        }
        Pattern numPattern = Pattern.compile("\"" + field + "\"\\s*:\\s*(\\d+)");
        Matcher numMatcher = numPattern.matcher(jsonObj);
        if (numMatcher.find()) {
            return numMatcher.group(1);
        }
        return "";
    }

    private String escapeJson(String val) {
        if (val == null) return "";
        return val.replace("\\", "\\\\")
                  .replace("\"", "\\\"")
                  .replace("\n", "\\n")
                  .replace("\r", "\\r");
    }

    private String unescapeJson(String val) {
        if (val == null) return "";
        return val.replace("\\\"", "\"")
                  .replace("\\\\", "\\")
                  .replace("\\n", "\n")
                  .replace("\\r", "\r");
    }

    private String resolveJspPath(HttpServletRequest request, String primaryPath, String fallbackPath) {
        try {
            if (getServletContext().getResource(primaryPath) != null) {
                return primaryPath;
            }
            if (getServletContext().getResource(fallbackPath) != null) {
                return fallbackPath;
            }
        } catch (Exception ignored) {
        }
        return primaryPath;
    }
}