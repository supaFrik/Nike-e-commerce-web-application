package vn.demo.nike.features.ai.mcp;

import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Sort;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Component;
import org.springframework.web.server.ResponseStatusException;
import vn.demo.nike.features.ai.mcp.dto.AiToolDtos.AdminOrderBriefDto;
import vn.demo.nike.features.ai.mcp.dto.AiToolDtos.AdminOrdersQueryRequest;
import vn.demo.nike.features.ai.mcp.dto.AiToolDtos.AdminOrdersQueryResult;
import vn.demo.nike.features.ai.mcp.dto.AiToolDtos.BestSellerItemDto;
import vn.demo.nike.features.ai.mcp.dto.AiToolDtos.BestSellersQueryRequest;
import vn.demo.nike.features.ai.mcp.dto.AiToolDtos.BestSellersQueryResult;
import vn.demo.nike.features.ai.mcp.dto.AiToolDtos.Customer360Dto;
import vn.demo.nike.features.ai.mcp.dto.AiToolDtos.CustomerSummaryRequest;
import vn.demo.nike.features.ai.mcp.dto.AiToolDtos.CustomerSummaryResult;
import vn.demo.nike.features.ai.mcp.dto.AiToolDtos.LowStockItemDto;
import vn.demo.nike.features.ai.mcp.dto.AiToolDtos.LowStockQueryRequest;
import vn.demo.nike.features.ai.mcp.dto.AiToolDtos.LowStockQueryResult;
import vn.demo.nike.features.ai.mcp.dto.AiToolDtos.TopBuyerDto;
import vn.demo.nike.features.catalog.product.entity.Product;
import vn.demo.nike.features.catalog.product.repository.ProductRepository;
import vn.demo.nike.features.order.entity.Order;
import vn.demo.nike.features.order.repository.OrderRepository;
import vn.demo.nike.features.user.entity.User;
import vn.demo.nike.features.user.repository.UserRepository;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;

@Component
@RequiredArgsConstructor
public class AiMcpAdminAnalyticsToolHandler {

    private static final Set<String> TERMINAL_ORDER_STATUSES =
            Set.of("DELIVERED", "CANCELLED", "PAYMENT_FAILED", "REFUNDED");
    private static final Set<String> EXCLUDED_REVENUE_STATUSES =
            Set.of("CANCELLED", "PAYMENT_FAILED", "REFUNDED");

    private final OrderRepository orderRepository;
    private final ProductRepository productRepository;
    private final UserRepository userRepository;

