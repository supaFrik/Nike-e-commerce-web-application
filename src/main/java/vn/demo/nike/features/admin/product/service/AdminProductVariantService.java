package vn.demo.nike.features.admin.product.service;

import lombok.RequiredArgsConstructor;
import org.springframework.orm.ObjectOptimisticLockingFailureException;
import org.springframework.stereotype.Service;
import vn.demo.nike.features.admin.product.dto.request.AdminProductColorRequest;
import vn.demo.nike.features.admin.product.dto.request.AdminProductCreateRequest;
import vn.demo.nike.features.admin.product.dto.request.AdminProductVariantRequest;
import vn.demo.nike.features.admin.product.dto.request.AdminStockUpdateRequest;
import vn.demo.nike.features.catalog.product.entity.Product;
import vn.demo.nike.features.catalog.product.entity.ProductColor;
import vn.demo.nike.features.catalog.product.entity.ProductImage;
import vn.demo.nike.features.catalog.product.entity.ProductVariant;
import vn.demo.nike.features.catalog.product.service.ProductInventoryService;
import vn.demo.nike.shared.util.StringUtil;

import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.Set;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class AdminProductVariantService {

    private final ProductInventoryService productInventoryService;

    public Map<Long, ProductImage> indexExistingImages(Product product) {
        Map<Long, ProductImage> existingImages = new HashMap<>();
        for (ProductColor color : product.getColors()) {
            for (ProductImage image : color.getImages()) {
                existingImages.put(image.getId(), image);
            }
        }
        return existingImages;
    }

    public List<Long> collectVariantIds(Product product) {
        return product.getColors().stream()
                .flatMap(color -> color.getVariants().stream())
                .map(ProductVariant::getId)
                .filter(Objects::nonNull)
                .collect(Collectors.toList());
    }

    public List<Long> collectRemovedVariantIds(Product product, AdminProductCreateRequest request) {
        Set<String> submittedVariantKeys = request.getColors().stream()
                .flatMap(color -> color.getVariants().stream()
                        .map(variant -> variantKey(color, variant)))
                .collect(Collectors.toSet());

        return product.getColors().stream()
                .flatMap(color -> color.getVariants().stream()
                        .filter(variant -> !submittedVariantKeys.contains(variantKey(color, variant)))
                        .map(ProductVariant::getId))
                .filter(Objects::nonNull)
                .toList();
    }

    public void applyStockUpdates(Product product, AdminStockUpdateRequest request) {
        Map<Long, ProductVariant> variantMap = product.getColors().stream()
                .flatMap(c -> c.getVariants().stream())
                .filter(v -> v.getId() != null)
                .collect(Collectors.toMap(ProductVariant::getId, v -> v));

        for (AdminStockUpdateRequest.VariantStockItem item : request.items()) {
            ProductVariant variant = variantMap.get(item.variantId());
            if (variant == null) {
                throw new IllegalArgumentException("Biến thể #" + item.variantId() + " không thuộc về sản phẩm này.");
            }

            if (item.expectedVersion() != null && !item.expectedVersion().equals(variant.getVersion())) {
                throw new ObjectOptimisticLockingFailureException(ProductVariant.class, variant.getId());
            }

            productInventoryService.updateVariantStock(variant, item.stock());
        }

        productInventoryService.syncProductStatus(product);
    }

    private String variantKey(AdminProductColorRequest color, AdminProductVariantRequest variant) {
        return StringUtil.normalize(color.getColorName()) + "|" + StringUtil.normalize(variant.getSize());
    }

    private String variantKey(ProductColor color, ProductVariant variant) {
        return StringUtil.normalize(color.getColorName()) + "|" + StringUtil.normalize(variant.getSize());
    }
}
