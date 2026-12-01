package vn.demo.nike.features.catalog.product.dto.request;

import lombok.AllArgsConstructor;
import lombok.Getter;
import vn.demo.nike.features.catalog.product.enums.ProductStatus;

import java.math.BigDecimal;
import java.util.List;

@Getter
@AllArgsConstructor
public class ProductListItemView {
    private final Long id;
    private final String name;
    private final BigDecimal price;
    private final BigDecimal salePrice;
    private final boolean hasSale;
    private final ProductStatus status;
    private final String type;
    private final String categoryName;
    private final String heroImg;
    private final int colorCount;
    private final List<String> colorHexes;

    public ProductListItemView(Long id, String name, BigDecimal price, BigDecimal salePrice, boolean hasSale,
                               ProductStatus status, String type, String categoryName, String heroImg, int colorCount) {
        this(id, name, price, salePrice, hasSale, status, type, categoryName, heroImg, colorCount, List.of());
    }

    public ProductListItemView withColorHexes(List<String> colorHexes) {
        return new ProductListItemView(
                id, name, price, salePrice, hasSale, status, type, categoryName, heroImg, colorCount,
                colorHexes != null ? colorHexes : List.of()
        );
    }
}
