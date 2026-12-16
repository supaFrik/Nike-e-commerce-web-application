package vn.demo.nike.features.export.service;

import org.springframework.stereotype.Component;
import vn.demo.nike.features.order.entity.Order;
import vn.demo.nike.features.order.enums.OrderStatus;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDate;
import java.time.YearMonth;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Objects;

@Component
public class DashboardExportAggregator {

    private static final DateTimeFormatter DAY_FMT = DateTimeFormatter.ofPattern("dd/MM/yyyy");
    private static final DateTimeFormatter MONTH_FMT = DateTimeFormatter.ofPattern("MM/yyyy");

    public String normalizeRange(String range) {
        if (range == null) return "30d";
        return switch (range.trim().toLowerCase(Locale.ROOT)) {
            case "7d", "7" -> "7d";
            case "12m", "1y", "365d" -> "12m";
            default -> "30d";
        };
    }

    public String formatRangeLabel(String normalizedRange) {
        return switch (normalizedRange) {
            case "7d" -> "7 ngày gần nhất";
            case "12m" -> "12 tháng gần nhất";
            default -> "30 ngày gần nhất";
        };
    }

    public BigDecimal computeAverageOrderValue(BigDecimal revenue, long orderCount) {
        if (orderCount <= 0 || revenue == null) {
            return BigDecimal.ZERO;
        }
        return revenue.divide(BigDecimal.valueOf(orderCount), 0, RoundingMode.HALF_UP);
    }

    public List<TrendRow> buildTrendRows(List<Order> allOrders, String normalizedRange, LocalDate today) {
        List<TrendRow> rows = new ArrayList<>();
        if ("12m".equals(normalizedRange)) {
            YearMonth current = YearMonth.from(today);
            for (int i = 11; i >= 0; i--) {
                YearMonth ym = current.minusMonths(i);
                List<Order> bucket = allOrders.stream()
                        .filter(o -> isValidRevenueOrder(o) && o.getCreateDate() != null
                                && YearMonth.from(o.getCreateDate().toLocalDate()).equals(ym))
                        .toList();
                rows.add(toTrendRow(ym.format(MONTH_FMT), bucket));
            }
        } else {
            int days = "30d".equals(normalizedRange) ? 30 : 7;
            for (int i = days - 1; i >= 0; i--) {
                LocalDate day = today.minusDays(i);
                List<Order> bucket = allOrders.stream()
                        .filter(o -> isValidRevenueOrder(o) && o.getCreateDate() != null
                                && o.getCreateDate().toLocalDate().isEqual(day))
                        .toList();
                rows.add(toTrendRow(day.format(DAY_FMT), bucket));
            }
        }
        return rows;
    }

    public List<RegionRow> buildRegionRows(List<Order> allOrders) {
        Map<String, List<Order>> byRegion = new LinkedHashMap<>();
        BigDecimal grandTotal = BigDecimal.ZERO;
        for (Order o : allOrders) {
            if (!isValidRevenueOrder(o)) continue;
            String region = resolveRegion(o);
            byRegion.computeIfAbsent(region, k -> new ArrayList<>()).add(o);
            if (o.getTotal() != null) {
                grandTotal = grandTotal.add(o.getTotal());
            }
        }

        List<Map.Entry<String, List<Order>>> sorted = new ArrayList<>(byRegion.entrySet());
        sorted.sort((a, b) -> sumOrders(b.getValue()).compareTo(sumOrders(a.getValue())));

        List<RegionRow> rows = new ArrayList<>(sorted.size());
        for (Map.Entry<String, List<Order>> entry : sorted) {
            BigDecimal rev = sumOrders(entry.getValue());
            double share = grandTotal.compareTo(BigDecimal.ZERO) > 0
                    ? rev.multiply(BigDecimal.valueOf(100)).divide(grandTotal, 1, RoundingMode.HALF_UP).doubleValue()
                    : 0.0;
            rows.add(new RegionRow(entry.getKey(), entry.getValue().size(), rev, share));
        }
        return rows;
    }

    public boolean isValidRevenueOrder(Order order) {
        return order.getOrderStatus() != OrderStatus.CANCELLED
                && order.getOrderStatus() != OrderStatus.PAYMENT_FAILED;
    }

    private TrendRow toTrendRow(String label, List<Order> bucket) {
        BigDecimal revenue = sumOrders(bucket);
        BigDecimal aov = computeAverageOrderValue(revenue, bucket.size());
        return new TrendRow(label, bucket.size(), revenue, aov);
    }

    private String resolveRegion(Order order) {
        if (order.getShippingCity() != null && !order.getShippingCity().isBlank()) {
            return order.getShippingCity().trim();
        }
        if (order.getShippingProvince() != null && !order.getShippingProvince().isBlank()) {
            return order.getShippingProvince().trim();
        }
        return "Khác";
    }

    private BigDecimal sumOrders(List<Order> orders) {
        return orders.stream()
                .map(Order::getTotal)
                .filter(Objects::nonNull)
                .reduce(BigDecimal.ZERO, BigDecimal::add);
    }

    public record TrendRow(
            String label,
            int orderCount,
            BigDecimal revenue,
            BigDecimal averageOrderValue
    ) {}

    public record RegionRow(
            String region,
            int orderCount,
            BigDecimal revenue,
            double sharePercent
    ) {}
}
