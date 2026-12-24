package vn.demo.nike.features.catalog.product;

import org.junit.jupiter.api.Test;
import org.springframework.mock.web.MockHttpServletRequest;
import org.springframework.web.servlet.LocaleResolver;
import org.springframework.web.servlet.i18n.LocaleChangeInterceptor;
import vn.demo.nike.features.admin.product.dto.response.AdminProductFormResponse;
import vn.demo.nike.features.admin.product.service.AdminProductViewMapper;
import vn.demo.nike.features.catalog.category.entity.Category;
import vn.demo.nike.features.catalog.product.dto.request.ProductListItemView;
import vn.demo.nike.features.catalog.product.dto.response.ProductDetailResponse;
import vn.demo.nike.features.catalog.product.dto.response.ProductQueryResponseMapper;
import vn.demo.nike.features.catalog.product.entity.Product;
import vn.demo.nike.features.catalog.product.enums.ProductStatus;
import vn.demo.nike.shared.config.LocaleConfig;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertTrue;

class Product3dMappingAndLocaleTest {

    private final AdminProductViewMapper adminMapper = new AdminProductViewMapper();
    private final ProductQueryResponseMapper queryMapper = new ProductQueryResponseMapper();

    @Test
    void mapsModel3dUrlAcrossAdminFormDetailAndListDtos() {
        Category category = new Category();
        category.setId(5L);
        category.setName("Running");

        String modelUrl = "https://cdn.example.com/models/air-max.glb?v=2";
        Product product = Product.builder()
                .name("Air Max 3D")
                .description("Desc")
                .type("Running Shoes")
                .category(category)
                .productStatus(ProductStatus.ACTIVE)
                .price(BigDecimal.valueOf(2500000))
                .salePrice(null)
                .model3dUrl(modelUrl)
                .colors(new ArrayList<>())
                .build();
        product.setId(42L);

        AdminProductFormResponse adminForm = adminMapper.toProductForm(product);
        assertEquals(modelUrl, adminForm.model3dUrl());

        ProductDetailResponse detail = queryMapper.toProductDetailResponse(product);
        assertEquals(modelUrl, detail.getModel3dUrl());

        ProductListItemView listItem = queryMapper.toProductListItemViewFromEntity(product);
        assertEquals(modelUrl, listItem.getModel3dUrl());
        assertTrue(listItem.isHas3dModel());

        ProductListItemView enriched = listItem.withColorData(List.of("#111111"), List.of());
        assertEquals(modelUrl, enriched.getModel3dUrl());

        ProductListItemView remapped = queryMapper.toProductListItemView(enriched);
        assertEquals(modelUrl, remapped.getModel3dUrl());
    }

    @Test
    void preservesNullModel3dUrlForProductsWithout3d() {
        ProductListItemView item = new ProductListItemView(
                1L, "Classic Shoe", BigDecimal.valueOf(1000000), null, false,
                ProductStatus.ACTIVE, "Lifestyle", "Lifestyle", "img.jpg", 1
        );
        assertNull(item.getModel3dUrl());
        assertFalse(item.isHas3dModel());
    }

    @Test
    void localeConfigDefaultsToVietnameseAndUsesLangParam() {
        LocaleConfig config = new LocaleConfig();
        LocaleResolver resolver = config.localeResolver();
        Locale resolved = resolver.resolveLocale(new MockHttpServletRequest());
        assertEquals("vi", resolved.getLanguage());

        LocaleChangeInterceptor interceptor = config.localeChangeInterceptor();
        assertEquals("lang", interceptor.getParamName());
        assertTrue(interceptor.isIgnoreInvalidLocale());
    }
}
