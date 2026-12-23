package vn.demo.nike.features.ai.mcp;

import org.junit.jupiter.api.Test;
import org.springframework.http.HttpStatus;
import org.springframework.web.server.ResponseStatusException;
import vn.demo.nike.features.ai.mcp.dto.AiToolDtos.CheckStockRequest;
import vn.demo.nike.features.ai.mcp.dto.AiToolDtos.CouponValidationDto;
import vn.demo.nike.features.ai.mcp.dto.AiToolDtos.ProductDetailDto;
import vn.demo.nike.features.ai.mcp.dto.AiToolDtos.ProductSummaryDto;
import vn.demo.nike.features.ai.mcp.dto.AiToolDtos.SearchProductsRequest;
import vn.demo.nike.features.ai.mcp.dto.AiToolDtos.ValidateCouponRequest;
import vn.demo.nike.features.catalog.category.entity.Category;
import vn.demo.nike.features.catalog.product.entity.Product;
import vn.demo.nike.features.catalog.product.entity.ProductColor;
import vn.demo.nike.features.catalog.product.entity.ProductImage;
import vn.demo.nike.features.catalog.product.entity.ProductVariant;
import vn.demo.nike.features.catalog.product.enums.ProductStatus;
import vn.demo.nike.features.catalog.product.repository.ProductRepository;
import vn.demo.nike.features.coupon.entity.Coupon;
import vn.demo.nike.features.coupon.enums.DiscountType;
import vn.demo.nike.features.coupon.repository.CouponRepository;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

class AiMcpCatalogToolHandlerTest {

    @Test
    void searchProductsFiltersOutOfStockAndRanksExactGenderBeforeUnisex() {
        ProductRepository productRepo = mock(ProductRepository.class);
        CouponRepository couponRepo = mock(CouponRepository.class);
        AiMcpCatalogToolHandler handler = new AiMcpCatalogToolHandler(productRepo, couponRepo);

        Product unisex = buildProduct(1L, "Air Force 1", "Unisex Shoes", "Sneaker",
                new BigDecimal("3500000"), new BigDecimal("2800000"), ProductStatus.ACTIVE,
                List.of(buildColor("White", "https://cdn/secondary.jpg", "https://cdn/main.jpg",
                        List.of(buildVariant(10L, "AF1-W-42", "42", 5, true)))));

        Product menExact = buildProduct(2L, "Air Zoom Pegasus", "Giày Nam", "Running",
                new BigDecimal("2900000"), null, ProductStatus.ACTIVE,
                List.of(buildColor("Black", "https://cdn/peg.jpg", null,
                        List.of(buildVariant(11L, "PEG-B-42", "42", 3, true)))));

        Product outOfStock = buildProduct(3L, "Air Max Sold", "Giày Nam", "Running",
                new BigDecimal("2000000"), null, ProductStatus.OUT_OF_STOCK, List.of());

        Product tooExpensive = buildProduct(4L, "Air Vaporfly", "Giày Nam", "Running",
                new BigDecimal("6000000"), null, ProductStatus.ACTIVE, List.of());

        when(productRepo.findAll()).thenReturn(List.of(unisex, menExact, outOfStock, tooExpensive));

        List<ProductSummaryDto> results = handler.searchProducts(
                new SearchProductsRequest("Air", "nam", null, new BigDecimal("3000000"), 5)
        );

        assertEquals(2, results.size());
        assertEquals(2L, results.get(0).id()); // exact gender match ranked first
        assertEquals("https://cdn/peg.jpg", results.get(0).imageUrl());
        assertEquals(1L, results.get(1).id()); // unisex fallback ranked second, matched via salePrice
        assertEquals("https://cdn/main.jpg", results.get(1).imageUrl()); // prefers isMainForColor=true
    }

    @Test
    void checkVariantStockFiltersByColorAndSizeAndThrows404WhenMissing() {
        ProductRepository productRepo = mock(ProductRepository.class);
        AiMcpCatalogToolHandler handler = new AiMcpCatalogToolHandler(productRepo, mock(CouponRepository.class));

        Product product = buildProduct(5L, "Dunk Low", "Unisex", "Lifestyle",
                new BigDecimal("2900000"), null, ProductStatus.ACTIVE,
                List.of(
                        buildColor("Panda Black", null, null, List.of(
                                buildVariant(21L, "DK-B-41", "41", 4, true),
                                buildVariant(22L, "DK-B-42", "42", 7, true)
                        )),
                        buildColor("University Red", null, null, List.of(
                                buildVariant(23L, "DK-R-42", "42", 2, true)
                        ))
                ));

        when(productRepo.findWithMatrixById(5L)).thenReturn(Optional.of(product));
        when(productRepo.findWithMatrixById(99L)).thenReturn(Optional.empty());

        ProductDetailDto detail = handler.checkVariantStock(new CheckStockRequest(5L, "panda", "42"));
        assertEquals(1, detail.variants().size());
        assertEquals("DK-B-42", detail.variants().get(0).sku());
        assertEquals(7, detail.variants().get(0).stock());

        ResponseStatusException ex = assertThrows(ResponseStatusException.class, () -> handler.getProductDetail(99L));
        assertEquals(HttpStatus.NOT_FOUND, ex.getStatusCode());
    }

