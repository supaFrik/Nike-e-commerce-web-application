package vn.demo.nike.features.ai.mcp;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotNull;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.server.ResponseStatusException;
import vn.demo.nike.features.ai.feedback.AiFeedbackAndKpiService;
import vn.demo.nike.features.ai.hitl.AiHitlService;
import vn.demo.nike.features.ai.mcp.dto.AiToolDtos.*;
import vn.demo.nike.features.catalog.cart.dto.response.AddToCartResponse;
import vn.demo.nike.features.user.request.CurrentUserProvider;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/internal/ai/tools")
@RequiredArgsConstructor
public class AiMcpToolController {

    private final AiMcpToolService toolService;
    private final AiHitlService hitlService;
    private final AiFeedbackAndKpiService feedbackAndKpiService;
    private final CurrentUserProvider currentUserProvider;

    public record CancelOrderToolRequest(
            @NotNull Long orderId,
            boolean confirmed,
            String reason,
            String conversationSummary
    ) {}

    public record RequestRefundToolRequest(
            @NotNull Long orderId,
            String reason,
            boolean disputed,
            String conversationSummary
    ) {}

    public record AdjustStockToolRequest(
            @NotNull Long variantId,
            @NotNull Integer delta,
            String reason,
            String conversationSummary
    ) {}

