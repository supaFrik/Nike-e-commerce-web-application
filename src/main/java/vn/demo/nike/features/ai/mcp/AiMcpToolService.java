package vn.demo.nike.features.ai.mcp;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;
import vn.demo.nike.features.ai.mcp.dto.AiToolDtos.*;
import vn.demo.nike.features.catalog.cart.dto.request.AddToCartRequest;
import vn.demo.nike.features.catalog.cart.dto.response.AddToCartResponse;
import vn.demo.nike.features.catalog.cart.service.CartService;
import vn.demo.nike.features.catalog.product.entity.Product;
import vn.demo.nike.features.catalog.product.entity.ProductColor;
import vn.demo.nike.features.catalog.product.entity.ProductVariant;
import vn.demo.nike.features.catalog.product.enums.ProductStatus;
import vn.demo.nike.features.catalog.product.repository.ProductRepository;
import vn.demo.nike.features.coupon.entity.Coupon;
import vn.demo.nike.features.coupon.repository.CouponRepository;
import vn.demo.nike.features.order.entity.Order;
import vn.demo.nike.features.order.repository.OrderRepository;
import vn.demo.nike.features.user.entity.User;
import vn.demo.nike.features.user.repository.UserRepository;
import vn.demo.nike.infras.payment.common.entity.PaymentTransaction;
import vn.demo.nike.infras.payment.common.repository.PaymentTransactionRepository;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;

@Slf4j
@Service
@RequiredArgsConstructor
public class AiMcpToolService {

    private final ProductRepository productRepository;
    private final OrderRepository orderRepository;
    private final PaymentTransactionRepository paymentTransactionRepository;
    private final CouponRepository couponRepository;
    private final UserRepository userRepository;
    private final CartService cartService;

    @Transactional(readOnly = true)
    public List<ProductSummaryDto> searchProducts(SearchProductsRequest req) {
        int limit = req.limit() != null ? req.limit() : 8;
        String q = req.query() != null ? req.query().trim().toLowerCase(Locale.ROOT) : "";
        String cat = req.category() != null ? req.category().trim().toLowerCase(Locale.ROOT) : "";

        return productRepository.findAll().stream()
                .filter(p -> p.getProductStatus() != ProductStatus.OUT_OF_STOCK)
                .filter(p -> q.isEmpty()
                        || (p.getName() != null && p.getName().toLowerCase(Locale.ROOT).contains(q))
                        || (p.getType() != null && p.getType().toLowerCase(Locale.ROOT).contains(q)))
                .filter(p -> matchesCategoryFilter(p, cat))
                .filter(p -> req.maxPrice() == null || effectivePrice(p).compareTo(req.maxPrice()) <= 0)
                .sorted(java.util.Comparator.comparingInt(p -> categoryMatchRank(p, cat)))
                .limit(limit)
                .map(p -> new ProductSummaryDto(
                        p.getId(),
                        p.getName(),
                        p.getCategory() != null ? p.getCategory().getName() : "Uncategorized",
                        p.getType(),
                        p.getPrice(),
                        p.getSalePrice(),
                        p.getProductStatus().name(),
                        p.getColors() != null ? p.getColors().size() : 0,
                        resolvePrimaryImageUrl(p)
                ))
                .toList();
    }

    private boolean matchesCategoryFilter(Product p, String cat) {
        if (cat.isEmpty()) return true;
        String pCat = (p.getCategory() != null && p.getCategory().getName() != null)
                ? p.getCategory().getName().trim().toLowerCase(Locale.ROOT)
                : "";
        if (cat.equals("nam") || cat.equals("men") || cat.equals("male")) {
            return pCat.contains("nam") || pCat.contains("men") || pCat.contains("unisex");
        }
        if (cat.equals("nữ") || cat.equals("nu") || cat.equals("women") || cat.equals("female")) {
            return pCat.contains("nữ") || pCat.contains("women") || pCat.contains("unisex");
        }
        if (cat.equals("trẻ em") || cat.equals("tre em") || cat.contains("kid")) {
            return pCat.contains("trẻ em") || pCat.contains("kid");
        }
        return pCat.contains(cat);
    }

    private int categoryMatchRank(Product p, String cat) {
        if (cat.isEmpty()) return 0;
        String pCat = (p.getCategory() != null && p.getCategory().getName() != null)
                ? p.getCategory().getName().trim().toLowerCase(Locale.ROOT)
                : "";
        if ((cat.equals("nam") || cat.equals("men")) && (pCat.contains("nam") || pCat.contains("men"))) return 0;
        if ((cat.equals("nữ") || cat.equals("nu") || cat.equals("women")) && (pCat.contains("nữ") || pCat.contains("women"))) return 0;
        if (pCat.contains(cat)) return 0;
        return 1; // Unisex fallback ranked after exact gender match
    }

