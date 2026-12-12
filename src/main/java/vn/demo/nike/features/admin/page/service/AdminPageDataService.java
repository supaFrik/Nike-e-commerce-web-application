package vn.demo.nike.features.admin.page.service;

import jakarta.transaction.Transactional;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import vn.demo.nike.features.admin.page.dto.response.*;
import vn.demo.nike.features.catalog.category.entity.Category;
import vn.demo.nike.features.catalog.category.repository.CategoryRepository;
import vn.demo.nike.features.catalog.product.entity.Product;
import vn.demo.nike.features.catalog.product.entity.ProductColor;
import vn.demo.nike.features.catalog.product.entity.ProductVariant;
import vn.demo.nike.features.catalog.product.repository.ProductRepository;
import vn.demo.nike.features.catalog.product.service.ProductImageSelector;
import vn.demo.nike.features.order.entity.Order;
import vn.demo.nike.features.order.entity.OrderItem;
import vn.demo.nike.features.order.enums.OrderStatus;
import vn.demo.nike.features.order.enums.ShippingMethod;
import vn.demo.nike.features.order.repository.OrderRepository;
import vn.demo.nike.features.order.service.OrderDisplayFormatter;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.YearMonth;
import java.time.format.DateTimeFormatter;
import java.util.*;

@Service
@RequiredArgsConstructor
@Transactional
public class AdminPageDataService {

    private static final DateTimeFormatter DATE_FORMATTER = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");
    private static final DateTimeFormatter CHART_DAY_FORMATTER = DateTimeFormatter.ofPattern("dd/MM");
    private static final int LOW_STOCK_THRESHOLD = 10;
    private static final int ADMIN_LIST_LIMIT = 200;

    private final ProductRepository productRepository;
    private final CategoryRepository categoryRepository;
    private final OrderRepository orderRepository;

    public List<AdminProductInventoryItemResponse> listProductInventory() {
        return productRepository.findAll(PageRequest.of(0, ADMIN_LIST_LIMIT, Sort.by(Sort.Direction.DESC, "createDate"))).getContent().stream()
                .map(this::toInventoryItem)
                .toList();
    }

    public List<AdminCategoryListItemResponse> listCategories() {
        return categoryRepository.findAllByOrderByNameAsc().stream()
                .map(this::toCategoryItem)
                .toList();
    }

    public List<AdminOrderListItemResponse> listOrders() {
        return orderRepository.findAll(PageRequest.of(0, ADMIN_LIST_LIMIT, Sort.by(Sort.Direction.DESC, "createDate"))).getContent().stream()
                .map(this::toOrderItem)
                .toList();
    }

