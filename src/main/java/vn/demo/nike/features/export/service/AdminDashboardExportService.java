package vn.demo.nike.features.export.service;

import lombok.RequiredArgsConstructor;
import org.apache.poi.xssf.streaming.SXSSFWorkbook;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.demo.nike.features.admin.page.dto.response.AdminDashboardResponse;
import vn.demo.nike.features.admin.page.service.AdminPageDataService;
import vn.demo.nike.features.export.core.ExcelWorkbookFactory;
import vn.demo.nike.features.order.entity.Order;
import vn.demo.nike.features.order.repository.OrderRepository;

import java.io.IOException;
import java.io.OutputStream;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

@Service
@RequiredArgsConstructor
public class AdminDashboardExportService {

    private final AdminPageDataService adminPageDataService;
    private final OrderRepository orderRepository;
    private final DashboardExportAggregator aggregator;
    private final DashboardWorkbookWriter workbookWriter;

    @Transactional(readOnly = true)
    public void exportDashboardXlsx(String range, OutputStream out) throws IOException {
        String normalizedRange = aggregator.normalizeRange(range);
        AdminDashboardResponse dashboard = adminPageDataService.getDashboard();
        List<Order> allOrders = orderRepository.findAll(Sort.by(Sort.Direction.DESC, "createDate"));

        LocalDateTime exportedAt = LocalDateTime.now();
        BigDecimal netRevenue = dashboard.netRevenue() != null ? dashboard.netRevenue() : BigDecimal.ZERO;
        BigDecimal aov = aggregator.computeAverageOrderValue(netRevenue, dashboard.orderCount());
        List<DashboardExportAggregator.TrendRow> trendRows =
                aggregator.buildTrendRows(allOrders, normalizedRange, exportedAt.toLocalDate());
        List<DashboardExportAggregator.RegionRow> regionRows =
                aggregator.buildRegionRows(allOrders);

        SXSSFWorkbook workbook = ExcelWorkbookFactory.createStreamingWorkbook();
        ExcelWorkbookFactory.Styles styles = ExcelWorkbookFactory.createStyles(workbook);

        workbookWriter.writeKpiSheet(
                workbook,
                styles,
                dashboard,
                aggregator.formatRangeLabel(normalizedRange),
                aov,
                exportedAt
        );
        workbookWriter.writeTrendSheet(workbook, styles, trendRows);
        workbookWriter.writeRegionSheet(workbook, styles, regionRows);
        workbookWriter.writeOrdersAndTopProductsSheet(workbook, styles, dashboard, allOrders);

        ExcelWorkbookFactory.writeAndDispose(workbook, out);
    }
}
