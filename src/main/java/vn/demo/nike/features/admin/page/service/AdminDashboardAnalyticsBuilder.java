package vn.demo.nike.features.admin.page.service;

import org.springframework.stereotype.Component;
import vn.demo.nike.features.admin.page.dto.response.AdminDashboardResponse;
import vn.demo.nike.features.catalog.product.entity.Product;
import vn.demo.nike.features.catalog.product.entity.ProductColor;
import vn.demo.nike.features.catalog.product.entity.ProductVariant;
import vn.demo.nike.features.catalog.product.service.ProductImageSelector;
import vn.demo.nike.features.order.entity.Order;
import vn.demo.nike.features.order.entity.OrderItem;
import vn.demo.nike.features.order.enums.OrderStatus;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.YearMonth;
import java.time.format.DateTimeFormatter;
import java.util.*;

@Component
public class AdminDashboardAnalyticsBuilder {

    private static final DateTimeFormatter CHART_DAY_FORMATTER = DateTimeFormatter.ofPattern("dd/MM");
    private static final int MAX_LOW_STOCK_ALERTS = 5;
    private static final int MAX_TOP_SELLING_PRODUCTS = 10;
    private static final int MAX_LOCATION_SALES = 6;

    public DashboardAnalyticsSnapshot buildSnapshot(
            List<Order> recentOrders,
            List<Product> products,
            int lowStockThreshold,
            LocalDate today
    ) {
        Map<String, Long> statusCounts = countOrdersByStatus(recentOrders);
        List<Order> validOrders = recentOrders.stream()
                .filter(this::isValidRevenueOrder)
                .toList();

        AdminDashboardResponse.RevenueSeries series7d = buildDailySeries(validOrders, today, 7);
        AdminDashboardResponse.RevenueSeries series30d = buildDailySeries(validOrders, today, 30);
        AdminDashboardResponse.RevenueSeries series12m = buildMonthlySeries(validOrders, today, 12);

        Map<String, AdminDashboardResponse.RevenueSeries> revenueSeries = new LinkedHashMap<>();
        revenueSeries.put("7D", series7d);
        revenueSeries.put("30D", series30d);
        revenueSeries.put("12M", series12m);

        StockMetrics stockMetrics = computeStockMetrics(products, lowStockThreshold);
        List<AdminDashboardResponse.TopSellingProductItem> topSelling =
                aggregateTopSellingProducts(validOrders, stockMetrics.productImageMap());
        List<AdminDashboardResponse.LocationRevenueItem> locationSales =
                aggregateLocationSales(validOrders);

        long pendingCount = statusCounts.getOrDefault(OrderStatus.PENDING_PAYMENT.name(), 0L)
                + statusCounts.getOrDefault(OrderStatus.PROCESSING.name(), 0L);

        return new DashboardAnalyticsSnapshot(
                statusCounts,
                pendingCount,
                stockMetrics.totalStock(),
                series7d,
                revenueSeries,
                topSelling,
                stockMetrics.lowStockAlerts(),
                locationSales
        );
    }

    public Map<String, Long> countOrdersByStatus(List<Order> orders) {
        Map<String, Long> statusCounts = new LinkedHashMap<>();
        for (OrderStatus st : OrderStatus.values()) {
            statusCounts.put(st.name(), 0L);
        }
        for (Order o : orders) {
            if (o.getOrderStatus() != null) {
                statusCounts.put(
                        o.getOrderStatus().name(),
                        statusCounts.getOrDefault(o.getOrderStatus().name(), 0L) + 1
                );
            }
        }
        return statusCounts;
    }

    public AdminDashboardResponse.RevenueSeries buildDailySeries(List<Order> validOrders, LocalDate today, int days) {
        List<String> labels = new ArrayList<>(days);
        List<BigDecimal> revenues = new ArrayList<>(days);
        long orderCount = 0;
        BigDecimal total = BigDecimal.ZERO;

        for (int i = days - 1; i >= 0; i--) {
            LocalDate day = today.minusDays(i);
            labels.add(day.format(CHART_DAY_FORMATTER));
            BigDecimal daySum = BigDecimal.ZERO;
            for (Order o : validOrders) {
                if (o.getCreateDate() != null && o.getCreateDate().toLocalDate().isEqual(day)) {
                    orderCount++;
                    if (o.getTotal() != null) {
                        daySum = daySum.add(o.getTotal());
                    }
                }
            }
            revenues.add(daySum);
            total = total.add(daySum);
        }
        return new AdminDashboardResponse.RevenueSeries(labels, revenues, orderCount, total);
    }

    public AdminDashboardResponse.RevenueSeries buildMonthlySeries(List<Order> validOrders, LocalDate today, int months) {
        List<String> labels = new ArrayList<>(months);
        List<BigDecimal> revenues = new ArrayList<>(months);
        long orderCount = 0;
        BigDecimal total = BigDecimal.ZERO;
        YearMonth currentYm = YearMonth.from(today);

        for (int i = months - 1; i >= 0; i--) {
            YearMonth ym = currentYm.minusMonths(i);
            labels.add("T" + ym.getMonthValue());
            BigDecimal monthSum = BigDecimal.ZERO;
            for (Order o : validOrders) {
                if (o.getCreateDate() != null && YearMonth.from(o.getCreateDate()).equals(ym)) {
                    orderCount++;
                    if (o.getTotal() != null) {
                        monthSum = monthSum.add(o.getTotal());
                    }
                }
            }
            revenues.add(monthSum);
            total = total.add(monthSum);
        }
        return new AdminDashboardResponse.RevenueSeries(labels, revenues, orderCount, total);
    }

