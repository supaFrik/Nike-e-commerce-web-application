package vn.demo.nike.features.catalog.product.service;

import vn.demo.nike.features.catalog.product.dto.request.ProductListItemView;
import vn.demo.nike.features.catalog.product.entity.Product;
import vn.demo.nike.features.catalog.product.entity.ProductColor;
import vn.demo.nike.features.catalog.product.entity.ProductImage;
import vn.demo.nike.shared.util.ProductImageUrlResolverUtil;
import vn.demo.nike.shared.util.StringUtil;

import java.util.Comparator;
import java.util.List;
import java.util.Objects;

/**
 * Shared pure selector for deterministic product/color image resolution and color ordering.
 */
public final class ProductImageSelector {

    private static final Comparator<ProductColor> COLOR_ORDER =
            Comparator.comparing(ProductColor::getDisplayOrder, Comparator.nullsLast(Integer::compareTo));

    private static final Comparator<ProductImage> IMAGE_ORDER =
            Comparator.comparing((ProductImage img) -> Boolean.TRUE.equals(img.getIsMainForColor()), Comparator.reverseOrder())
                    .thenComparing(ProductImage::getOrderIndex, Comparator.nullsLast(Integer::compareTo));

    private ProductImageSelector() {
    }

    public static List<ProductColor> sortColors(Product product) {
        if (product == null || product.getColors() == null || product.getColors().isEmpty()) {
            return List.of();
        }
        return product.getColors().stream()
                .filter(Objects::nonNull)
                .sorted(COLOR_ORDER)
                .toList();
    }

    public static String resolveColorMainImage(ProductColor color) {
        if (color == null || color.getImages() == null || color.getImages().isEmpty()) {
            return null;
        }
        return color.getImages().stream()
                .filter(Objects::nonNull)
                .sorted(IMAGE_ORDER)
                .map(ProductImage::getUrl)
                .map(ProductImageUrlResolverUtil::toPublicUrl)
                .filter(url -> url != null && !url.isBlank())
                .findFirst()
                .orElse(null);
    }

    public static String resolveProductMainImage(Product product) {
        return sortColors(product).stream()
                .map(ProductImageSelector::resolveColorMainImage)
                .filter(Objects::nonNull)
                .findFirst()
                .orElse(null);
    }

    public static String resolveProductImageForColorName(Product product, String colorName) {
        if (product == null || product.getColors() == null || product.getColors().isEmpty()) {
            return null;
        }
        String normalizedColor = StringUtil.trimToNull(colorName);
        if (normalizedColor != null) {
            String matched = sortColors(product).stream()
                    .filter(color -> normalizedColor.equalsIgnoreCase(StringUtil.trimToNull(color.getColorName())))
                    .map(ProductImageSelector::resolveColorMainImage)
                    .filter(Objects::nonNull)
                    .findFirst()
                    .orElse(null);
            if (matched != null) {
                return matched;
            }
        }
        return resolveProductMainImage(product);
    }

    public static List<String> extractColorHexes(Product product) {
        return sortColors(product).stream()
                .map(ProductColor::getHexCode)
                .map(StringUtil::trimToNull)
                .filter(Objects::nonNull)
                .toList();
    }

    public static List<ProductListItemView.ColorThumbnail> extractColorThumbnails(Product product) {
        return sortColors(product).stream()
                .map(color -> {
                    String imgUrl = resolveColorMainImage(color);
                    if (imgUrl == null) {
                        return null;
                    }
                    return new ProductListItemView.ColorThumbnail(
                            color.getId(),
                            color.getColorName(),
                            color.getHexCode(),
                            imgUrl
                    );
                })
                .filter(Objects::nonNull)
                .toList();
    }
}
