package vn.demo.nike.features.admin.page.dto.response;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;

public record AdminDashboardResponse(
        long productCount,
        long categoryCount,
        long orderCount,
        long lowStockProductCount,
        long totalStockCount,
        long pendingOrdersCount,
        BigDecimal totalRevenue,
        BigDecimal netRevenue,
        List<String> chartLabels,
        List<BigDecimal> chartRevenues,
        Map<String, Long> ordersByStatus,
        List<TopSellingProductItem> topSellingProducts,
        List<RecentOrderSummary> recentOrders,
        List<LowStockAlertItem> lowStockAlerts,
        Map<String, RevenueSeries> revenueSeries,
        List<LocationRevenueItem> locationSales
) {
    public record RevenueSeries(
            List<String> labels,
            List<BigDecimal> revenues,
            long orderCount,
            BigDecimal totalRevenue
    ) {}

    public record LocationRevenueItem(
            String location,
            long orderCount,
            BigDecimal revenue
    ) {}

    public record TopSellingProductItem(
            Long productId,
            String productName,
            String imageUrl,
            long quantitySold,
            BigDecimal revenue
    ) {}

    public record RecentOrderSummary(
            Long id,
            String customerName,
            String statusLabel,
            BigDecimal total,
            String createdAtLabel
    ) {}

    public record LowStockAlertItem(
            Long productId,
            String productName,
            String imageUrl,
            int currentStock,
            String categoryName
    ) {}
}