    public List<AdminDashboardResponse.TopSellingProductItem> aggregateTopSellingProducts(
            List<Order> validOrders,
            Map<Long, String> productImageMap
    ) {
        Map<Long, ProductSalesAgg> salesByProduct = new LinkedHashMap<>();
        for (Order o : validOrders) {
            if (o.getItems() == null) continue;
            for (OrderItem item : o.getItems()) {
                if (item.getProductId() == null) continue;
                ProductSalesAgg agg = salesByProduct.computeIfAbsent(
                        item.getProductId(),
                        id -> new ProductSalesAgg(id, item.getProductName(), productImageMap.getOrDefault(id, ""))
                );
                agg.qty += item.getQuantity() != null ? item.getQuantity() : 0;
                agg.revenue = agg.revenue.add(item.getLineTotal() != null ? item.getLineTotal() : BigDecimal.ZERO);
            }
        }

        return salesByProduct.values().stream()
                .sorted(Comparator.comparing(ProductSalesAgg::revenue).reversed())
                .limit(MAX_TOP_SELLING_PRODUCTS)
                .map(a -> new AdminDashboardResponse.TopSellingProductItem(a.id, a.name, a.imageUrl, a.qty, a.revenue))
                .toList();
    }

    public List<AdminDashboardResponse.LocationRevenueItem> aggregateLocationSales(List<Order> validOrders) {
        Map<String, LocationAgg> salesByLocation = new LinkedHashMap<>();
        for (Order o : validOrders) {
            String loc = resolveLocationBucket(o);
            LocationAgg agg = salesByLocation.computeIfAbsent(loc, LocationAgg::new);
            agg.orderCount += 1;
            agg.revenue = agg.revenue.add(o.getTotal() != null ? o.getTotal() : BigDecimal.ZERO);
        }

        return salesByLocation.values().stream()
                .sorted(Comparator.comparing(LocationAgg::revenue).reversed())
                .limit(MAX_LOCATION_SALES)
                .map(a -> new AdminDashboardResponse.LocationRevenueItem(a.location, a.orderCount, a.revenue))
                .toList();
    }

    StockMetrics computeStockMetrics(List<Product> products, int lowStockThreshold) {
        Map<Long, String> productImageMap = new HashMap<>();
        long totalStock = 0;
        List<AdminDashboardResponse.LowStockAlertItem> lowStockList = new ArrayList<>();

        for (Product p : products) {
            int productStock = computeProductStock(p);
            totalStock += productStock;

            String pImg = ProductImageSelector.resolveProductMainImage(p);
            productImageMap.put(p.getId(), pImg);

            if (productStock <= lowStockThreshold && lowStockList.size() < MAX_LOW_STOCK_ALERTS) {
                lowStockList.add(new AdminDashboardResponse.LowStockAlertItem(
                        p.getId(),
                        p.getName(),
                        pImg,
                        productStock,
                        p.getCategory() != null ? p.getCategory().getName() : "Giày Nike"
                ));
            }
        }

        return new StockMetrics(totalStock, productImageMap, lowStockList);
    }

    private int computeProductStock(Product product) {
        int stock = 0;
        if (product.getColors() != null) {
            for (ProductColor color : product.getColors()) {
                if (color.getVariants() != null) {
                    for (ProductVariant variant : color.getVariants()) {
                        if (variant.getStock() != null) {
                            stock += variant.getStock();
                        }
                    }
                }
            }
        }
        return stock;
    }

    private boolean isValidRevenueOrder(Order order) {
        return order.getOrderStatus() != OrderStatus.CANCELLED
                && order.getOrderStatus() != OrderStatus.PAYMENT_FAILED;
    }

    private String resolveLocationBucket(Order order) {
        String province = order.getShippingProvince() == null ? "" : order.getShippingProvince().trim();
        String city = order.getShippingCity() == null ? "" : order.getShippingCity().trim();
        if (!province.isBlank()) return province;
        if (!city.isBlank()) return city;
        return "Nhận tại cửa hàng";
    }

    public record DashboardAnalyticsSnapshot(
            Map<String, Long> ordersByStatus,
            long pendingOrdersCount,
            long totalStockCount,
            AdminDashboardResponse.RevenueSeries series7d,
            Map<String, AdminDashboardResponse.RevenueSeries> revenueSeries,
            List<AdminDashboardResponse.TopSellingProductItem> topSellingProducts,
            List<AdminDashboardResponse.LowStockAlertItem> lowStockAlerts,
            List<AdminDashboardResponse.LocationRevenueItem> locationSales
    ) {}

    record StockMetrics(
            long totalStock,
            Map<Long, String> productImageMap,
            List<AdminDashboardResponse.LowStockAlertItem> lowStockAlerts
    ) {}

    private static final class ProductSalesAgg {
        final Long id;
        final String name;
        final String imageUrl;
        long qty;
        BigDecimal revenue = BigDecimal.ZERO;

        ProductSalesAgg(Long id, String name, String imageUrl) {
            this.id = id;
            this.name = name;
            this.imageUrl = imageUrl;
        }

        BigDecimal revenue() {
            return revenue;
        }
    }

    private static final class LocationAgg {
        final String location;
        long orderCount;
        BigDecimal revenue = BigDecimal.ZERO;

        LocationAgg(String location) {
            this.location = location;
        }

        BigDecimal revenue() {
            return revenue;
        }
    }
}
