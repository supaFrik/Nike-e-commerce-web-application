package vn.demo.nike.features.export.service;

import lombok.RequiredArgsConstructor;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.xssf.streaming.SXSSFSheet;
import org.apache.poi.xssf.streaming.SXSSFWorkbook;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.demo.nike.features.admin.page.dto.response.AdminDashboardResponse;
import vn.demo.nike.features.admin.page.service.AdminPageDataService;
import vn.demo.nike.features.export.core.ExcelWorkbookFactory;
import vn.demo.nike.features.order.entity.Order;
import vn.demo.nike.features.order.enums.OrderStatus;
import vn.demo.nike.features.order.repository.OrderRepository;
import vn.demo.nike.features.order.service.OrderDisplayFormatter;

import java.io.IOException;
import java.io.OutputStream;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.YearMonth;
import java.time.format.DateTimeFormatter;
import java.util.*;

@Service
@RequiredArgsConstructor
public class AdminDashboardExportService {

    private static final DateTimeFormatter TS_FMT = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");
    private static final DateTimeFormatter DAY_FMT = DateTimeFormatter.ofPattern("dd/MM/yyyy");
    private static final DateTimeFormatter MONTH_FMT = DateTimeFormatter.ofPattern("MM/yyyy");

    private final AdminPageDataService adminPageDataService;
    private final OrderRepository orderRepository;

    @Transactional(readOnly = true)
    public void exportDashboardXlsx(String range, OutputStream out) throws IOException {
        String normalizedRange = normalizeRange(range);
        AdminDashboardResponse dashboard = adminPageDataService.getDashboard();
        List<Order> allOrders = orderRepository.findAll(Sort.by(Sort.Direction.DESC, "createDate"));

        SXSSFWorkbook workbook = ExcelWorkbookFactory.createStreamingWorkbook();
        ExcelWorkbookFactory.Styles styles = ExcelWorkbookFactory.createStyles(workbook);

        writeKpiSheet(workbook, styles, dashboard, normalizedRange);
        writeTrendSheet(workbook, styles, allOrders, normalizedRange);
        writeRegionSheet(workbook, styles, allOrders);
        writeOrdersAndTopProductsSheet(workbook, styles, dashboard, allOrders);

        ExcelWorkbookFactory.writeAndDispose(workbook, out);
    }

