package vn.demo.nike.features.admin.product.dto.request;

import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;
import java.util.List;

public record AdminStockUpdateRequest(
        @NotEmpty(message = "Danh sách thay đổi tồn kho không được để trống")
        List<VariantStockItem> items
) {
    public record VariantStockItem(
            @NotNull(message = "ID biến thể không được để trống")
            Long variantId,
            @NotNull(message = "Số lượng tồn kho không được để trống")
            Integer stock,
            Long expectedVersion
    ) {}
}
