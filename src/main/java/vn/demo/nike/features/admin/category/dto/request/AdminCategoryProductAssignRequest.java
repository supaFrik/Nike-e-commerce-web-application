package vn.demo.nike.features.admin.category.dto.request;

import jakarta.validation.constraints.NotEmpty;

import java.util.List;

public record AdminCategoryProductAssignRequest(
        @NotEmpty(message = "At least one product ID is required")
        List<Long> productIds
) {
}