    private void writeKpiSheet(
            SXSSFWorkbook workbook,
            ExcelWorkbookFactory.Styles styles,
            AdminDashboardResponse dashboard,
            String range
    ) {
        SXSSFSheet sheet = ExcelWorkbookFactory.createSheetWithHeader(
                workbook,
                "Tổng quan KPI",
                new String[]{"Chỉ số (KPI)", "Giá trị", "Đơn vị / Ghi chú"},
                new int[]{34, 24, 34},
                styles
        );

        BigDecimal netRevenue = dashboard.netRevenue() != null ? dashboard.netRevenue() : BigDecimal.ZERO;
        BigDecimal totalRevenue = dashboard.totalRevenue() != null ? dashboard.totalRevenue() : BigDecimal.ZERO;
        long totalOrders = dashboard.orderCount();
        BigDecimal aov = totalOrders > 0
                ? netRevenue.divide(BigDecimal.valueOf(totalOrders), 0, RoundingMode.HALF_UP)
                : BigDecimal.ZERO;

        int r = 1;
        addTextMetric(sheet, r++, "Kỳ báo cáo", formatRangeLabel(range), "Xuất lúc " + LocalDateTime.now().format(TS_FMT), styles);
        addCurrencyMetric(sheet, r++, "Doanh thu thuần (Net Revenue)", netRevenue, "VND (đơn hợp lệ)", styles);
        addCurrencyMetric(sheet, r++, "Tổng doanh thu (Gross Revenue)", totalRevenue, "VND (tất cả đơn)", styles);
        addCurrencyMetric(sheet, r++, "Giá trị đơn trung bình (AOV)", aov, "VND / đơn", styles);
        addIntMetric(sheet, r++, "Tổng đơn hàng", totalOrders, "đơn", styles);
        addIntMetric(sheet, r++, "Đơn chờ xử lý / thanh toán", dashboard.pendingOrdersCount(), "đơn", styles);
        addIntMetric(sheet, r++, "Tổng sản phẩm trong kho", dashboard.productCount(), "sản phẩm", styles);
        addIntMetric(sheet, r++, "Tổng số lượng tồn kho", dashboard.totalStockCount(), "đôi / chiếc", styles);
        addIntMetric(sheet, r++, "Sản phẩm sắp hết hàng", dashboard.lowStockProductCount(), "sản phẩm (<= 10)", styles);

        if (dashboard.ordersByStatus() != null) {
            r++;
            Row sep = sheet.createRow(r++);
            ExcelWorkbookFactory.writeText(sep, 0, "PHÂN BỔ TRẠNG THÁI ĐƠN HÀNG", styles.header());
            ExcelWorkbookFactory.writeText(sep, 1, "Số lượng", styles.header());
            ExcelWorkbookFactory.writeText(sep, 2, "Trạng thái", styles.header());

            for (Map.Entry<String, Long> entry : dashboard.ordersByStatus().entrySet()) {
                String label = entry.getKey();
                try {
                    label = OrderDisplayFormatter.formatAdminOrderStatus(OrderStatus.valueOf(entry.getKey()));
                } catch (IllegalArgumentException ignored) {
                }
                addIntMetric(sheet, r++, label, entry.getValue() != null ? entry.getValue() : 0L, entry.getKey(), styles);
            }
        }
    }

    private void writeTrendSheet(
            SXSSFWorkbook workbook,
            ExcelWorkbookFactory.Styles styles,
            List<Order> allOrders,
            String range
    ) {
        SXSSFSheet sheet = ExcelWorkbookFactory.createSheetWithHeader(
                workbook,
                "Doanh thu theo thời gian",
                new String[]{"Mốc thời gian", "Số đơn hợp lệ", "Doanh thu (VND)", "AOV (VND)"},
                new int[]{20, 16, 22, 22},
                styles
        );

        int r = 1;
        LocalDate today = LocalDate.now();
        if ("12m".equals(range)) {
            YearMonth current = YearMonth.from(today);
            for (int i = 11; i >= 0; i--) {
                YearMonth ym = current.minusMonths(i);
                List<Order> bucket = allOrders.stream()
                        .filter(o -> isValidRevenueOrder(o) && o.getCreateDate() != null
                                && YearMonth.from(o.getCreateDate().toLocalDate()).equals(ym))
                        .toList();
                writeTrendRow(sheet, r++, ym.format(MONTH_FMT), bucket, styles);
            }
        } else {
            int days = "30d".equals(range) ? 30 : 7;
            for (int i = days - 1; i >= 0; i--) {
                LocalDate day = today.minusDays(i);
                List<Order> bucket = allOrders.stream()
                        .filter(o -> isValidRevenueOrder(o) && o.getCreateDate() != null
                                && o.getCreateDate().toLocalDate().isEqual(day))
                        .toList();
                writeTrendRow(sheet, r++, day.format(DAY_FMT), bucket, styles);
            }
        }
    }

    private void writeTrendRow(
            SXSSFSheet sheet,
            int rowIdx,
            String label,
            List<Order> bucket,
            ExcelWorkbookFactory.Styles styles
    ) {
        BigDecimal rev = bucket.stream()
                .map(Order::getTotal)
                .filter(Objects::nonNull)
                .reduce(BigDecimal.ZERO, BigDecimal::add);
        BigDecimal aov = !bucket.isEmpty()
                ? rev.divide(BigDecimal.valueOf(bucket.size()), 0, RoundingMode.HALF_UP)
                : BigDecimal.ZERO;

        Row row = sheet.createRow(rowIdx);
        ExcelWorkbookFactory.writeText(row, 0, label, styles.text());
        ExcelWorkbookFactory.writeNumber(row, 1, bucket.size(), styles.integer());
        ExcelWorkbookFactory.writeCurrency(row, 2, rev, styles.currency());
        ExcelWorkbookFactory.writeCurrency(row, 3, aov, styles.currency());
    }

