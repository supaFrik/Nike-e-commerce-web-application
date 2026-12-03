package vn.demo.nike.features.catalog.product.service;

import org.junit.jupiter.api.Test;
import vn.demo.nike.features.catalog.product.entity.Product;
import vn.demo.nike.features.catalog.product.entity.ProductColor;
import vn.demo.nike.features.catalog.product.entity.ProductImage;

import java.util.List;

import static org.junit.jupiter.api.Assertions.*;

class ProductImageSelectorTest {

    private ProductImage image(String url, boolean isMain, Integer orderIndex) {
        ProductImage img = new ProductImage();
        img.setUrl(url);
        img.setIsMainForColor(isMain);
        img.setOrderIndex(orderIndex);
        return img;
    }

    private ProductColor color(String name, String hex, Integer displayOrder, List<ProductImage> images) {
        ProductColor c = new ProductColor();
        c.setColorName(name);
        c.setHexCode(hex);
        c.setDisplayOrder(displayOrder);
        c.setImages(images);
        return c;
    }

    @Test
    void sortColors_ordersByDisplayOrderNullsLast() {
        Product product = new Product();
        ProductColor second = color("White", "#FFFFFF", 2, List.of());
        ProductColor unindexed = color("Red", "#FF0000", null, List.of());
        ProductColor first = color("Black", "#000000", 1, List.of());
        product.setColors(List.of(second, unindexed, first));

        List<ProductColor> sorted = ProductImageSelector.sortColors(product);

        assertEquals(List.of("Black", "White", "Red"), sorted.stream().map(ProductColor::getColorName).toList());
    }

    @Test
    void resolveColorMainImage_prioritizesMainOverOrderIndexAndResolvesPublicUrl() {
        ProductColor c = color("Black", "#000", 1, List.of(
                image("side.jpg", false, 0),
                image("uploads/products/main.jpg", true, 3)
        ));

        assertEquals("/uploads/products/main.jpg", ProductImageSelector.resolveColorMainImage(c));
    }

    @Test
    void resolveColorMainImage_fallsBackToLowestOrderIndexWhenNoMainImage() {
        ProductColor c = color("Black", "#000", 1, List.of(
                image("second.jpg", false, 2),
                image("first.jpg", false, 1),
                image("last.jpg", false, null)
        ));

        assertEquals("/uploads/products/first.jpg", ProductImageSelector.resolveColorMainImage(c));
    }

    @Test
    void resolveProductMainImage_returnsNullWhenProductOrColorsMissing() {
        assertNull(ProductImageSelector.resolveProductMainImage(null));
        Product empty = new Product();
        empty.setColors(List.of());
        assertNull(ProductImageSelector.resolveProductMainImage(empty));
    }

    @Test
    void resolveProductImageForColorName_matchesCaseInsensitivelyAndFallsBackToFirstAvailableColor() {
        ProductColor black = color("Black", "#000", 1, List.of(image("black.jpg", true, 0)));
        ProductColor white = color("White", "#FFF", 2, List.of(image("white.jpg", true, 0)));
        Product product = new Product();
        product.setColors(List.of(black, white));

        assertEquals("/uploads/products/white.jpg",
                ProductImageSelector.resolveProductImageForColorName(product, "  white "));
        assertEquals("/uploads/products/black.jpg",
                ProductImageSelector.resolveProductImageForColorName(product, "Blue"));
    }

    @Test
    void extractColorHexes_filtersBlankAndPreservesDisplayOrder() {
        Product product = new Product();
        product.setColors(List.of(
                color("White", " #FFF ", 2, List.of()),
                color("Empty", "   ", 0, List.of()),
                color("Black", "#000", 1, List.of())
        ));

        assertEquals(List.of("#000", "#FFF"), ProductImageSelector.extractColorHexes(product));
    }
}
