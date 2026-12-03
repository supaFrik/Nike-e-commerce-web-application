package vn.demo.nike.features.catalog.product.service;

import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import vn.demo.nike.features.catalog.product.entity.Product;
import vn.demo.nike.features.catalog.product.entity.ProductVariant;
import vn.demo.nike.features.catalog.product.enums.ProductStatus;
import vn.demo.nike.features.catalog.product.repository.ProductVariantRepository;
import vn.demo.nike.features.checkout.exception.InvalidCheckoutRequestException;
import vn.demo.nike.features.order.enums.OrderStatus;
import vn.demo.nike.features.order.exception.InvalidOrderStateException;

import java.util.Objects;

/**
 * Single source of truth for locking variants, checking purchasability,
 * deducting/updating stock, and synchronizing ProductStatus from active variants.
 */
@Service
@RequiredArgsConstructor
public class ProductInventoryService {

    private final ProductVariantRepository productVariantRepository;

    @Value("${app.inventory.low-stock-threshold:10}")
    private int lowStockThreshold = 10;

    public ProductVariant lockPurchasableVariantForCheckout(Long variantId, int requestedQuantity) {
        ProductVariant variant = productVariantRepository.findByIdForUpdate(variantId)
                .orElseThrow(() -> new InvalidCheckoutRequestException("Variant not found: " + variantId));

        if (!Boolean.TRUE.equals(variant.getActive())) {
            throw new InvalidCheckoutRequestException("Phiên bản sản phẩm không còn hoạt động: " + variantId);
        }

        Product product = resolveProduct(variant);
        validateProductPurchasableForCheckout(product, variantId);

        if (variant.getStock() == null || variant.getStock() < requestedQuantity) {
            throw new InvalidCheckoutRequestException("Số lượng tồn kho không đủ: " + variantId);
        }
        return variant;
    }

    public ProductVariant deductVariantStockForCheckout(Long variantId, int requestedQuantity) {
        ProductVariant variant = lockPurchasableVariantForCheckout(variantId, requestedQuantity);
        variant.setStock(variant.getStock() - requestedQuantity);
        syncProductStatus(resolveProduct(variant));
        return variant;
    }

    public ProductVariant deductVariantStockForOrder(Long variantId,
                                                      int requestedQuantity,
                                                      Long orderId,
                                                      OrderStatus currentOrderStatus) {
        ProductVariant variant = productVariantRepository.findByIdForUpdate(variantId)
                .orElseThrow(() -> new InvalidOrderStateException(orderId, currentOrderStatus, OrderStatus.PROCESSING));

        Product product = resolveProduct(variant);
        ProductStatus status = product != null ? product.getProductStatus() : null;
        if (status != null && !status.isPurchasable()) {
            throw new InvalidOrderStateException(orderId, currentOrderStatus, OrderStatus.PROCESSING);
        }

        Integer currentStock = variant.getStock();
        if (!Boolean.TRUE.equals(variant.getActive()) || currentStock == null || currentStock < requestedQuantity) {
            throw new InvalidOrderStateException(orderId, currentOrderStatus, OrderStatus.PROCESSING);
        }

        variant.setStock(currentStock - requestedQuantity);
        syncProductStatus(product);
        return variant;
    }

    public void updateVariantStock(ProductVariant variant, int newStock) {
        variant.setStock(Math.max(0, newStock));
        productVariantRepository.save(variant);
    }

    public void syncProductStatus(Product product) {
        if (product == null) {
            return;
        }
        ProductStatus currentStatus = product.getProductStatus();
        if (currentStatus == ProductStatus.DRAFT || currentStatus == ProductStatus.DISCONTINUED) {
            return;
        }

        int activeStock = calculateActiveStock(product);
        if (activeStock <= 0) {
            product.setProductStatus(ProductStatus.OUT_OF_STOCK);
        } else if (activeStock <= lowStockThreshold) {
            product.setProductStatus(ProductStatus.FEW_LEFT);
        } else if (currentStatus == ProductStatus.OUT_OF_STOCK || currentStatus == ProductStatus.FEW_LEFT) {
            product.setProductStatus(ProductStatus.ACTIVE);
        }
    }

    private int calculateActiveStock(Product product) {
        if (product.getColors() == null) {
            return 0;
        }
        return product.getColors().stream()
                .filter(Objects::nonNull)
                .filter(color -> color.getVariants() != null)
                .flatMap(color -> color.getVariants().stream())
                .filter(Objects::nonNull)
                .filter(variant -> Boolean.TRUE.equals(variant.getActive()))
                .map(ProductVariant::getStock)
                .filter(Objects::nonNull)
                .reduce(0, Integer::sum);
    }

    private Product resolveProduct(ProductVariant variant) {
        return variant.getColor() != null ? variant.getColor().getProduct() : null;
    }

    private void validateProductPurchasableForCheckout(Product product, Long variantId) {
        if (product == null || product.getProductStatus() == null) {
            return;
        }
        ProductStatus status = product.getProductStatus();
        if (status == ProductStatus.OUT_OF_STOCK) {
            throw new InvalidCheckoutRequestException("Sản phẩm '" + product.getName() + "' hiện đã hết hàng.");
        }
        if (status == ProductStatus.DISCONTINUED) {
            throw new InvalidCheckoutRequestException("Sản phẩm '" + product.getName() + "' đã ngừng mở bán.");
        }
        if (status == ProductStatus.DRAFT) {
            throw new InvalidCheckoutRequestException("Sản phẩm '" + product.getName() + "' chưa mở bán.");
        }
        if (!status.isPurchasable()) {
            throw new InvalidCheckoutRequestException("Product is no longer available: " + variantId);
        }
    }
}