    @GetMapping("/manifest")
    public List<Map<String, Object>> manifest() {
        List<String> allRoles = List.of("ROLE_GUEST", "ROLE_USER", "ROLE_SUPPORT", "ROLE_MANAGER", "ROLE_ADMIN");
        List<String> authedRoles = List.of("ROLE_USER", "ROLE_SUPPORT", "ROLE_MANAGER", "ROLE_ADMIN");
        List<String> staffRoles = List.of("ROLE_SUPPORT", "ROLE_MANAGER", "ROLE_ADMIN");

        return List.of(
                toolSpec("search_products", "READ", allRoles,
                        "Search VietWear live product catalog by name, category, or max price (VND).",
                        Map.of("type", "object", "properties", Map.of(
                                "query", Map.of("type", "string"),
                                "category", Map.of("type", "string"),
                                "size", Map.of("type", "string"),
                                "maxPrice", Map.of("type", "number"),
                                "limit", Map.of("type", "integer")
                        ))),
                toolSpec("get_product_detail", "READ", allRoles,
                        "Get live product details, pricing, and all colorway x size variants.",
                        Map.of("type", "object", "required", List.of("productId"), "properties", Map.of(
                                "productId", Map.of("type", "integer")
                        ))),
                toolSpec("check_variant_stock", "READ", allRoles,
                        "Check live stock count for a specific product colorway and size.",
                        Map.of("type", "object", "required", List.of("productId"), "properties", Map.of(
                                "productId", Map.of("type", "integer"),
                                "colorName", Map.of("type", "string"),
                                "size", Map.of("type", "string")
                        ))),
                toolSpec("validate_coupon", "READ", allRoles,
                        "Validate a VietWear promo code and check discount terms.",
                        Map.of("type", "object", "required", List.of("code"), "properties", Map.of(
                                "code", Map.of("type", "string"),
                                "orderSubtotal", Map.of("type", "number")
                        ))),
                toolSpec("list_my_orders", "READ", authedRoles,
                        "List the authenticated user's recent orders.",
                        Map.of("type", "object", "properties", Map.of())),
                toolSpec("get_order_status", "READ", authedRoles,
                        "Get live order status, pricing, and shipping method for an order owned by caller (or any order for staff).",
                        Map.of("type", "object", "required", List.of("orderId"), "properties", Map.of(
                                "orderId", Map.of("type", "integer")
                        ))),
                toolSpec("get_payment_status", "READ", authedRoles,
                        "Get live VNPay/COD payment transaction status for an authorized order.",
                        Map.of("type", "object", "required", List.of("orderId"), "properties", Map.of(
                                "orderId", Map.of("type", "integer")
                        ))),
                toolSpec("get_customer_360", "READ", staffRoles,
                        "Staff-only: retrieve customer profile, order count, and lifetime value (VND).",
                        Map.of("type", "object", "required", List.of("userId"), "properties", Map.of(
                                "userId", Map.of("type", "integer")
                        ))),
                toolSpec("add_to_cart", "WRITE", List.of("ROLE_USER"),
                        "Add a specific product variantId and quantity to the authenticated customer's cart.",
                        Map.of("type", "object", "required", List.of("variantId", "quantity"), "properties", Map.of(
                                "variantId", Map.of("type", "integer"),
                                "quantity", Map.of("type", "integer", "minimum", 1, "maximum", 10)
                        ))),
                toolSpec("cancel_order", "WRITE", authedRoles,
                        "Cancel a PENDING_PAYMENT order directly after explicit confirmation, or create a manager HITL ticket for PAID/PROCESSING/SHIPPING orders.",
                        Map.of("type", "object", "required", List.of("orderId", "confirmed"), "properties", Map.of(
                                "orderId", Map.of("type", "integer"),
                                "confirmed", Map.of("type", "boolean"),
                                "reason", Map.of("type", "string")
                        ))),
                toolSpec("request_refund", "WRITE", authedRoles,
                        "Submit a refund request (orders >= 500,000 VND or disputes are routed to Admin V2 HITL approval queue).",
                        Map.of("type", "object", "required", List.of("orderId"), "properties", Map.of(
                                "orderId", Map.of("type", "integer"),
                                "reason", Map.of("type", "string"),
                                "disputed", Map.of("type", "boolean")
                        ))),
                toolSpec("adjust_variant_stock", "WRITE", staffRoles,
                        "Staff-only: adjust 2D variant stock (SUPPORT routes to HITL approval; MANAGER/ADMIN executes with @Version optimistic locking).",
                        Map.of("type", "object", "required", List.of("variantId", "delta"), "properties", Map.of(
                                "variantId", Map.of("type", "integer"),
                                "delta", Map.of("type", "integer"),
                                "reason", Map.of("type", "string")
                        ))),
                toolSpec("get_sales_analytics", "READ", List.of("ROLE_MANAGER", "ROLE_ADMIN"),
                        "Manager/Admin-only: retrieve VietWear net revenue, total orders, depletion counts, HITL queue stats, and AI CSAT.",
                        Map.of("type", "object", "properties", Map.of())),
                toolSpec("query_admin_orders", "READ", staffRoles,
                        "Staff-only: query live orders filtered by paymentMethod (COD, VNPAY), status (PENDING_PAYMENT, PROCESSING, SHIPPING, DELIVERED, CANCELLED, PENDING_OR_PROCESSING), or activeOnly.",
                        Map.of("type", "object", "properties", Map.of(
                                "paymentMethod", Map.of("type", "string"),
                                "status", Map.of("type", "string"),
                                "activeOnly", Map.of("type", "boolean"),
                                "limit", Map.of("type", "integer")
                        ))),
                toolSpec("get_low_stock_products", "READ", staffRoles,
                        "Staff-only: list products whose total stock is at or below threshold (default 10) and out-of-stock counts.",
                        Map.of("type", "object", "properties", Map.of(
                                "threshold", Map.of("type", "integer"),
                                "limit", Map.of("type", "integer")
                        ))),
                toolSpec("get_best_selling_products", "READ", staffRoles,
                        "Staff-only: rank top-selling products by units sold and revenue (VND) across non-cancelled orders.",
                        Map.of("type", "object", "properties", Map.of(
                                "limit", Map.of("type", "integer")
                        ))),
                toolSpec("get_customer_summary", "READ", staffRoles,
                        "Staff-only: retrieve total customer count, new signups (last 30 days), locked accounts, and top buyers.",
                        Map.of("type", "object", "properties", Map.of(
                                "limit", Map.of("type", "integer")
                        )))
        );
    }

