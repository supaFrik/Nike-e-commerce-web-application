package vn.demo.nike.features.catalog.product.dto.response;

import vn.demo.nike.features.catalog.product.dto.request.ProductListItemView;
import vn.demo.nike.features.catalog.product.entity.Product;
import vn.demo.nike.features.catalog.product.entity.ProductColor;
import vn.demo.nike.features.catalog.product.entity.ProductImage;
import vn.demo.nike.features.catalog.product.entity.ProductVariant;
import vn.demo.nike.shared.util.ProductImageUrlResolverUtil;

import java.util.Comparator;
import java.util.List;
import java.util.Objects;

/**
 * Mapper class to convert Product domain entities
 * into various response DTOs for API queries.
 */

public class ProductQueryResponseMapper {

    public static ProductDetailResponse toProductDetailResponse(Product product) {
        String categoryName = product.getCategory() != null ? product.getCategory().getName() : "Uncategorized";
        String status = product.getProductStatus() != null ? product.getProductStatus().getDisplayName() : "Unavailable";

        return new ProductDetailResponse(
                product.getId(),
                product.getName(),
                product.getPrice(),
                product.getSalePrice(),
                product.getDescription(),
                categoryName,
                status,
                mapColors(product)
        );
    }

    public static ProductSummaryResponse toProductSummaryResponse(Product product) {
        return new ProductSummaryResponse(
                product.getId(),
                product.getName(),
                product.getPrice(),
                product.getCategory() != null ? product.getCategory().getName() : "Uncategorized",
                resolveThumbnail(product)
        );
    }

    public static ProductListItemView toProductListItemView(ProductListItemView product) {
        return new ProductListItemView(
                product.getId(),
                product.getName(),
                product.getPrice(),
                product.getSalePrice(),
                product.isHasSale(),
                product.getStatus(),
                product.getType(),
                product.getCategoryName(),
                ProductImageUrlResolverUtil.toPublicUrl(product.getHeroImg()),
                product.getColorCount()
        );
    }

    private static List<ProductColorDetailResponse> mapColors(Product product) {
        if (product.getColors() == null) {
            return List.of();
        }

        return product.getColors().stream()
                .sorted(Comparator.comparing(
                        ProductColor::getDisplayOrder,
                        Comparator.nullsLast(Integer::compareTo)
                ))
                .map(color -> new ProductColorDetailResponse(
                        color.getId(),
                        color.getColorName(),
                        color.getHexCode(),
                        color.getDisplayOrder(),
                        mapImages(color),
                        mapVariants(color)
                ))
                .toList();
    }

    private static List<ProductImageDetailResponse> mapImages(ProductColor color) {
        if (color.getImages() == null) {
            return List.of();
        }

        return color.getImages().stream()
                .sorted(Comparator.comparing(ProductImage::getOrderIndex, Comparator.nullsLast(Integer::compareTo)))
                .map(image -> new ProductImageDetailResponse(
                        image.getId(),
                        ProductImageUrlResolverUtil.toPublicUrl(image.getUrl()),
                        image.getTitle(),
                        image.getAltText(),
                        image.getIsMainForColor(),
                        image.getOrderIndex()
                ))
                .toList();
    }

    private static List<ProductVariantDetailResponse> mapVariants(ProductColor color) {
        if (color.getVariants() == null) {
            return List.of();
        }

        return color.getVariants().stream()
                .sorted(Comparator.comparing(ProductVariant::getSize))
                .map(variant -> new ProductVariantDetailResponse(
                        variant.getId(),
                        variant.getSku(),
                        variant.getSize(),
                        variant.getStock(),
                        variant.getActive()
                ))
                .toList();
    }

    private static String resolveThumbnail(Product product) {
        if (product.getColors() == null || product.getColors().isEmpty()) return null;

        return product.getColors().stream()
                .sorted(Comparator.comparing(ProductColor::getDisplayOrder, Comparator.nullsLast(Integer::compareTo)))
                .map(ProductColor::getImages)
                .filter(images -> images != null && !images.isEmpty())
                .findFirst()
                .map(images -> images.stream().filter(ProductImage::getIsMainForColor).findFirst().orElse(images.get(0)))
                .map(img -> ProductImageUrlResolverUtil.toPublicUrl(img.getUrl()))
                .orElse(null);
    }
}