    public AdminDashboardResponse getDashboard() {
        List<Order> recentOrderList = orderRepository.findAll(PageRequest.of(0, 500, Sort.by(Sort.Direction.DESC, "createDate"))).getContent();

        Map<String, Long> statusCounts = new LinkedHashMap<>();
        for (OrderStatus st : OrderStatus.values()) {
            statusCounts.put(st.name(), 0L);
        }
        for (Order o : recentOrderList) {
            if (o.getOrderStatus() != null) {
                statusCounts.put(o.getOrderStatus().name(), statusCounts.getOrDefault(o.getOrderStatus().name(), 0L) + 1);
            }
        }

        List<Order> validOrders = recentOrderList.stream()
                .filter(o -> o.getOrderStatus() != OrderStatus.CANCELLED && o.getOrderStatus() != OrderStatus.PAYMENT_FAILED)
                .toList();

        // Real 7D, 30D, and 12M revenue series from database orders
        LocalDate today = LocalDate.now();
        AdminDashboardResponse.RevenueSeries series7d = buildDailySeries(validOrders, today, 7);
        AdminDashboardResponse.RevenueSeries series30d = buildDailySeries(validOrders, today, 30);
        AdminDashboardResponse.RevenueSeries series12m = buildMonthlySeries(validOrders, today, 12);

        Map<String, AdminDashboardResponse.RevenueSeries> revenueSeries = new LinkedHashMap<>();
        revenueSeries.put("7D", series7d);
        revenueSeries.put("30D", series30d);
        revenueSeries.put("12M", series12m);

        // Real Recent Orders (up to 20 so pagination reflects real DB volume)
        List<AdminDashboardResponse.RecentOrderSummary> recentSummaries = recentOrderList.stream()
                .limit(20)
                .map(o -> new AdminDashboardResponse.RecentOrderSummary(
                        o.getId(),
                        o.getShippingRecipientName() != null ? o.getShippingRecipientName() : (o.getUser() != null ? o.getUser().getUsername() : "Khách hàng"),
                        OrderDisplayFormatter.formatAdminOrderStatus(o.getOrderStatus()),
                        o.getTotal(),
                        o.getCreateDate() != null ? o.getCreateDate().format(DATE_FORMATTER) : ""
                ))
                .toList();

        // Products & Stock metrics + image map for real top-selling aggregation
        List<Product> products = productRepository.findAll(PageRequest.of(0, 200, Sort.by(Sort.Direction.DESC, "createDate"))).getContent();
        Map<Long, String> productImageMap = new HashMap<>();

        long totalStock = 0;
        List<AdminDashboardResponse.LowStockAlertItem> lowStockList = new ArrayList<>();

        for (Product p : products) {
            int pStock = 0;
            if (p.getColors() != null) {
                for (ProductColor c : p.getColors()) {
                    if (c.getVariants() != null) {
                        for (ProductVariant v : c.getVariants()) {
                            if (v.getStock() != null) {
                                pStock += v.getStock();
                            }
                        }
                    }
                }
            }
            totalStock += pStock;

            String pImg = ProductImageSelector.resolveProductMainImage(p);
            productImageMap.put(p.getId(), pImg);

            if (pStock <= LOW_STOCK_THRESHOLD && lowStockList.size() < 5) {
                lowStockList.add(new AdminDashboardResponse.LowStockAlertItem(
                        p.getId(),
                        p.getName(),
                        pImg,
                        pStock,
                        p.getCategory() != null ? p.getCategory().getName() : "Giày Nike"
                ));
            }
        }

        // Real Top Selling Products aggregated from non-cancelled OrderItems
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

        List<AdminDashboardResponse.TopSellingProductItem> topSelling = salesByProduct.values().stream()
                .sorted(Comparator.comparing(ProductSalesAgg::revenue).reversed())
                .limit(10)
                .map(a -> new AdminDashboardResponse.TopSellingProductItem(a.id, a.name, a.imageUrl, a.qty, a.revenue))
                .toList();

        // Real Location Sales aggregated from non-cancelled Order destinations
        Map<String, LocationAgg> salesByLocation = new LinkedHashMap<>();
        for (Order o : validOrders) {
            String loc = resolveLocationBucket(o);
            LocationAgg agg = salesByLocation.computeIfAbsent(loc, LocationAgg::new);
            agg.orderCount += 1;
            agg.revenue = agg.revenue.add(o.getTotal() != null ? o.getTotal() : BigDecimal.ZERO);
        }

        List<AdminDashboardResponse.LocationRevenueItem> locationSales = salesByLocation.values().stream()
                .sorted(Comparator.comparing(LocationAgg::revenue).reversed())
                .limit(6)
                .map(a -> new AdminDashboardResponse.LocationRevenueItem(a.location, a.orderCount, a.revenue))
                .toList();

        long pendingCount = statusCounts.getOrDefault(OrderStatus.PENDING_PAYMENT.name(), 0L)
                + statusCounts.getOrDefault(OrderStatus.PROCESSING.name(), 0L);

        BigDecimal netRev = orderRepository.sumNetRevenue();
        BigDecimal totalRev = orderRepository.sumTotalRevenue();

        return new AdminDashboardResponse(
                productRepository.count(),
                categoryRepository.count(),
                orderRepository.count(),
                productRepository.countLowStockProducts(LOW_STOCK_THRESHOLD),
                totalStock,
                pendingCount,
                totalRev,
                netRev != null ? netRev : totalRev,
                series7d.labels(),
                series7d.revenues(),
                statusCounts,
                topSelling,
                recentSummaries,
                lowStockList,
                revenueSeries,
                locationSales
        );
    }

