package vn.demo.nike.features.admin.product;

import org.junit.jupiter.api.Test;
import org.springframework.orm.ObjectOptimisticLockingFailureException;
import vn.demo.nike.features.admin.product.dto.request.AdminProductColorRequest;
import vn.demo.nike.features.admin.product.dto.request.AdminProductCreateRequest;
import vn.demo.nike.features.admin.product.dto.request.AdminProductVariantRequest;
import vn.demo.nike.features.admin.product.dto.request.AdminStockUpdateRequest;
import vn.demo.nike.features.admin.product.dto.response.AdminProductFormResponse;
import vn.demo.nike.features.admin.product.dto.response.AdminProductVariantMatrixResponse;
import vn.demo.nike.features.admin.product.service.AdminProductVariantService;
import vn.demo.nike.features.admin.product.service.AdminProductViewMapper;
import vn.demo.nike.features.catalog.category.entity.Category;
import vn.demo.nike.features.catalog.product.entity.Product;
import vn.demo.nike.features.catalog.product.entity.ProductColor;
import vn.demo.nike.features.catalog.product.entity.ProductImage;
import vn.demo.nike.features.catalog.product.entity.ProductVariant;
import vn.demo.nike.features.catalog.product.enums.ProductStatus;
import vn.demo.nike.features.catalog.product.service.ProductInventoryService;

import java.math.BigDecimal;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

class AdminProductCollaboratorsTest {

    private final AdminProductViewMapper viewMapper = new AdminProductViewMapper();

    @Test
    void viewMapperSortsColorsImagesVariantsAndSumsMatrixStock() {
        Category cat = new Category();
        cat.setId(3L);
        cat.setName("Running");

        ProductImage img2 = new ProductImage();
        img2.setId(20L);
        img2.setUrl("second.jpg");
        img2.setOrderIndex(2);
        img2.setIsMainForColor(false);

        ProductImage img1 = new ProductImage();
        img1.setId(10L);
        img1.setUrl("main.jpg");
        img1.setOrderIndex(1);
        img1.setIsMainForColor(true);

        ProductVariant v42 = new ProductVariant();
        v42.setId(102L);
        v42.setSku("SKU-42");
        v42.setSize("42");
        v42.setStock(7);
        v42.setActive(true);
        v42.setVersion(1L);

        ProductVariant v40 = new ProductVariant();
        v40.setId(101L);
        v40.setSku("SKU-40");
        v40.setSize("40");
        v40.setStock(5);
        v40.setActive(true);
        v40.setVersion(2L);

        ProductColor secondColor = new ProductColor();
        secondColor.setId(2L);
        secondColor.setColorName("Black");
        secondColor.setHexCode("#000000");
        secondColor.setDisplayOrder(2);
        secondColor.setImages(List.of());
        secondColor.setVariants(List.of());

        ProductColor firstColor = new ProductColor();
        firstColor.setId(1L);
        firstColor.setColorName("White");
        firstColor.setHexCode("#FFFFFF");
        firstColor.setDisplayOrder(1);
        firstColor.setImages(List.of(img2, img1));
        firstColor.setVariants(List.of(v42, v40));

        Product product = new Product();
        product.setId(9L);
        product.setName("Nike Vomero");
        product.setDescription("Cushioned runner");
        product.setType("Running");
        product.setCategory(cat);
        product.setProductStatus(ProductStatus.ACTIVE);
        product.setPrice(new BigDecimal("4200000"));
        product.setColors(List.of(secondColor, firstColor));

        AdminProductFormResponse form = viewMapper.toProductForm(product);
        assertEquals("White", form.colors().get(0).colorName());
        assertEquals("/uploads/products/main.jpg", form.colors().get(0).images().get(0).path());
        assertEquals("40", form.colors().get(0).variants().get(0).size());
        assertEquals("42", form.colors().get(0).variants().get(1).size());

        AdminProductVariantMatrixResponse matrix = viewMapper.toVariantMatrix(product);
        assertEquals(12, matrix.totalStock());
        assertEquals("/uploads/products/main.jpg", matrix.imageUrl());
        assertEquals(2, matrix.colorways().size());
    }

    @Test
    void variantServiceDetectsRemovedVariantsAndEnforcesOptimisticLocking() {
        ProductInventoryService inventoryService = mock(ProductInventoryService.class);
        AdminProductVariantService variantService = new AdminProductVariantService(inventoryService);

        ProductVariant kept = new ProductVariant();
        kept.setId(101L);
        kept.setSize("40");
        kept.setVersion(3L);

        ProductVariant removed = new ProductVariant();
        removed.setId(102L);
        removed.setSize("41");
        removed.setVersion(1L);

        ProductColor color = new ProductColor();
        color.setColorName("Black");
        color.setVariants(List.of(kept, removed));
        color.setImages(List.of());

        Product product = new Product();
        product.setColors(List.of(color));

        // Diff removed variants
        AdminProductVariantRequest reqVariant = mock(AdminProductVariantRequest.class);
        when(reqVariant.getSize()).thenReturn(" 40 ");
        AdminProductColorRequest reqColor = mock(AdminProductColorRequest.class);
        when(reqColor.getColorName()).thenReturn("black");
        when(reqColor.getVariants()).thenReturn(List.of(reqVariant));
        AdminProductCreateRequest createReq = mock(AdminProductCreateRequest.class);
        when(createReq.getColors()).thenReturn(List.of(reqColor));

        assertEquals(List.of(102L), variantService.collectRemovedVariantIds(product, createReq));

        // Unknown variant throws IllegalArgumentException
        AdminStockUpdateRequest badIdReq = new AdminStockUpdateRequest(
                List.of(new AdminStockUpdateRequest.VariantStockItem(999L, 5, 1L))
        );
        assertThrows(IllegalArgumentException.class, () -> variantService.applyStockUpdates(product, badIdReq));

        // Stale version throws ObjectOptimisticLockingFailureException
        AdminStockUpdateRequest staleReq = new AdminStockUpdateRequest(
                List.of(new AdminStockUpdateRequest.VariantStockItem(101L, 8, 2L))
        );
        assertThrows(ObjectOptimisticLockingFailureException.class,
                () -> variantService.applyStockUpdates(product, staleReq));

        // Matching version updates stock and syncs product status
        AdminStockUpdateRequest okReq = new AdminStockUpdateRequest(
                List.of(new AdminStockUpdateRequest.VariantStockItem(101L, 8, 3L))
        );
        variantService.applyStockUpdates(product, okReq);
        verify(inventoryService).updateVariantStock(kept, 8);
        verify(inventoryService).syncProductStatus(product);
    }
}
