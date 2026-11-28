package vn.demo.nike.features.admin.category.dto.request;

import jakarta.validation.constraints.NotNull;

public record AdminCategoryProductReassignRequest(
        @NotNull(message = "Product ID is required")
        Long productId,

        @NotNull(message = "Target category ID is required")
        Long targetCategoryId
) {
}
