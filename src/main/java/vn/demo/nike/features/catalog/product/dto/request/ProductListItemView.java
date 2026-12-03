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
    private final List<ColorThumbnail> colorThumbnails;

    @Getter
    @AllArgsConstructor
    public static class ColorThumbnail {
        private final Long colorId;
        private final String colorName;
        private final String hexCode;
        private final String imageUrl;
    }

    public ProductListItemView(Long id, String name, BigDecimal price, BigDecimal salePrice, boolean hasSale,
                               ProductStatus status, String type, String categoryName, String heroImg, int colorCount) {
        this(id, name, price, salePrice, hasSale, status, type, categoryName, heroImg, colorCount, List.of(), List.of());
    }

    public ProductListItemView(Long id, String name, BigDecimal price, BigDecimal salePrice, boolean hasSale,
                               ProductStatus status, String type, String categoryName, String heroImg, int colorCount,
                               List<String> colorHexes) {
        this(id, name, price, salePrice, hasSale, status, type, categoryName, heroImg, colorCount, colorHexes, List.of());
    }

    public ProductListItemView withColorHexes(List<String> colorHexes) {
        return new ProductListItemView(
                id, name, price, salePrice, hasSale, status, type, categoryName, heroImg, colorCount,
                colorHexes != null ? colorHexes : List.of(), colorThumbnails
        );
    }

    public ProductListItemView withColorData(List<String> colorHexes, List<ColorThumbnail> colorThumbnails) {
        return new ProductListItemView(
                id, name, price, salePrice, hasSale, status, type, categoryName, heroImg, colorCount,
                colorHexes != null ? colorHexes : List.of(),
                colorThumbnails != null ? colorThumbnails : List.of()
        );
    }
}
