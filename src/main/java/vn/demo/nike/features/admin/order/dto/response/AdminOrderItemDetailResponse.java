package vn.demo.nike.features.admin.order.dto.response;

import java.math.BigDecimal;

public record AdminOrderItemDetailResponse(
        Long id,
        Long productId,
        Long variantId,
        String sku,
        String productName,
        String size,
        String color,
        BigDecimal unitPrice,
        Integer quantity,
        BigDecimal lineTotal,
        String imageUrl
) {}
