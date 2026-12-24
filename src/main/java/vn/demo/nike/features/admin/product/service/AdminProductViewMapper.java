package vn.demo.nike.features.admin.product.service;

import org.springframework.stereotype.Component;
import vn.demo.nike.features.admin.product.dto.response.AdminCreatedProductResponse;
import vn.demo.nike.features.admin.product.dto.response.AdminProductCategoryOptionResponse;
import vn.demo.nike.features.admin.product.dto.response.AdminProductFormResponse;
import vn.demo.nike.features.admin.product.dto.response.AdminProductVariantMatrixResponse;
import vn.demo.nike.features.catalog.category.entity.Category;
import vn.demo.nike.features.catalog.product.entity.Product;
import vn.demo.nike.features.catalog.product.entity.ProductColor;
import vn.demo.nike.features.catalog.product.entity.ProductVariant;
import vn.demo.nike.features.catalog.product.service.ProductImageSelector;
import vn.demo.nike.shared.util.ProductImageUrlResolverUtil;

import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;

@Component
public class AdminProductViewMapper {

    public AdminCreatedProductResponse toCreatedResponse(Product savedProduct) {
        return new AdminCreatedProductResponse(
                savedProduct.getId(),
                savedProduct.getName(),
                savedProduct.getCategory().getName(),
                savedProduct.getProductStatus()
        );
    }

    public AdminProductCategoryOptionResponse toCategoryOption(Category category) {
        return new AdminProductCategoryOptionResponse(category.getId(), category.getName());
    }

    public AdminProductFormResponse toProductForm(Product product) {
        List<AdminProductFormResponse.AdminColorFormItem> colors = product.getColors().stream()
                .sorted(Comparator.comparing(color -> defaultOrder(color.getDisplayOrder())))
                .map(color -> new AdminProductFormResponse.AdminColorFormItem(
                        color.getColorName(),
                        color.getHexCode(),
                        color.getDisplayOrder(),
                        color.getImages().stream()
                                .sorted(Comparator.comparing(image -> defaultOrder(image.getOrderIndex())))
                                .map(image -> new AdminProductFormResponse.AdminImageFormItem(
                                        image.getId(),
                                        ProductImageUrlResolverUtil.toPublicUrl(image.getUrl()),
                                        image.getTitle(),
                                        image.getAltText(),
                                        image.getOrderIndex(),
                                        image.getIsMainForColor()
                                ))
                                .toList(),
                        color.getVariants().stream()
                                .sorted(Comparator.comparing(ProductVariant::getSize))
                                .map(variant -> new AdminProductFormResponse.AdminVariantFormItem(
                                        variant.getSku(),
                                        variant.getSize(),
                                        variant.getStock(),
                                        variant.getActive()
                                ))
                                .toList()
                ))
                .toList();

        return new AdminProductFormResponse(
                product.getId(),
                product.getName(),
                product.getDescription(),
                product.getType(),
                product.getCategory().getId(),
                product.getProductStatus(),
                product.getPrice(),
                product.getSalePrice(),
                product.getModel3dUrl(),
                colors
        );
    }

    public AdminProductVariantMatrixResponse toVariantMatrix(Product product) {
        String mainImg = null;
        int totalStock = 0;

        List<AdminProductVariantMatrixResponse.ColorwayGroup> colorways = new ArrayList<>();
        for (ProductColor color : product.getColors()) {
            String colorImg = ProductImageSelector.resolveColorMainImage(color);
            if (mainImg == null) {
                mainImg = colorImg;
            }

            List<AdminProductVariantMatrixResponse.VariantItem> variantItems = new ArrayList<>();
            if (color.getVariants() != null) {
                for (ProductVariant v : color.getVariants()) {
                    int st = v.getStock() != null ? v.getStock() : 0;
                    totalStock += st;
                    variantItems.add(new AdminProductVariantMatrixResponse.VariantItem(
                            v.getId(),
                            v.getSku(),
                            v.getSize(),
                            st,
                            v.getActive(),
                            v.getVersion()
                    ));
                }
            }
            variantItems.sort(Comparator.comparing(AdminProductVariantMatrixResponse.VariantItem::size));

            colorways.add(new AdminProductVariantMatrixResponse.ColorwayGroup(
                    color.getId(),
                    color.getColorName(),
                    color.getHexCode(),
                    colorImg,
                    variantItems
            ));
        }

        return new AdminProductVariantMatrixResponse(
                product.getId(),
                product.getName(),
                product.getCategory() != null ? product.getCategory().getName() : "Chưa phân loại",
                product.getPrice(),
                product.getSalePrice(),
                product.getProductStatus() != null ? product.getProductStatus().name() : "ACTIVE",
                mainImg,
                totalStock,
                colorways
        );
    }

    private Integer defaultOrder(Integer value) {
        return value == null ? Integer.MAX_VALUE : value;
    }
}
