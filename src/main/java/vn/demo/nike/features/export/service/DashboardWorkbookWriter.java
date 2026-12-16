package vn.demo.nike.features.export.service;

import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.xssf.streaming.SXSSFSheet;
import org.apache.poi.xssf.streaming.SXSSFWorkbook;
import org.springframework.stereotype.Component;
import vn.demo.nike.features.admin.page.dto.response.AdminDashboardResponse;
import vn.demo.nike.features.export.core.ExcelWorkbookFactory;
import vn.demo.nike.features.export.core.OrderReceiptFormatter;
import vn.demo.nike.features.order.entity.Order;
import vn.demo.nike.features.order.enums.OrderStatus;
import vn.demo.nike.features.order.service.OrderDisplayFormatter;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.Map;

@Component
public class DashboardWorkbookWriter {

    private static final DateTimeFormatter TS_FMT = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");
    private static final int RECENT_ORDER_EXPORT_LIMIT = 50;

    public void writeKpiSheet(
            SXSSFWorkbook workbook,
            ExcelWorkbookFactory.Styles styles,
            AdminDashboardResponse dashboard,
            String rangeLabel,
            BigDecimal aov,
            LocalDateTime exportedAt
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

        int r = 1;
        addTextMetric(sheet, r++, "Kỳ báo cáo", rangeLabel, "Xuất lúc " + exportedAt.format(TS_FMT), styles);
        addCurrencyMetric(sheet, r++, "Doanh thu thuần (Net Revenue)", netRevenue, "VND (đơn hợp lệ)", styles);
        addCurrencyMetric(sheet, r++, "Tổng doanh thu (Gross Revenue)", totalRevenue, "VND (tất cả đơn)", styles);
        addCurrencyMetric(sheet, r++, "Giá trị đơn trung bình (AOV)", aov, "VND / đơn", styles);
        addIntMetric(sheet, r++, "Tổng đơn hàng", dashboard.orderCount(), "đơn", styles);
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
                String label = resolveStatusLabel(entry.getKey());
                addIntMetric(sheet, r++, label, entry.getValue() != null ? entry.getValue() : 0L, entry.getKey(), styles);
            }
        }
    }

    public void writeTrendSheet(
            SXSSFWorkbook workbook,
            ExcelWorkbookFactory.Styles styles,
            List<DashboardExportAggregator.TrendRow> trendRows
    ) {
        SXSSFSheet sheet = ExcelWorkbookFactory.createSheetWithHeader(
                workbook,
                "Doanh thu theo thời gian",
                new String[]{"Mốc thời gian", "Số đơn hợp lệ", "Doanh thu (VND)", "AOV (VND)"},
                new int[]{20, 16, 22, 22},
                styles
        );

        int r = 1;
        for (DashboardExportAggregator.TrendRow item : trendRows) {
            Row row = sheet.createRow(r++);
            ExcelWorkbookFactory.writeText(row, 0, item.label(), styles.text());
            ExcelWorkbookFactory.writeNumber(row, 1, item.orderCount(), styles.integer());
            ExcelWorkbookFactory.writeCurrency(row, 2, item.revenue(), styles.currency());
            ExcelWorkbookFactory.writeCurrency(row, 3, item.averageOrderValue(), styles.currency());
        }
    }

    public void writeRegionSheet(
            SXSSFWorkbook workbook,
            ExcelWorkbookFactory.Styles styles,
            List<DashboardExportAggregator.RegionRow> regionRows
    ) {
        SXSSFSheet sheet = ExcelWorkbookFactory.createSheetWithHeader(
                workbook,
                "Doanh thu theo khu vực",
                new String[]{"Tỉnh / Thành phố", "Số đơn hàng", "Doanh thu (VND)", "Tỷ trọng (%)"},
                new int[]{28, 16, 22, 16},
                styles
        );

        int r = 1;
        for (DashboardExportAggregator.RegionRow item : regionRows) {
            Row row = sheet.createRow(r++);
            ExcelWorkbookFactory.writeText(row, 0, item.region(), styles.text());
            ExcelWorkbookFactory.writeNumber(row, 1, item.orderCount(), styles.integer());
            ExcelWorkbookFactory.writeCurrency(row, 2, item.revenue(), styles.currency());
            ExcelWorkbookFactory.writeNumber(row, 3, item.sharePercent(), styles.percent());
        }
    }

    public void writeOrdersAndTopProductsSheet(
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
        for (Order o : allOrders.stream().limit(RECENT_ORDER_EXPORT_LIMIT).toList()) {
            Row row = sheet.createRow(r++);
            ExcelWorkbookFactory.writeText(row, 0, OrderReceiptFormatter.formatOrderCode(o.getId()), styles.text());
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

    private String resolveStatusLabel(String rawStatus) {
        try {
            return OrderDisplayFormatter.formatAdminOrderStatus(OrderStatus.valueOf(rawStatus));
        } catch (IllegalArgumentException ignored) {
            return rawStatus;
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
}
