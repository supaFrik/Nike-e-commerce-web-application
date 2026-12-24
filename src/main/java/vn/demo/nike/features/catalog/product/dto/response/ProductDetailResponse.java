package vn.demo.nike.features.catalog.product.dto.response;

import lombok.AllArgsConstructor;
import lombok.Getter;

import java.math.BigDecimal;
import java.util.List;

@Getter
@AllArgsConstructor
public class ProductDetailResponse {
    private final Long id;
    private final String name;
    private final BigDecimal price;
    private final BigDecimal salePrice;
    private final String description;
    private final String type;
    private final String categoryName;
    private final String productStatus;
    private final List<ProductColorDetailResponse> colors;
    private final String model3dUrl;

    public ProductDetailResponse(Long id, String name, BigDecimal price, BigDecimal salePrice,
                                 String description, String type, String categoryName,
                                 String productStatus, List<ProductColorDetailResponse> colors) {
        this(id, name, price, salePrice, description, type, categoryName, productStatus, colors, null);
    }
}