    @PreAuthorize("hasAnyRole('GUEST','USER','SUPPORT','MANAGER','ADMIN')")
    @PostMapping("/search_products")
    public List<ProductSummaryDto> searchProducts(@Valid @RequestBody SearchProductsRequest request) {
        return toolService.searchProducts(request);
    }

    @PreAuthorize("hasAnyRole('GUEST','USER','SUPPORT','MANAGER','ADMIN')")
    @PostMapping("/get_product_detail")
    public ProductDetailDto getProductDetail(@Valid @RequestBody ProductIdRequest request) {
        return toolService.getProductDetail(request.productId());
    }

    @PreAuthorize("hasAnyRole('GUEST','USER','SUPPORT','MANAGER','ADMIN')")
    @PostMapping("/check_variant_stock")
    public ProductDetailDto checkVariantStock(@Valid @RequestBody CheckStockRequest request) {
        return toolService.checkVariantStock(request);
    }

    @PreAuthorize("hasAnyRole('GUEST','USER','SUPPORT','MANAGER','ADMIN')")
    @PostMapping("/validate_coupon")
    public CouponValidationDto validateCoupon(@Valid @RequestBody ValidateCouponRequest request) {
        return toolService.validateCoupon(request);
    }

    @PreAuthorize("hasAnyRole('USER','SUPPORT','MANAGER','ADMIN')")
    @PostMapping("/list_my_orders")
    public List<OrderSummaryDto> listMyOrders() {
        return toolService.listMyOrders(requireUserId());
    }

    @PreAuthorize("hasAnyRole('USER','SUPPORT','MANAGER','ADMIN')")
    @PostMapping("/get_order_status")
    public OrderSummaryDto getOrderStatus(@Valid @RequestBody OrderIdRequest request) {
        return toolService.getOrderStatus(request.orderId(), requireUserId(), isStaff());
    }

    @PreAuthorize("hasAnyRole('USER','SUPPORT','MANAGER','ADMIN')")
    @PostMapping("/get_payment_status")
    public List<PaymentStatusDto> getPaymentStatus(@Valid @RequestBody OrderIdRequest request) {
        return toolService.getPaymentStatus(request.orderId(), requireUserId(), isStaff());
    }

    @PreAuthorize("hasAnyRole('SUPPORT','MANAGER','ADMIN')")
    @PostMapping("/get_customer_360")
    public Customer360Dto getCustomer360(@Valid @RequestBody Customer360Request request) {
        return toolService.getCustomer360(request.userId());
    }

    @PreAuthorize("hasRole('USER')")
    @PostMapping("/add_to_cart")
    public AddToCartResponse addToCart(@Valid @RequestBody AddToCartToolRequest request) {
        return toolService.addToCart(request);
    }

    @PreAuthorize("hasAnyRole('USER','SUPPORT','MANAGER','ADMIN')")
    @PostMapping("/cancel_order")
    public ResponseEntity<AiHitlService.MutationOutcome> cancelOrder(@Valid @RequestBody CancelOrderToolRequest request) {
        AiHitlService.MutationOutcome out = hitlService.cancelOrder(
                request.orderId(),
                request.confirmed(),
                request.reason(),
                request.conversationSummary(),
                requireUserId(),
                primaryRole(),
                isStaff()
        );
        return ResponseEntity.status("HITL_REQUIRED".equals(out.status()) ? HttpStatus.ACCEPTED : HttpStatus.OK).body(out);
    }

    @PreAuthorize("hasAnyRole('USER','SUPPORT','MANAGER','ADMIN')")
    @PostMapping("/request_refund")
    public ResponseEntity<AiHitlService.MutationOutcome> requestRefund(@Valid @RequestBody RequestRefundToolRequest request) {
        AiHitlService.MutationOutcome out = hitlService.requestRefund(
                request.orderId(),
                request.reason(),
                request.disputed(),
                request.conversationSummary(),
                requireUserId(),
                primaryRole(),
                isStaff()
        );
        return ResponseEntity.status(HttpStatus.ACCEPTED).body(out);
    }

