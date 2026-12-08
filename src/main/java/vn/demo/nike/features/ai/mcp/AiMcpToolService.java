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
import vn.demo.nike.infras.payment.vnpay.entity.PaymentTransaction;
import vn.demo.nike.infras.payment.vnpay.repository.PaymentTransactionRepository;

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
                .filter(p -> cat.isEmpty()
                        || (p.getCategory() != null && p.getCategory().getName() != null
                        && p.getCategory().getName().toLowerCase(Locale.ROOT).contains(cat)))
                .filter(p -> req.maxPrice() == null || effectivePrice(p).compareTo(req.maxPrice()) <= 0)
                .limit(limit)
                .map(p -> new ProductSummaryDto(
                        p.getId(),
                        p.getName(),
                        p.getCategory() != null ? p.getCategory().getName() : "Uncategorized",
                        p.getType(),
                        p.getPrice(),
                        p.getSalePrice(),
                        p.getProductStatus().name(),
                        p.getColors() != null ? p.getColors().size() : 0
                ))
                .toList();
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

    private OrderSummaryDto toOrderSummary(Order o) {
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
                o.getItems() != null ? o.getItems().size() : 0,
                o.getCreateDate()
        );
    }
}