    private void writeRegionSheet(
            SXSSFWorkbook workbook,
            ExcelWorkbookFactory.Styles styles,
            List<Order> allOrders
    ) {
        SXSSFSheet sheet = ExcelWorkbookFactory.createSheetWithHeader(
                workbook,
                "Doanh thu theo khu vực",
                new String[]{"Tỉnh / Thành phố", "Số đơn hàng", "Doanh thu (VND)", "Tỷ trọng (%)"},
                new int[]{28, 16, 22, 16},
                styles
        );

        Map<String, List<Order>> byRegion = new LinkedHashMap<>();
        BigDecimal grandTotal = BigDecimal.ZERO;
        for (Order o : allOrders) {
            if (!isValidRevenueOrder(o)) continue;
            String region = (o.getShippingCity() != null && !o.getShippingCity().isBlank())
                    ? o.getShippingCity().trim()
                    : (o.getShippingProvince() != null && !o.getShippingProvince().isBlank()
                    ? o.getShippingProvince().trim()
                    : "Khác");
            byRegion.computeIfAbsent(region, k -> new ArrayList<>()).add(o);
            if (o.getTotal() != null) grandTotal = grandTotal.add(o.getTotal());
        }

        List<Map.Entry<String, List<Order>>> sorted = new ArrayList<>(byRegion.entrySet());
        sorted.sort((a, b) -> sumOrders(b.getValue()).compareTo(sumOrders(a.getValue())));

        int r = 1;
        for (Map.Entry<String, List<Order>> entry : sorted) {
            BigDecimal rev = sumOrders(entry.getValue());
            double share = grandTotal.compareTo(BigDecimal.ZERO) > 0
                    ? rev.multiply(BigDecimal.valueOf(100)).divide(grandTotal, 1, RoundingMode.HALF_UP).doubleValue()
                    : 0.0;
            Row row = sheet.createRow(r++);
            ExcelWorkbookFactory.writeText(row, 0, entry.getKey(), styles.text());
            ExcelWorkbookFactory.writeNumber(row, 1, entry.getValue().size(), styles.integer());
            ExcelWorkbookFactory.writeCurrency(row, 2, rev, styles.currency());
            ExcelWorkbookFactory.writeNumber(row, 3, share, styles.percent());
        }
    }