    @PreAuthorize("hasAnyRole('SUPPORT','MANAGER','ADMIN')")
    @PostMapping("/adjust_variant_stock")
    public ResponseEntity<AiHitlService.MutationOutcome> adjustVariantStock(@Valid @RequestBody AdjustStockToolRequest request) {
        AiHitlService.MutationOutcome out = hitlService.adjustVariantStock(
                request.variantId(),
                request.delta(),
                request.reason(),
                request.conversationSummary(),
                requireUserId(),
                primaryRole(),
                canApproveHitl()
        );
        return ResponseEntity.status("HITL_REQUIRED".equals(out.status()) ? HttpStatus.ACCEPTED : HttpStatus.OK).body(out);
    }

    @PreAuthorize("hasAnyRole('MANAGER','ADMIN')")
    @PostMapping("/get_sales_analytics")
    public AiFeedbackAndKpiService.AiBusinessKpiDto getSalesAnalytics() {
        return feedbackAndKpiService.getBusinessKpis();
    }

    @PreAuthorize("hasAnyRole('SUPPORT','MANAGER','ADMIN')")
    @PostMapping("/query_admin_orders")
    public AdminOrdersQueryResult queryAdminOrders(@Valid @RequestBody(required = false) AdminOrdersQueryRequest request) {
        return toolService.queryAdminOrders(request);
    }

    @PreAuthorize("hasAnyRole('SUPPORT','MANAGER','ADMIN')")
    @PostMapping("/get_low_stock_products")
    public LowStockQueryResult getLowStockProducts(@Valid @RequestBody(required = false) LowStockQueryRequest request) {
        return toolService.getLowStockProducts(request);
    }

    @PreAuthorize("hasAnyRole('SUPPORT','MANAGER','ADMIN')")
    @PostMapping("/get_best_selling_products")
    public BestSellersQueryResult getBestSellingProducts(@Valid @RequestBody(required = false) BestSellersQueryRequest request) {
        return toolService.getBestSellingProducts(request);
    }

    @PreAuthorize("hasAnyRole('SUPPORT','MANAGER','ADMIN')")
    @PostMapping("/get_customer_summary")
    public CustomerSummaryResult getCustomerSummary(@Valid @RequestBody(required = false) CustomerSummaryRequest request) {
        return toolService.getCustomerSummary(request);
    }

    private Long requireUserId() {
        Long userId = currentUserProvider.getCurrentUserId();
        if (userId == null) {
            throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Authenticated user required");
        }
        return userId;
    }

    private boolean isStaff() {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        return auth != null && auth.getAuthorities().stream()
                .anyMatch(a -> List.of("ROLE_ADMIN", "ROLE_MANAGER", "ROLE_SUPPORT").contains(a.getAuthority()));
    }

    private boolean canApproveHitl() {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        return auth != null && auth.getAuthorities().stream()
                .anyMatch(a -> List.of("ROLE_ADMIN", "ROLE_MANAGER").contains(a.getAuthority()));
    }

    private String primaryRole() {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth == null || auth.getAuthorities() == null) {
            return "ROLE_USER";
        }
        return auth.getAuthorities().stream()
                .map(GrantedAuthority::getAuthority)
                .filter(a -> a.startsWith("ROLE_"))
                .findFirst()
                .orElse("ROLE_USER");
    }

    private Map<String, Object> toolSpec(
            String name, String operationType, List<String> allowedRoles, String description, Map<String, Object> inputSchema
    ) {
        return Map.of(
                "name", name,
                "operation_type", operationType,
                "allowed_roles", allowedRoles,
                "description", description,
                "input_schema", inputSchema
        );
    }
}
