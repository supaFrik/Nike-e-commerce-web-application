package vn.demo.nike.features.admin.product.dto.response;

import java.math.BigDecimal;
import java.util.List;

public record AdminProductVariantMatrixResponse(
        Long productId,
        String productName,
        String categoryName,
        BigDecimal price,
        BigDecimal salePrice,
        String statusLabel,
        String imageUrl,
        int totalStock,
        List<ColorwayGroup> colorways
) {
    public record ColorwayGroup(
            Long colorId,
            String colorName,
            String hexCode,
            String imageUrl,
            List<VariantItem> variants
    ) {}

    public record VariantItem(
            Long variantId,
            String sku,
            String size,
            Integer stock,
            Boolean active,
            Long version
    ) {}
}
