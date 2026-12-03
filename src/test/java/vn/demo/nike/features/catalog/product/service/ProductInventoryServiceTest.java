package vn.demo.nike.features.catalog.product.service;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import vn.demo.nike.features.catalog.product.entity.Product;
import vn.demo.nike.features.catalog.product.entity.ProductColor;
import vn.demo.nike.features.catalog.product.entity.ProductVariant;
import vn.demo.nike.features.catalog.product.enums.ProductStatus;
import vn.demo.nike.features.catalog.product.repository.ProductVariantRepository;
import vn.demo.nike.features.checkout.exception.InvalidCheckoutRequestException;
import vn.demo.nike.features.order.enums.OrderStatus;
import vn.demo.nike.features.order.exception.InvalidOrderStateException;

import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class ProductInventoryServiceTest {

    @Mock
    private ProductVariantRepository productVariantRepository;

    private ProductInventoryService inventoryService;

    @BeforeEach
    void setUp() {
        inventoryService = new ProductInventoryService(productVariantRepository);
    }

    private Product buildProductWithVariants(ProductStatus status, ProductVariant... variants) {
        Product product = new Product();
        product.setId(10L);
        product.setName("Air Force 1");
        product.setProductStatus(status);

        ProductColor color = new ProductColor();
        color.setId(20L);
        color.setColorName("White");
        color.setProduct(product);
        color.setVariants(List.of(variants));

        for (ProductVariant variant : variants) {
            variant.setColor(color);
        }
        product.setColors(List.of(color));
        return product;
    }

    private ProductVariant variant(long id, int stock, boolean active) {
        ProductVariant v = new ProductVariant();
        v.setId(id);
        v.setStock(stock);
        v.setActive(active);
        return v;
    }

    @Test
    void deductVariantStockForCheckout_marksFewLeftWhenActiveStockDropsAtOrBelowThreshold() {
        ProductVariant active = variant(1L, 12, true);
        ProductVariant inactiveWithLargeStock = variant(2L, 50, false);
        Product product = buildProductWithVariants(ProductStatus.ACTIVE, active, inactiveWithLargeStock);

        when(productVariantRepository.findByIdForUpdate(1L)).thenReturn(Optional.of(active));

        inventoryService.deductVariantStockForCheckout(1L, 3);

        assertEquals(9, active.getStock());
        assertEquals(ProductStatus.FEW_LEFT, product.getProductStatus());
    }

    @Test
    void deductVariantStockForCheckout_marksOutOfStockWhenAllActiveVariantsReachZero() {
        ProductVariant active = variant(1L, 2, true);
        ProductVariant inactive = variant(2L, 20, false);
        Product product = buildProductWithVariants(ProductStatus.ACTIVE, active, inactive);

        when(productVariantRepository.findByIdForUpdate(1L)).thenReturn(Optional.of(active));

        inventoryService.deductVariantStockForCheckout(1L, 2);

        assertEquals(0, active.getStock());
        assertEquals(ProductStatus.OUT_OF_STOCK, product.getProductStatus());
    }

    @Test
    void deductVariantStockForCheckout_rejectsDiscontinuedProduct() {
        ProductVariant active = variant(1L, 5, true);
        buildProductWithVariants(ProductStatus.DISCONTINUED, active);
        when(productVariantRepository.findByIdForUpdate(1L)).thenReturn(Optional.of(active));

        assertThrows(InvalidCheckoutRequestException.class,
                () -> inventoryService.deductVariantStockForCheckout(1L, 1));
        assertEquals(5, active.getStock());
    }

    @Test
    void deductVariantStockForOrder_throwsInvalidOrderStateWhenInsufficientStock() {
        ProductVariant active = variant(1L, 1, true);
        buildProductWithVariants(ProductStatus.ACTIVE, active);
        when(productVariantRepository.findByIdForUpdate(1L)).thenReturn(Optional.of(active));

        assertThrows(InvalidOrderStateException.class,
                () -> inventoryService.deductVariantStockForOrder(1L, 3, 99L, OrderStatus.PENDING_PAYMENT));
        assertEquals(1, active.getStock());
    }

    @Test
    void syncProductStatus_doesNotOverwriteDraftOrDiscontinued() {
        ProductVariant v = variant(1L, 5, true);
        Product draft = buildProductWithVariants(ProductStatus.DRAFT, v);
        inventoryService.syncProductStatus(draft);
        assertEquals(ProductStatus.DRAFT, draft.getProductStatus());

        Product discontinued = buildProductWithVariants(ProductStatus.DISCONTINUED, v);
        inventoryService.syncProductStatus(discontinued);
        assertEquals(ProductStatus.DISCONTINUED, discontinued.getProductStatus());
    }

    @Test
    void syncProductStatus_restoresActiveWhenRestockedAboveThreshold() {
        ProductVariant v = variant(1L, 15, true);
        Product product = buildProductWithVariants(ProductStatus.OUT_OF_STOCK, v);

        inventoryService.syncProductStatus(product);

        assertEquals(ProductStatus.ACTIVE, product.getProductStatus());
    }

    @Test
    void deductVariantStockForCheckout_rejectsOutOfStockAndDraftProducts() {
        ProductVariant outOfStockVariant = variant(1L, 5, true);
        buildProductWithVariants(ProductStatus.OUT_OF_STOCK, outOfStockVariant);
        when(productVariantRepository.findByIdForUpdate(1L)).thenReturn(Optional.of(outOfStockVariant));
        assertThrows(InvalidCheckoutRequestException.class,
                () -> inventoryService.deductVariantStockForCheckout(1L, 1));

        ProductVariant draftVariant = variant(2L, 5, true);
        buildProductWithVariants(ProductStatus.DRAFT, draftVariant);
        when(productVariantRepository.findByIdForUpdate(2L)).thenReturn(Optional.of(draftVariant));
        assertThrows(InvalidCheckoutRequestException.class,
                () -> inventoryService.deductVariantStockForCheckout(2L, 1));
    }

    @Test
    void deductVariantStockForOrder_rejectsNonPurchasableProduct() {
        ProductVariant v = variant(1L, 5, true);
        buildProductWithVariants(ProductStatus.DISCONTINUED, v);
        when(productVariantRepository.findByIdForUpdate(1L)).thenReturn(Optional.of(v));

        assertThrows(InvalidOrderStateException.class,
                () -> inventoryService.deductVariantStockForOrder(1L, 1, 99L, OrderStatus.PENDING_PAYMENT));
        assertEquals(5, v.getStock());
    }

    @Test
    void updateVariantStock_clampsNegativeToZeroAndSaves() {
        ProductVariant v = variant(1L, 10, true);

        inventoryService.updateVariantStock(v, -3);

        assertEquals(0, v.getStock());
        verify(productVariantRepository).save(v);
    }
}
