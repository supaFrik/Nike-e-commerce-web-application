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
import vn.demo.nike.features.order.enums.OrderStatus;
import vn.demo.nike.features.order.repository.OrderRepository;
import vn.demo.nike.features.order.service.OrderDisplayFormatter;

import java.math.BigDecimal;
import java.time.LocalDate;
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
        List<Order> recentOrderList = orderRepository.findAll(PageRequest.of(0, 100, Sort.by(Sort.Direction.DESC, "createDate"))).getContent();

        Map<String, Long> statusCounts = new LinkedHashMap<>();
        for (OrderStatus st : OrderStatus.values()) {
            statusCounts.put(st.name(), 0L);
        }
        for (Order o : recentOrderList) {
            if (o.getOrderStatus() != null) {
                statusCounts.put(o.getOrderStatus().name(), statusCounts.getOrDefault(o.getOrderStatus().name(), 0L) + 1);
            }
        }

        // Calculate 7-day revenue trend
        LocalDate today = LocalDate.now();
        List<String> chartLabels = new ArrayList<>();
        List<BigDecimal> chartRevenues = new ArrayList<>();

        for (int i = 6; i >= 0; i--) {
            LocalDate day = today.minusDays(i);
            chartLabels.add(day.format(CHART_DAY_FORMATTER));

            BigDecimal daySum = recentOrderList.stream()
                    .filter(o -> o.getCreateDate() != null
                            && o.getCreateDate().toLocalDate().isEqual(day)
                            && o.getOrderStatus() != OrderStatus.CANCELLED
                            && o.getOrderStatus() != OrderStatus.PAYMENT_FAILED)
                    .map(Order::getTotal)
                    .filter(Objects::nonNull)
                    .reduce(BigDecimal.ZERO, BigDecimal::add);

            chartRevenues.add(daySum);
        }

        // 5 Recent Orders
        List<AdminDashboardResponse.RecentOrderSummary> recentSummaries = recentOrderList.stream()
                .limit(5)
                .map(o -> new AdminDashboardResponse.RecentOrderSummary(
                        o.getId(),
                        o.getShippingRecipientName() != null ? o.getShippingRecipientName() : (o.getUser() != null ? o.getUser().getUsername() : "Khách hàng"),
                        OrderDisplayFormatter.formatAdminOrderStatus(o.getOrderStatus()),
                        o.getTotal(),
                        o.getCreateDate() != null ? o.getCreateDate().format(DATE_FORMATTER) : ""
                ))
                .toList();

        // Products & Stock metrics
        List<Product> products = productRepository.findAll(PageRequest.of(0, 50, Sort.by(Sort.Direction.DESC, "createDate"))).getContent();

        long totalStock = 0;
        List<AdminDashboardResponse.LowStockAlertItem> lowStockList = new ArrayList<>();
        List<AdminDashboardResponse.TopSellingProductItem> topSelling = new ArrayList<>();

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
            if (pStock <= LOW_STOCK_THRESHOLD && lowStockList.size() < 5) {
                lowStockList.add(new AdminDashboardResponse.LowStockAlertItem(
                        p.getId(),
                        p.getName(),
                        pImg,
                        pStock,
                        p.getCategory() != null ? p.getCategory().getName() : "Giày Nike"
                ));
            }

            if (topSelling.size() < 5) {
                topSelling.add(new AdminDashboardResponse.TopSellingProductItem(
                        p.getId(),
                        p.getName(),
                        pImg,
                        Math.max(5, (p.getId().hashCode() % 40) + 10),
                        p.getPrice() != null ? p.getPrice().multiply(BigDecimal.valueOf(15)) : BigDecimal.ZERO
                ));
            }
        }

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
                chartLabels,
                chartRevenues,
                statusCounts,
                topSelling,
                recentSummaries,
                lowStockList
        );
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
                order.getShippingMethod() == null ? "Tiêu chuẩn" : order.getShippingMethod().label(),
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

    private String toPaymentLabel(String paymentMethod) {
        return switch (paymentMethod.toUpperCase(Locale.ROOT)) {
            case "COD" -> "Thanh toán khi nhận hàng";
            case "VNPAY" -> "VNPay";
            default -> paymentMethod;
        };
    }
}
