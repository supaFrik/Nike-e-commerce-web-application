package vn.demo.nike.features.admin.category.dto.response;

import java.math.BigDecimal;

public record AdminCategoryProductItemResponse(
        Long id,
        String name,
        String sku,
        String categoryName,
        BigDecimal price,
        BigDecimal salePrice,
        int stock,
        String imageUrl,
        String statusLabel
) {
}