    private void writeOrdersAndTopProductsSheet(
            SXSSFWorkbook workbook,
            ExcelWorkbookFactory.Styles styles,
            AdminDashboardResponse dashboard,
            List<Order> allOrders
    ) {
        SXSSFSheet sheet = ExcelWorkbookFactory.createSheetWithHeader(
                workbook,
                "Đơn hàng & Top sản phẩm",
                new String[]{"Mã đơn / ID", "Khách hàng / Tên sản phẩm", "Trạng thái / Số lượng bán", "Tổng tiền / Doanh thu (VND)", "Ngày tạo / Loại"},
                new int[]{16, 36, 22, 24, 20},
                styles
        );

        int r = 1;
        for (Order o : allOrders.stream().limit(50).toList()) {
            Row row = sheet.createRow(r++);
            ExcelWorkbookFactory.writeText(row, 0, String.format("#NK-%06d", o.getId()), styles.text());
            ExcelWorkbookFactory.writeText(row, 1,
                    o.getShippingRecipientName() != null ? o.getShippingRecipientName() : "",
                    styles.text());
            ExcelWorkbookFactory.writeText(row, 2,
                    OrderDisplayFormatter.formatAdminOrderStatus(o.getOrderStatus()),
                    styles.text());
            ExcelWorkbookFactory.writeCurrency(row, 3, o.getTotal(), styles.currency());
            ExcelWorkbookFactory.writeText(row, 4,
                    o.getCreateDate() != null ? o.getCreateDate().format(TS_FMT) : "",
                    styles.text());
        }

        if (dashboard.topSellingProducts() != null && !dashboard.topSellingProducts().isEmpty()) {
            r++;
            Row subHeader = sheet.createRow(r++);
            ExcelWorkbookFactory.writeText(subHeader, 0, "ID Sản phẩm", styles.header());
            ExcelWorkbookFactory.writeText(subHeader, 1, "Top sản phẩm bán chạy", styles.header());
            ExcelWorkbookFactory.writeText(subHeader, 2, "Số lượng bán", styles.header());
            ExcelWorkbookFactory.writeText(subHeader, 3, "Doanh thu (VND)", styles.header());
            ExcelWorkbookFactory.writeText(subHeader, 4, "Nhóm", styles.header());

            for (AdminDashboardResponse.TopSellingProductItem item : dashboard.topSellingProducts()) {
                Row row = sheet.createRow(r++);
                ExcelWorkbookFactory.writeNumber(row, 0, item.productId(), styles.integer());
                ExcelWorkbookFactory.writeText(row, 1, item.productName(), styles.text());
                ExcelWorkbookFactory.writeNumber(row, 2, item.quantitySold(), styles.integer());
                ExcelWorkbookFactory.writeCurrency(row, 3, item.revenue(), styles.currency());
                ExcelWorkbookFactory.writeText(row, 4, "Top Seller", styles.text());
            }
        }
    }

    private void addTextMetric(SXSSFSheet sheet, int r, String k, String v, String note, ExcelWorkbookFactory.Styles s) {
        Row row = sheet.createRow(r);
        ExcelWorkbookFactory.writeText(row, 0, k, s.text());
        ExcelWorkbookFactory.writeText(row, 1, v, s.text());
        ExcelWorkbookFactory.writeText(row, 2, note, s.text());
    }

    private void addCurrencyMetric(SXSSFSheet sheet, int r, String k, BigDecimal v, String note, ExcelWorkbookFactory.Styles s) {
        Row row = sheet.createRow(r);
        ExcelWorkbookFactory.writeText(row, 0, k, s.text());
        ExcelWorkbookFactory.writeCurrency(row, 1, v, s.currency());
        ExcelWorkbookFactory.writeText(row, 2, note, s.text());
    }

    private void addIntMetric(SXSSFSheet sheet, int r, String k, long v, String note, ExcelWorkbookFactory.Styles s) {
        Row row = sheet.createRow(r);
        ExcelWorkbookFactory.writeText(row, 0, k, s.text());
        ExcelWorkbookFactory.writeNumber(row, 1, v, s.integer());
        ExcelWorkbookFactory.writeText(row, 2, note, s.text());
    }

    private boolean isValidRevenueOrder(Order o) {
        return o.getOrderStatus() != OrderStatus.CANCELLED && o.getOrderStatus() != OrderStatus.PAYMENT_FAILED;
    }

    private BigDecimal sumOrders(List<Order> orders) {
        return orders.stream()
                .map(Order::getTotal)
                .filter(Objects::nonNull)
                .reduce(BigDecimal.ZERO, BigDecimal::add);
    }

    private String normalizeRange(String range) {
        if (range == null) return "30d";
        return switch (range.trim().toLowerCase(Locale.ROOT)) {
            case "7d", "7" -> "7d";
            case "12m", "1y", "365d" -> "12m";
            default -> "30d";
        };
    }

    private String formatRangeLabel(String range) {
        return switch (range) {
            case "7d" -> "7 ngày gần nhất";
            case "12m" -> "12 tháng gần nhất";
            default -> "30 ngày gần nhất";
        };
    }
}