    public Customer360Dto getCustomer360(Long targetUserId) {
        User user = userRepository.findById(targetUserId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Customer not found"));
        long totalOrders = orderRepository.countByUser_Id(targetUserId);
        BigDecimal ltv = orderRepository.sumTotalSpentByUserId(targetUserId);
        String fullName = ((user.getFirstName() != null ? user.getFirstName() : "") + " "
                + (user.getLastName() != null ? user.getLastName() : "")).trim();
        return new Customer360Dto(
                user.getId(),
                user.getUsername(),
                fullName.isEmpty() ? user.getUsername() : fullName,
                user.getEmail(),
                user.getRole().name(),
                Boolean.TRUE.equals(user.getLocked()),
                totalOrders,
                ltv != null ? ltv : BigDecimal.ZERO
        );
    }

    public AdminOrdersQueryResult queryAdminOrders(AdminOrdersQueryRequest req) {
        String pmFilter = req != null && req.paymentMethod() != null ? req.paymentMethod().trim().toUpperCase(Locale.ROOT) : "";
        String stFilter = req != null && req.status() != null ? req.status().trim().toUpperCase(Locale.ROOT) : "";
        boolean activeOnly = req != null && Boolean.TRUE.equals(req.activeOnly());
        int limit = (req != null && req.limit() != null) ? Math.min(Math.max(req.limit(), 1), 25) : 10;

        List<Order> allOrders = orderRepository.findAll(Sort.by(Sort.Direction.DESC, "createDate"));

        Map<String, Long> statusBreakdown = new LinkedHashMap<>();
        Map<String, Long> paymentBreakdown = new LinkedHashMap<>();
        BigDecimal totalAmount = BigDecimal.ZERO;
        List<Order> matched = new ArrayList<>();

        for (Order o : allOrders) {
            String pm = o.getPaymentMethod() != null ? o.getPaymentMethod().name().toUpperCase(Locale.ROOT) : "";
            String st = o.getOrderStatus() != null ? o.getOrderStatus().name().toUpperCase(Locale.ROOT) : "";

            if (!matchesOrderFilter(pm, st, pmFilter, stFilter, activeOnly)) {
                continue;
            }

            matched.add(o);
            statusBreakdown.merge(st, 1L, Long::sum);
            paymentBreakdown.merge(pm, 1L, Long::sum);
            if (o.getTotal() != null) {
                totalAmount = totalAmount.add(o.getTotal());
            }
        }

        List<AdminOrderBriefDto> briefs = matched.stream()
                .limit(limit)
                .map(o -> new AdminOrderBriefDto(
                        o.getId(),
                        String.format("#NK-%06d", o.getId()),
                        o.getShippingRecipientName() != null ? o.getShippingRecipientName() : "Khách hàng",
                        o.getOrderStatus() != null ? o.getOrderStatus().name() : "",
                        o.getPaymentMethod() != null ? o.getPaymentMethod().name() : "",
                        o.getTotal() != null ? o.getTotal() : BigDecimal.ZERO,
                        o.getCreateDate()
                ))
                .toList();

        return new AdminOrdersQueryResult(matched.size(), totalAmount, statusBreakdown, paymentBreakdown, briefs);
    }

    public LowStockQueryResult getLowStockProducts(LowStockQueryRequest req) {
        int threshold = (req != null && req.threshold() != null) ? req.threshold() : 10;
        int limit = (req != null && req.limit() != null) ? Math.min(Math.max(req.limit(), 1), 25) : 10;

        List<Product> allProducts = productRepository.findAll();
        long lowCount = 0;
        long outCount = 0;
        List<LowStockItemDto> lowItems = new ArrayList<>();

        for (Product p : allProducts) {
            int totalStock = AiMcpCatalogToolHandler.computeTotalStock(p);
            if (totalStock == 0) {
                outCount++;
            }
            if (totalStock <= threshold) {
                lowCount++;
                lowItems.add(new LowStockItemDto(
                        p.getId(),
                        p.getName(),
                        p.getCategory() != null ? p.getCategory().getName() : "Uncategorized",
                        totalStock,
                        p.getProductStatus() != null ? p.getProductStatus().name() : "ACTIVE"
                ));
            }
        }

        lowItems.sort(Comparator.comparingInt(LowStockItemDto::totalStock));
        return new LowStockQueryResult(lowCount, outCount, allProducts.size(), lowItems.stream().limit(limit).toList());
    }

    public BestSellersQueryResult getBestSellingProducts(BestSellersQueryRequest req) {
        int limit = (req != null && req.limit() != null) ? Math.min(Math.max(req.limit(), 1), 25) : 8;

        List<Order> orders = orderRepository.findAll();
        Map<Long, Product> productMap = new HashMap<>();
        for (Product p : productRepository.findAll()) {
            productMap.put(p.getId(), p);
        }

        record Agg(String name, long units, BigDecimal revenue) {}
        Map<Long, Agg> stats = new HashMap<>();
        long countedOrders = 0;

        for (Order o : orders) {
            String st = o.getOrderStatus() != null ? o.getOrderStatus().name() : "";
            if (EXCLUDED_REVENUE_STATUSES.contains(st)) continue;
            countedOrders++;
            if (o.getItems() == null) continue;
            for (var item : o.getItems()) {
                if (item.getProductId() == null) continue;
                long qty = item.getQuantity() != null ? item.getQuantity() : 0;
                BigDecimal line = item.getLineTotal() != null ? item.getLineTotal() : BigDecimal.ZERO;
                Agg prev = stats.get(item.getProductId());
                if (prev == null) {
                    stats.put(item.getProductId(), new Agg(item.getProductName(), qty, line));
                } else {
                    stats.put(item.getProductId(), new Agg(prev.name(), prev.units() + qty, prev.revenue().add(line)));
                }
            }
        }

        List<BestSellerItemDto> ranked = stats.entrySet().stream()
                .map(e -> {
                    Long pid = e.getKey();
                    Agg agg = e.getValue();
                    Product p = productMap.get(pid);
                    String cat = (p != null && p.getCategory() != null) ? p.getCategory().getName() : "Uncategorized";
                    int stock = AiMcpCatalogToolHandler.computeTotalStock(p);
                    return new BestSellerItemDto(
                            pid,
                            p != null ? p.getName() : agg.name(),
                            cat,
                            agg.units(),
                            agg.revenue(),
                            stock
                    );
                })
                .sorted(Comparator.comparingLong(BestSellerItemDto::unitsSold).reversed()
                        .thenComparing(BestSellerItemDto::revenueVnd, Comparator.reverseOrder()))
                .limit(limit)
                .toList();

        return new BestSellersQueryResult(countedOrders, ranked);
    }

    public CustomerSummaryResult getCustomerSummary(CustomerSummaryRequest req) {
        int limit = (req != null && req.limit() != null) ? Math.min(Math.max(req.limit(), 1), 20) : 5;
        LocalDateTime cutoff = LocalDateTime.now().minusDays(30);

        List<User> allUsers = userRepository.findAll();
        long totalCustomers = 0;
        long newLast30Days = 0;
        long lockedCustomers = 0;
        long totalStaff = 0;

        for (User u : allUsers) {
            boolean isCustomer = u.getRole() == null || "USER".equals(u.getRole().name());
            if (isCustomer) {
                totalCustomers++;
                if (u.getCreateDate() != null && !u.getCreateDate().isBefore(cutoff)) {
                    newLast30Days++;
                }
                if (Boolean.TRUE.equals(u.getLocked())) {
                    lockedCustomers++;
                }
            } else {
                totalStaff++;
            }
        }

        record BuyerAgg(User user, long count, BigDecimal spent) {}
        Map<Long, BuyerAgg> buyerMap = new HashMap<>();
        for (Order o : orderRepository.findAll()) {
            String st = o.getOrderStatus() != null ? o.getOrderStatus().name() : "";
            if (EXCLUDED_REVENUE_STATUSES.contains(st) || o.getUser() == null) continue;
            Long uid = o.getUser().getId();
            BigDecimal total = o.getTotal() != null ? o.getTotal() : BigDecimal.ZERO;
            BuyerAgg prev = buyerMap.get(uid);
            if (prev == null) {
                buyerMap.put(uid, new BuyerAgg(o.getUser(), 1L, total));
            } else {
                buyerMap.put(uid, new BuyerAgg(prev.user(), prev.count() + 1L, prev.spent().add(total)));
            }
        }

        List<TopBuyerDto> topBuyers = buyerMap.values().stream()
                .sorted(Comparator.comparing(BuyerAgg::spent, Comparator.reverseOrder()))
                .limit(limit)
                .map(b -> new TopBuyerDto(
                        b.user().getId(),
                        b.user().getDisplayName(),
                        b.user().getEmail(),
                        b.count(),
                        b.spent()
                ))
                .toList();

        return new CustomerSummaryResult(totalCustomers, newLast30Days, lockedCustomers, totalStaff, topBuyers);
    }

    private boolean matchesOrderFilter(String pm, String st, String pmFilter, String stFilter, boolean activeOnly) {
        if (!pmFilter.isEmpty() && !pmFilter.equals(pm)) {
            return false;
        }
        if (activeOnly && TERMINAL_ORDER_STATUSES.contains(st)) {
            return false;
        }
        if (!stFilter.isEmpty()) {
            if ("PENDING_OR_PROCESSING".equals(stFilter)) {
                return st.equals("PENDING_PAYMENT") || st.equals("PROCESSING") || st.equals("PAID");
            }
            return stFilter.equals(st);
        }
        return true;
    }
}