    @Test
    void searchProductsHonorsSizeOnlyForActiveInStockVariants() {
        ProductRepository productRepo = mock(ProductRepository.class);
        AiMcpCatalogToolHandler handler = new AiMcpCatalogToolHandler(productRepo, mock(CouponRepository.class));
        Product matching = buildProduct(8L, "Pegasus", "Nam", "Running", new BigDecimal("2000000"), null, ProductStatus.ACTIVE,
                List.of(buildColor("Black", null, null, List.of(
                        buildVariant(81L, "P-42", "EU 42", 3, true),
                        buildVariant(82L, "P-41", "41", 5, false)))));
        Product inactiveOnly = buildProduct(9L, "Inactive", "Nam", "Running", new BigDecimal("2000000"), null, ProductStatus.ACTIVE,
                List.of(buildColor("Red", null, null, List.of(buildVariant(91L, "I-42", "42", 4, false)))));
        when(productRepo.findAll()).thenReturn(List.of(matching, inactiveOnly));

        List<ProductSummaryDto> results = handler.searchProducts(new SearchProductsRequest(null, null, "42", null, 10));

        assertEquals(List.of(8L), results.stream().map(ProductSummaryDto::id).toList());
    }

    @Test
    void productDetailHidesInactiveVariantsAndNormalizesEuSize() {
        ProductRepository productRepo = mock(ProductRepository.class);
        AiMcpCatalogToolHandler handler = new AiMcpCatalogToolHandler(productRepo, mock(CouponRepository.class));
        Product product = buildProduct(10L, "Dunk", "Unisex", "Lifestyle", new BigDecimal("2000000"), null, ProductStatus.ACTIVE,
                List.of(buildColor("White", null, null, List.of(
                        buildVariant(101L, "D-42", "EU 42", 2, true),
                        buildVariant(102L, "D-43", "43", 2, false)))));
        when(productRepo.findWithMatrixById(10L)).thenReturn(Optional.of(product));

        ProductDetailDto detail = handler.checkVariantStock(new CheckStockRequest(10L, null, "42"));

        assertEquals(1, detail.variants().size());
        assertEquals("D-42", detail.variants().get(0).sku());
        assertTrue(detail.variants().get(0).active());
    }
    @Test
    void validateCouponHandlesValidAndInvalidRules() {
        CouponRepository couponRepo = mock(CouponRepository.class);
        AiMcpCatalogToolHandler handler = new AiMcpCatalogToolHandler(mock(ProductRepository.class), couponRepo);

        when(couponRepo.findByCodeIgnoreCase("MISSING")).thenReturn(Optional.empty());
        CouponValidationDto missing = handler.validateCoupon(new ValidateCouponRequest("MISSING", new BigDecimal("1000000")));
        assertFalse(missing.valid());
        assertEquals("Coupon not found", missing.reason());

        Coupon active = new Coupon();
        active.setCode("NIKE10");
        active.setActive(true);
        active.setDiscountType(DiscountType.PERCENTAGE);
        active.setDiscountValue(new BigDecimal("10"));
        active.setMinimumOrderAmount(new BigDecimal("1000000"));
        active.setMaximumDiscount(new BigDecimal("300000"));
        active.setStartDate(LocalDateTime.now().minusDays(1));
        active.setEndDate(LocalDateTime.now().plusDays(5));
        active.setUsageLimit(100);
        active.setUsageCount(5);

        when(couponRepo.findByCodeIgnoreCase("NIKE10")).thenReturn(Optional.of(active));

        CouponValidationDto belowMin = handler.validateCoupon(new ValidateCouponRequest("NIKE10", new BigDecimal("500000")));
        assertFalse(belowMin.valid());
        assertEquals("Order subtotal below minimum order amount", belowMin.reason());

        CouponValidationDto valid = handler.validateCoupon(new ValidateCouponRequest("NIKE10", new BigDecimal("1500000")));
        assertTrue(valid.valid());
        assertEquals("Valid", valid.reason());
        assertEquals("PERCENTAGE", valid.discountType());
    }

    @Test
    void computeTotalStockAggregatesSafely() {
        Product product = buildProduct(7L, "Test Shoe", "Nam", "Running",
                new BigDecimal("1000000"), null, ProductStatus.ACTIVE,
                List.of(
                        buildColor("Red", null, null, List.of(
                                buildVariant(1L, "S1", "40", 3, true),
                                buildVariant(2L, "S2", "41", null, true)
                        )),
                        buildColor("Blue", null, null, List.of(
                                buildVariant(3L, "S3", "42", 8, true)
                        ))
                ));
        assertEquals(11, AiMcpCatalogToolHandler.computeTotalStock(product));
        assertEquals(0, AiMcpCatalogToolHandler.computeTotalStock(null));
    }

    private Product buildProduct(Long id, String name, String categoryName, String type,
                                 BigDecimal price, BigDecimal salePrice, ProductStatus status,
                                 List<ProductColor> colors) {
        Product p = Product.builder()
                .name(name)
                .description("desc")
                .category(Category.builder().name(categoryName).build())
                .type(type)
                .price(price)
                .salePrice(salePrice)
                .productStatus(status)
                .colors(colors)
                .build();
        p.setId(id);
        return p;
    }

    private ProductColor buildColor(String colorName, String normalUrl, String mainUrl, List<ProductVariant> variants) {
        java.util.ArrayList<ProductImage> images = new java.util.ArrayList<>();
        if (normalUrl != null) {
            images.add(ProductImage.builder().url(normalUrl).isMainForColor(false).build());
        }
        if (mainUrl != null) {
            images.add(ProductImage.builder().url(mainUrl).isMainForColor(true).build());
        }
        return ProductColor.builder()
                .colorName(colorName)
                .images(images)
                .variants(variants)
                .build();
    }

    private ProductVariant buildVariant(Long id, String sku, String size, Integer stock, boolean active) {
        ProductVariant v = ProductVariant.builder()
                .sku(sku)
                .size(size)
                .stock(stock)
                .active(active)
                .build();
        v.setId(id);
        return v;
    }
}