    private AdminDashboardResponse.RevenueSeries buildDailySeries(List<Order> validOrders, LocalDate today, int days) {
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

    private AdminDashboardResponse.RevenueSeries buildMonthlySeries(List<Order> validOrders, LocalDate today, int months) {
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

    private String resolveLocationBucket(Order order) {
        String province = order.getShippingProvince() == null ? "" : order.getShippingProvince().trim();
        String city = order.getShippingCity() == null ? "" : order.getShippingCity().trim();
        if (!province.isBlank()) return province;
        if (!city.isBlank()) return city;
        return "Nhận tại cửa hàng";
    }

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

    private AdminProductInventoryItemResponse toInventoryItem(Product product) {
        List<ProductColor> sortedColors = ProductImageSelector.sortColors(product);

        String imageUrl = ProductImageSelector.resolveProductMainImage(product);

        int stock = sortedColors.stream()
                .flatMap(color -> color.getVariants().stream())
                .map(ProductVariant::getStock)
                .filter(Objects::nonNull)
                .reduce(0, Integer::sum);

        List<String> colorNames = sortedColors.stream()
                .map(ProductColor::getColorName)
                .toList();

        List<String> sizes = sortedColors.stream()
                .flatMap(color -> color.getVariants().stream())
                .map(ProductVariant::getSize)
                .distinct()
                .sorted()
                .toList();

        return new AdminProductInventoryItemResponse(
                product.getId(),
                product.getName(),
                product.getDescription(),
                product.getCategory() != null ? product.getCategory().getName() : "Chưa phân loại",
                OrderDisplayFormatter.formatProductStatus(product.getProductStatus()),
                imageUrl,
                product.getPrice(),
                product.getSalePrice(),
                stock,
                colorNames,
                sizes
        );
    }

    private AdminCategoryListItemResponse toCategoryItem(Category category) {
        return new AdminCategoryListItemResponse(
                category.getId(),
                category.getName(),
                category.getProducts() == null ? 0 : category.getProducts().size()
        );
    }

    private AdminOrderListItemResponse toOrderItem(Order order) {
        return new AdminOrderListItemResponse(
                order.getId(),
                order.getCreateDate() == null ? "" : DATE_FORMATTER.format(order.getCreateDate()),
                order.getUser() != null ? order.getUser().getUsername() : "Khách vãng lai",
                order.getShippingRecipientName(),
                order.getShippingPhone(),
                OrderDisplayFormatter.formatAdminOrderStatus(order.getOrderStatus()),
                order.getTotal(),
                toShippingLabel(order.getShippingMethod()),
                order.getItems() == null ? 0 : order.getItems().size(),
                buildDestinationLabel(order),
                order.getPaymentMethod() == null ? "Chưa xác định" : toPaymentLabel(order.getPaymentMethod().name())
        );
    }

    private String buildDestinationLabel(Order order) {
        String city = order.getShippingCity() == null ? "" : order.getShippingCity().trim();
        String province = order.getShippingProvince() == null ? "" : order.getShippingProvince().trim();
        if (!city.isBlank() && !province.isBlank()) {
            return city + ", " + province;
        }
        return !city.isBlank() ? city : province;
    }

    private String toShippingLabel(ShippingMethod method) {
        if (method == null) return "Tiêu chuẩn (3–5 ngày)";
        return switch (method) {
            case STANDARD -> "Tiêu chuẩn (3–5 ngày)";
            case EXPRESS -> "Hỏa tốc (1–2 ngày)";
            case PICKUP -> "Nhận tại cửa hàng";
        };
    }

    private String toPaymentLabel(String paymentMethod) {
        return switch (paymentMethod.toUpperCase(Locale.ROOT)) {
            case "COD" -> "Thanh toán khi nhận hàng";
            case "VNPAY" -> "VNPay";
            default -> paymentMethod;
        };
    }
}
