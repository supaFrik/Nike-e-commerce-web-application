package vn.demo.nike.features.export;

import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.junit.jupiter.api.Test;
import org.springframework.data.domain.Sort;
import vn.demo.nike.features.admin.page.dto.response.AdminDashboardResponse;
import vn.demo.nike.features.admin.page.service.AdminPageDataService;
import vn.demo.nike.features.export.service.AdminDashboardExportService;
import vn.demo.nike.features.export.service.DashboardExportAggregator;
import vn.demo.nike.features.export.service.DashboardWorkbookWriter;
import vn.demo.nike.features.order.entity.Order;
import vn.demo.nike.features.order.enums.OrderStatus;
import vn.demo.nike.features.order.repository.OrderRepository;

import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

class DashboardExportAggregatorAndWriterTest {

    private final DashboardExportAggregator aggregator = new DashboardExportAggregator();
    private final DashboardWorkbookWriter workbookWriter = new DashboardWorkbookWriter();

    @Test
    void aggregatorNormalizesRangesAndComputesTrendAndRegionShares() {
        assertEquals("7d", aggregator.normalizeRange("7"));
        assertEquals("7d", aggregator.normalizeRange("7D"));
        assertEquals("12m", aggregator.normalizeRange("1y"));
        assertEquals("30d", aggregator.normalizeRange(null));
        assertEquals("30d", aggregator.normalizeRange("unknown"));
        assertEquals("12 tháng gần nhất", aggregator.formatRangeLabel("12m"));
        assertEquals(0, new BigDecimal("2500000").compareTo(
                aggregator.computeAverageOrderValue(new BigDecimal("5000000"), 2)));
        assertEquals(0, BigDecimal.ZERO.compareTo(
                aggregator.computeAverageOrderValue(new BigDecimal("5000000"), 0)));

        LocalDate today = LocalDate.of(2026, 6, 15);
        Order o1 = Order.builder()
                .orderStatus(OrderStatus.DELIVERED)
                .shippingCity("Hà Nội")
                .total(new BigDecimal("3000000"))
                .build();
        o1.setId(1L);
        o1.setCreateDate(LocalDateTime.of(2026, 6, 15, 9, 0));

        Order o2 = Order.builder()
                .orderStatus(OrderStatus.PROCESSING)
                .shippingProvince("TP. HCM")
                .total(new BigDecimal("1000000"))
                .build();
        o2.setId(2L);
        o2.setCreateDate(LocalDateTime.of(2026, 6, 15, 11, 0));

        Order cancelled = Order.builder()
                .orderStatus(OrderStatus.CANCELLED)
                .shippingCity("Hà Nội")
                .total(new BigDecimal("9000000"))
                .build();
        cancelled.setId(3L);
        cancelled.setCreateDate(LocalDateTime.of(2026, 6, 15, 12, 0));

        List<DashboardExportAggregator.TrendRow> trend7d = aggregator.buildTrendRows(List.of(o1, o2, cancelled), "7d", today);
        assertEquals(7, trend7d.size());
        DashboardExportAggregator.TrendRow todayRow = trend7d.get(6);
        assertEquals("15/06/2026", todayRow.label());
        assertEquals(2, todayRow.orderCount());
        assertEquals(0, new BigDecimal("4000000").compareTo(todayRow.revenue()));
        assertEquals(0, new BigDecimal("2000000").compareTo(todayRow.averageOrderValue()));

        List<DashboardExportAggregator.TrendRow> trend12m = aggregator.buildTrendRows(List.of(o1, o2), "12m", today);
        assertEquals(12, trend12m.size());
        assertEquals("06/2026", trend12m.get(11).label());

        List<DashboardExportAggregator.RegionRow> regions = aggregator.buildRegionRows(List.of(o1, o2, cancelled));
        assertEquals(2, regions.size());
        assertEquals("Hà Nội", regions.get(0).region());
        assertEquals(75.0, regions.get(0).sharePercent());
        assertEquals("TP. HCM", regions.get(1).region());
        assertEquals(25.0, regions.get(1).sharePercent());
    }

    @Test
    void exportServiceGeneratesFourExpectedSheets() throws Exception {
        AdminPageDataService pageDataService = mock(AdminPageDataService.class);
        OrderRepository orderRepository = mock(OrderRepository.class);

        Map<String, Long> statusCounts = new LinkedHashMap<>();
        statusCounts.put(OrderStatus.DELIVERED.name(), 1L);

        AdminDashboardResponse dashboard = new AdminDashboardResponse(
                10, 3, 1, 2, 150, 0,
                new BigDecimal("3000000"),
                new BigDecimal("3000000"),
                List.of(), List.of(),
                statusCounts,
                List.of(new AdminDashboardResponse.TopSellingProductItem(10L, "Nike Air", "", 3, new BigDecimal("3000000"))),
                List.of(), List.of(), Map.of(), List.of()
        );

        Order order = Order.builder()
                .orderStatus(OrderStatus.DELIVERED)
                .shippingRecipientName("Nguyễn Văn A")
                .shippingCity("Hà Nội")
                .total(new BigDecimal("3000000"))
                .build();
        order.setId(5L);
        order.setCreateDate(LocalDateTime.now());

        when(pageDataService.getDashboard()).thenReturn(dashboard);
        when(orderRepository.findAll(any(Sort.class))).thenReturn(List.of(order));

        AdminDashboardExportService service = new AdminDashboardExportService(
                pageDataService, orderRepository, aggregator, workbookWriter);

        ByteArrayOutputStream out = new ByteArrayOutputStream();
        service.exportDashboardXlsx("7d", out);

        try (XSSFWorkbook wb = new XSSFWorkbook(new ByteArrayInputStream(out.toByteArray()))) {
            assertEquals(4, wb.getNumberOfSheets());
            assertEquals("Tổng quan KPI", wb.getSheetAt(0).getSheetName());
            assertEquals("Doanh thu theo thời gian", wb.getSheetAt(1).getSheetName());
            assertEquals("Doanh thu theo khu vực", wb.getSheetAt(2).getSheetName());
            assertEquals("Đơn hàng & Top sản phẩm", wb.getSheetAt(3).getSheetName());
            assertEquals("7 ngày gần nhất", wb.getSheetAt(0).getRow(1).getCell(1).getStringCellValue());
            assertEquals("#NK-000005", wb.getSheetAt(3).getRow(1).getCell(0).getStringCellValue());
        }
    }
}