    private String resolvePrimaryImageUrl(Product p) {
        if (p.getColors() == null || p.getColors().isEmpty()) return null;
        for (ProductColor color : p.getColors()) {
            if (color.getImages() == null || color.getImages().isEmpty()) continue;
            for (var img : color.getImages()) {
                if (Boolean.TRUE.equals(img.getIsMainForColor()) && img.getUrl() != null && !img.getUrl().isBlank()) {
                    return img.getUrl();
                }
            }
            for (var img : color.getImages()) {
                if (img.getUrl() != null && !img.getUrl().isBlank()) {
                    return img.getUrl();
                }
            }
        }
        return null;
    }

    @Transactional(readOnly = true)
    public ProductDetailDto getProductDetail(Long productId) {
        Product product = productRepository.findWithMatrixById(productId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Product not found"));
        return toProductDetail(product, null, null);
    }

    @Transactional(readOnly = true)
    public ProductDetailDto checkVariantStock(CheckStockRequest req) {
        Product product = productRepository.findWithMatrixById(req.productId())
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Product not found"));
        return toProductDetail(product, req.colorName(), req.size());
    }

    @Transactional(readOnly = true)
    public CouponValidationDto validateCoupon(ValidateCouponRequest req) {
        Coupon coupon = couponRepository.findByCodeIgnoreCase(req.code().trim()).orElse(null);
        if (coupon == null) {
            return new CouponValidationDto(false, req.code(), "Coupon not found", null, null, null, null);
        }
        LocalDateTime now = LocalDateTime.now();
        if (!Boolean.TRUE.equals(coupon.getActive())) {
            return invalidCoupon(coupon, "Coupon is inactive");
        }
        if (now.isBefore(coupon.getStartDate()) || now.isAfter(coupon.getEndDate())) {
            return invalidCoupon(coupon, "Coupon is expired or not yet active");
        }
        if (coupon.getUsageLimit() != null && coupon.getUsageCount() != null
                && coupon.getUsageCount() >= coupon.getUsageLimit()) {
            return invalidCoupon(coupon, "Coupon usage limit reached");
        }
        if (req.orderSubtotal() != null && coupon.getMinimumOrderAmount() != null
                && req.orderSubtotal().compareTo(coupon.getMinimumOrderAmount()) < 0) {
            return invalidCoupon(coupon, "Order subtotal below minimum order amount");
        }
        return new CouponValidationDto(
                true,
                coupon.getCode(),
                "Valid",
                coupon.getDiscountType().name(),
                coupon.getDiscountValue(),
                coupon.getMinimumOrderAmount(),
                coupon.getMaximumDiscount()
        );
    }

    @Transactional(readOnly = true)
    public List<OrderSummaryDto> listMyOrders(Long callerUserId) {
        return orderRepository.findAllByUser_IdOrderByCreateDateDesc(callerUserId).stream()
                .limit(10)
                .map(this::toOrderSummary)
                .toList();
    }

    @Transactional(readOnly = true)
    public OrderSummaryDto getOrderStatus(Long orderId, Long callerUserId, boolean isAdmin) {
        Order order;
        if (isAdmin) {
            order = orderRepository.findWithDetailsById(orderId)
                    .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Order not found"));
        } else {
            order = orderRepository.findByIdAndUser_Id(orderId, callerUserId).orElse(null);
            if (order == null) {
                if (orderRepository.existsById(orderId)) {
                    log.warn("SECURITY_AUDIT event=FORBIDDEN_OWNER_MISMATCH tool=get_order_status callerUserId={} targetOrderId={}",
                            callerUserId, orderId);
                }
                throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Order not found");
            }
        }
        return toOrderSummary(order);
    }

    @Transactional(readOnly = true)
    public List<PaymentStatusDto> getPaymentStatus(Long orderId, Long callerUserId, boolean isAdmin) {
        // Reuses owner-isolated order verification (uniform 404 + audit log on mismatch)
        getOrderStatus(orderId, callerUserId, isAdmin);
        List<PaymentTransaction> txns = paymentTransactionRepository.findByOrder_IdOrderByCreateDateDesc(orderId);
        return txns.stream()
                .map(tx -> new PaymentStatusDto(
                        orderId,
                        tx.getProvider().name(),
                        tx.getTxnRef(),
                        tx.getAmount(),
                        tx.getStatus().name(),
                        tx.getResponseCode(),
                        tx.getCreateDate()
                ))
                .toList();
    }

    @Transactional(readOnly = true)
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

    @Transactional
    public AddToCartResponse addToCart(AddToCartToolRequest req) {
        AddToCartRequest cartRequest = new AddToCartRequest();
        cartRequest.setVariantId(req.variantId());
        cartRequest.setQuantity(req.quantity());
        return cartService.addToCart(cartRequest);
    }

    private BigDecimal effectivePrice(Product p) {
        return (p.getSalePrice() != null && p.getSalePrice().compareTo(BigDecimal.ZERO) > 0)
                ? p.getSalePrice()
                : p.getPrice();
    }

    private ProductDetailDto toProductDetail(Product product, String colorFilter, String sizeFilter) {
        String cf = colorFilter != null ? colorFilter.trim().toLowerCase(Locale.ROOT) : "";
        String sf = sizeFilter != null ? sizeFilter.trim().toLowerCase(Locale.ROOT) : "";
        List<VariantStockDto> variants = new ArrayList<>();
        if (product.getColors() != null) {
            for (ProductColor color : product.getColors()) {
                if (!cf.isEmpty() && (color.getColorName() == null
                        || !color.getColorName().toLowerCase(Locale.ROOT).contains(cf))) {
                    continue;
                }
                if (color.getVariants() != null) {
                    for (ProductVariant v : color.getVariants()) {
                        if (!sf.isEmpty() && (v.getSize() == null
                                || !v.getSize().toLowerCase(Locale.ROOT).equals(sf))) {
                            continue;
                        }
                        variants.add(new VariantStockDto(
                                v.getId(),
                                v.getSku(),
                                color.getColorName(),
                                v.getSize(),
                                v.getStock() != null ? v.getStock() : 0,
                                Boolean.TRUE.equals(v.getActive())
                        ));
                    }
                }
            }
        }
        return new ProductDetailDto(
                product.getId(),
                product.getName(),
                product.getDescription(),
                product.getCategory() != null ? product.getCategory().getName() : "Uncategorized",
                product.getType(),
                product.getPrice(),
                product.getSalePrice(),
                product.getProductStatus().name(),
                variants
        );
    }

    private CouponValidationDto invalidCoupon(Coupon coupon, String reason) {
        return new CouponValidationDto(
                false,
                coupon.getCode(),
                reason,
                coupon.getDiscountType().name(),
                coupon.getDiscountValue(),
                coupon.getMinimumOrderAmount(),
                coupon.getMaximumDiscount()
        );
    }

    @Transactional(readOnly = true)
    public AdminOrdersQueryResult queryAdminOrders(AdminOrdersQueryRequest req) {
        String pmFilter = req != null && req.paymentMethod() != null ? req.paymentMethod().trim().toUpperCase(Locale.ROOT) : "";
        String stFilter = req != null && req.status() != null ? req.status().trim().toUpperCase(Locale.ROOT) : "";
        boolean activeOnly = req != null && Boolean.TRUE.equals(req.activeOnly());
        int limit = (req != null && req.limit() != null) ? Math.min(Math.max(req.limit(), 1), 25) : 10;

        List<Order> allOrders = orderRepository.findAll(
                org.springframework.data.domain.Sort.by(org.springframework.data.domain.Sort.Direction.DESC, "createDate")
        );

        java.util.Set<String> terminalStatuses = java.util.Set.of("DELIVERED", "CANCELLED", "PAYMENT_FAILED", "REFUNDED");
        java.util.Map<String, Long> statusBreakdown = new java.util.LinkedHashMap<>();
        java.util.Map<String, Long> paymentBreakdown = new java.util.LinkedHashMap<>();
        BigDecimal totalAmount = BigDecimal.ZERO;
        List<Order> matched = new ArrayList<>();

        for (Order o : allOrders) {
            String pm = o.getPaymentMethod() != null ? o.getPaymentMethod().name().toUpperCase(Locale.ROOT) : "";
            String st = o.getOrderStatus() != null ? o.getOrderStatus().name().toUpperCase(Locale.ROOT) : "";

            if (!pmFilter.isEmpty() && !pmFilter.equals(pm)) {
                continue;
            }
            if (activeOnly && terminalStatuses.contains(st)) {
                continue;
            }
            if (!stFilter.isEmpty()) {
                if ("PENDING_OR_PROCESSING".equals(stFilter)) {
                    if (!st.equals("PENDING_PAYMENT") && !st.equals("PROCESSING") && !st.equals("PAID")) {
                        continue;
                    }
                } else if (!stFilter.equals(st)) {
                    continue;
                }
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

    @Transactional(readOnly = true)
    public LowStockQueryResult getLowStockProducts(LowStockQueryRequest req) {
        int threshold = (req != null && req.threshold() != null) ? req.threshold() : 10;
        int limit = (req != null && req.limit() != null) ? Math.min(Math.max(req.limit(), 1), 25) : 10;

        List<Product> allProducts = productRepository.findAll();
        long lowCount = 0;
        long outCount = 0;
        List<LowStockItemDto> lowItems = new ArrayList<>();

        for (Product p : allProducts) {
            int totalStock = 0;
            if (p.getColors() != null) {
                for (ProductColor c : p.getColors()) {
                    if (c.getVariants() != null) {
                        for (ProductVariant v : c.getVariants()) {
                            if (v.getStock() != null) totalStock += v.getStock();
                        }
                    }
                }
            }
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

        lowItems.sort(java.util.Comparator.comparingInt(LowStockItemDto::totalStock));
        return new LowStockQueryResult(lowCount, outCount, allProducts.size(), lowItems.stream().limit(limit).toList());
    }

    @Transactional(readOnly = true)
    public BestSellersQueryResult getBestSellingProducts(BestSellersQueryRequest req) {
        int limit = (req != null && req.limit() != null) ? Math.min(Math.max(req.limit(), 1), 25) : 8;
        java.util.Set<String> excludedStatuses = java.util.Set.of("CANCELLED", "PAYMENT_FAILED", "REFUNDED");

        List<Order> orders = orderRepository.findAll();
        java.util.Map<Long, Product> productMap = new java.util.HashMap<>();
        for (Product p : productRepository.findAll()) {
            productMap.put(p.getId(), p);
        }

        record Agg(String name, long units, BigDecimal revenue) {}
        java.util.Map<Long, Agg> stats = new java.util.HashMap<>();
        long countedOrders = 0;

        for (Order o : orders) {
            String st = o.getOrderStatus() != null ? o.getOrderStatus().name() : "";
            if (excludedStatuses.contains(st)) continue;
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
                    int stock = 0;
                    if (p != null && p.getColors() != null) {
                        for (ProductColor c : p.getColors()) {
                            if (c.getVariants() != null) {
                                for (ProductVariant v : c.getVariants()) {
                                    if (v.getStock() != null) stock += v.getStock();
                                }
                            }
                        }
                    }
                    return new BestSellerItemDto(
                            pid,
                            p != null ? p.getName() : agg.name(),
                            cat,
                            agg.units(),
                            agg.revenue(),
                            stock
                    );
                })
                .sorted(java.util.Comparator.comparingLong(BestSellerItemDto::unitsSold).reversed()
                        .thenComparing(BestSellerItemDto::revenueVnd, java.util.Comparator.reverseOrder()))
                .limit(limit)
                .toList();

        return new BestSellersQueryResult(countedOrders, ranked);
    }

    @Transactional(readOnly = true)
    public CustomerSummaryResult getCustomerSummary(CustomerSummaryRequest req) {
        int limit = (req != null && req.limit() != null) ? Math.min(Math.max(req.limit(), 1), 20) : 5;
        LocalDateTime cutoff = LocalDateTime.now().minusDays(30);
        java.util.Set<String> excludedStatuses = java.util.Set.of("CANCELLED", "PAYMENT_FAILED", "REFUNDED");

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
        java.util.Map<Long, BuyerAgg> buyerMap = new java.util.HashMap<>();
        for (Order o : orderRepository.findAll()) {
            String st = o.getOrderStatus() != null ? o.getOrderStatus().name() : "";
            if (excludedStatuses.contains(st) || o.getUser() == null) continue;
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
                .sorted(java.util.Comparator.comparing(BuyerAgg::spent, java.util.Comparator.reverseOrder()))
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

    private OrderSummaryDto toOrderSummary(Order o) {
        List<OrderItemBriefDto> itemDtos = o.getItems() == null ? List.of() : o.getItems().stream()
                .map(it -> new OrderItemBriefDto(
                        it.getProductId(),
                        it.getProductName(),
                        it.getColor(),
                        it.getSize(),
                        it.getQuantity() != null ? it.getQuantity() : 0,
                        it.getLineTotal() != null ? it.getLineTotal() : BigDecimal.ZERO
                ))
                .toList();
        return new OrderSummaryDto(
                o.getId(),
                o.getOrderStatus().name(),
                o.getSubtotal(),
                o.getShippingCost(),
                o.getDiscount(),
                o.getTotal(),
                o.getPaymentMethod().name(),
                o.getShippingMethod().name(),
                o.getCouponCode(),
                itemDtos.size(),
                o.getCreateDate(),
                o.getShippingRecipientName(),
                itemDtos
        );
    }
}
