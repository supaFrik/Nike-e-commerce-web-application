package vn.demo.nike.features.export.controller;

import jakarta.servlet.http.HttpServletResponse;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpHeaders;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import vn.demo.nike.features.export.core.ExcelWorkbookFactory;
import vn.demo.nike.features.export.service.AdminDashboardExportService;
import vn.demo.nike.features.export.service.AdminOrderExportService;
import vn.demo.nike.features.export.service.AdminProductExportService;

import java.io.IOException;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.Arrays;
import java.util.LinkedHashSet;
import java.util.Set;
import java.util.stream.Collectors;

@RestController
@RequiredArgsConstructor
@RequestMapping("/admin/api/export")
@PreAuthorize("hasAnyRole('ADMIN', 'MANAGER', 'SUPPORT')")
public class AdminExportController {

    private static final DateTimeFormatter FILE_TS = DateTimeFormatter.ofPattern("yyyyMMdd-HHmm");
    private static final DateTimeFormatter FILE_DAY = DateTimeFormatter.ofPattern("yyyyMMdd");

    private final AdminProductExportService productExportService;
    private final AdminDashboardExportService dashboardExportService;
    private final AdminOrderExportService orderExportService;

    @GetMapping("/products.xlsx")
    public void exportProducts(
            @RequestParam(required = false) String status,
            @RequestParam(required = false) String category,
            @RequestParam(required = false) String q,
            @RequestParam(required = false) String ids,
            HttpServletResponse response
    ) throws IOException {
        String filename = "nike-direct-products-" + LocalDateTime.now().format(FILE_TS) + ".xlsx";
        prepareXlsxHeaders(response, filename);
        productExportService.exportProductsXlsx(status, category, q, parseIds(ids), response.getOutputStream());
    }

    @GetMapping("/dashboard.xlsx")
    public void exportDashboard(
            @RequestParam(defaultValue = "30d") String range,
            HttpServletResponse response
    ) throws IOException {
        String safeRange = range != null ? range.replaceAll("[^a-zA-Z0-9_-]", "") : "30d";
        if (safeRange.isBlank()) safeRange = "30d";
        String filename = "nike-direct-dashboard-" + safeRange + "-" + LocalDateTime.now().format(FILE_DAY) + ".xlsx";
        prepareXlsxHeaders(response, filename);
        dashboardExportService.exportDashboardXlsx(safeRange, response.getOutputStream());
    }

    @GetMapping("/orders.xlsx")
    public void exportOrders(
            @RequestParam(required = false) String status,
            @RequestParam(required = false) String q,
            @RequestParam(required = false) String ids,
            HttpServletResponse response
    ) throws IOException {
        String filename = "nike-direct-orders-" + LocalDateTime.now().format(FILE_TS) + ".xlsx";
        prepareXlsxHeaders(response, filename);
        orderExportService.exportOrdersXlsx(status, q, parseIds(ids), response.getOutputStream());
    }

    private void prepareXlsxHeaders(HttpServletResponse response, String filename) {
        response.setContentType(ExcelWorkbookFactory.XLSX_CONTENT_TYPE);
        response.setHeader(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename=\"" + filename + "\"");
        response.setHeader(HttpHeaders.CACHE_CONTROL, "no-store, no-cache, must-revalidate");
        response.setHeader("X-Content-Type-Options", "nosniff");
    }

    private Set<Long> parseIds(String rawIds) {
        if (rawIds == null || rawIds.isBlank()) {
            return Set.of();
        }
        return Arrays.stream(rawIds.split(","))
                .map(String::trim)
                .filter(s -> !s.isBlank())
                .map(s -> {
                    try {
                        return Long.parseLong(s);
                    } catch (NumberFormatException ex) {
                        return null;
                    }
                })
                .filter(id -> id != null && id > 0)
                .collect(Collectors.toCollection(LinkedHashSet::new));
    }
}
