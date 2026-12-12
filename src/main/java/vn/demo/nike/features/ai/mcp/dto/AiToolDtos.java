package vn.demo.nike.features.ai.mcp.dto;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

public final class AiToolDtos {

    private AiToolDtos() {}

    public record SearchProductsRequest(
            @Size(max = 120) String query,
            @Size(max = 80) String category,
            @Size(max = 50) String size,
            BigDecimal maxPrice,
            @Min(1) @Max(20) Integer limit
    ) {}

    public record ProductSummaryDto(
            Long id,
            String name,
            String category,
            String type,
            BigDecimal price,
            BigDecimal salePrice,
            String status,
            int colorwayCount,
            String imageUrl
    ) {
        public ProductSummaryDto(
                Long id,
                String name,
                String category,
                String type,
                BigDecimal price,
                BigDecimal salePrice,
                String status,
                int colorwayCount
        ) {
            this(id, name, category, type, price, salePrice, status, colorwayCount, null);
        }
    }

    public record ProductIdRequest(@NotNull Long productId) {}

    public record VariantStockDto(
            Long variantId,
            String sku,
            String colorName,
            String size,
            int stock,
            boolean active
    ) {}

    public record ProductDetailDto(
            Long id,
            String name,
            String description,
            String category,
            String type,
            BigDecimal price,
            BigDecimal salePrice,
            String status,
            List<VariantStockDto> variants
    ) {}

    public record CheckStockRequest(
            @NotNull Long productId,
            @Size(max = 100) String colorName,
            @Size(max = 50) String size
    ) {}

    public record ValidateCouponRequest(
            @NotBlank @Size(max = 50) String code,
            BigDecimal orderSubtotal
    ) {}

    public record CouponValidationDto(
            boolean valid,
            String code,
            String reason,
            String discountType,
            BigDecimal discountValue,
            BigDecimal minimumOrderAmount,
            BigDecimal maximumDiscount
    ) {}

    public record OrderIdRequest(@NotNull Long orderId) {}

    public record OrderItemBriefDto(
            Long productId,
            String productName,
            String color,
            String size,
            int quantity,
            BigDecimal lineTotal
    ) {}

    public record OrderSummaryDto(
            Long orderId,
            String status,
            BigDecimal subtotal,
            BigDecimal shippingCost,
            BigDecimal discount,
            BigDecimal total,
            String paymentMethod,
            String shippingMethod,
            String couponCode,
            int itemCount,
            LocalDateTime createdAt,
            String recipientName,
            List<OrderItemBriefDto> items
    ) {
        public OrderSummaryDto(
                Long orderId,
                String status,
                BigDecimal subtotal,
                BigDecimal shippingCost,
                BigDecimal discount,
                BigDecimal total,
                String paymentMethod,
                String shippingMethod,
                String couponCode,
                int itemCount,
                LocalDateTime createdAt
        ) {
            this(orderId, status, subtotal, shippingCost, discount, total, paymentMethod, shippingMethod,
                    couponCode, itemCount, createdAt, null, List.of());
        }
    }

    public record PaymentStatusDto(
            Long orderId,
            String provider,
            String txnRef,
            BigDecimal amount,
            String status,
            String responseCode,
            LocalDateTime createdAt
    ) {}

    public record Customer360Request(@NotNull Long userId) {}

    public record Customer360Dto(
            Long userId,
            String username,
            String fullName,
            String email,
            String role,
            boolean locked,
            long totalOrders,
            BigDecimal lifetimeValueVnd
    ) {}

    public record AddToCartToolRequest(
            @NotNull Long variantId,
            @NotNull @Min(1) @Max(10) Integer quantity
    ) {}

    public record AdminOrdersQueryRequest(
            @Size(max = 30) String paymentMethod,
            @Size(max = 40) String status,
            Boolean activeOnly,
            @Min(1) @Max(25) Integer limit
    ) {}

    public record AdminOrderBriefDto(
            Long orderId,
            String orderCode,
            String recipientName,
            String status,
            String paymentMethod,
            BigDecimal total,
            LocalDateTime createdAt
    ) {}

    public record AdminOrdersQueryResult(
            long totalMatching,
            BigDecimal totalAmountVnd,
            java.util.Map<String, Long> statusBreakdown,
            java.util.Map<String, Long> paymentBreakdown,
            List<AdminOrderBriefDto> orders
    ) {}

    public record LowStockQueryRequest(
            @Min(0) @Max(100) Integer threshold,
            @Min(1) @Max(25) Integer limit
    ) {}

    public record LowStockItemDto(
            Long productId,
            String name,
            String category,
            int totalStock,
            String status
    ) {}

    public record LowStockQueryResult(
            long lowStockCount,
            long outOfStockCount,
            long totalProducts,
            List<LowStockItemDto> items
    ) {}

    public record BestSellersQueryRequest(
            @Min(1) @Max(25) Integer limit
    ) {}

    public record BestSellerItemDto(
            Long productId,
            String name,
            String category,
            long unitsSold,
            BigDecimal revenueVnd,
            int currentStock
    ) {}

    public record BestSellersQueryResult(
            long totalOrdersCounted,
            List<BestSellerItemDto> items
    ) {}

    public record CustomerSummaryRequest(
            @Min(1) @Max(20) Integer limit
    ) {}

    public record TopBuyerDto(
            Long userId,
            String fullName,
            String email,
            long orderCount,
            BigDecimal totalSpentVnd
    ) {}

    public record CustomerSummaryResult(
            long totalCustomers,
            long newCustomersLast30Days,
            long lockedCustomers,
            long totalStaff,
            List<TopBuyerDto> topBuyers
    ) {}
}
