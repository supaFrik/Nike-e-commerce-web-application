package vn.demo.nike.features.catalog.product.service;

import jakarta.persistence.criteria.CriteriaBuilder;
import jakarta.persistence.criteria.CriteriaQuery;
import jakarta.persistence.criteria.Expression;
import jakarta.persistence.criteria.Join;
import jakarta.persistence.criteria.JoinType;
import jakarta.persistence.criteria.Path;
import jakarta.persistence.criteria.Predicate;
import jakarta.persistence.criteria.Root;
import jakarta.persistence.criteria.Subquery;
import org.junit.jupiter.api.Test;
import org.springframework.data.jpa.domain.Specification;
import vn.demo.nike.features.catalog.product.entity.Product;
import vn.demo.nike.features.catalog.product.entity.ProductColor;
import vn.demo.nike.features.catalog.product.entity.ProductVariant;

import java.math.BigDecimal;
import java.util.List;

import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

class ProductFilterSpecificationBuilderTest {

    @SuppressWarnings({"unchecked", "rawtypes"})
    @Test
    void build_appliesCategoryGenderSalePriceSportSizeAndColorFilters() {
        ProductFilterSpecificationBuilder builder = new ProductFilterSpecificationBuilder();
        ProductListService.ProductListFilter filter = ProductListService.ProductListFilter.builder()
                .categoryId(9L)
                .genders(List.of("MEN", "WOMEN"))
                .segments(List.of("KIDS"))
                .sale(Boolean.TRUE)
                .priceRanges(List.of("UNDER_2M", "2M_4M", "4M_6M", "OVER_6M"))
                .type("Running")
                .sports(List.of("TRAINING_GYM"))
                .sizes(List.of("42"))
                .colors(List.of("Black"))
                .build();

        Specification<Product> spec = builder.build(filter);

        Root<Product> root = mock(Root.class);
        CriteriaQuery<?> query = mock(CriteriaQuery.class);
        CriteriaBuilder cb = mock(CriteriaBuilder.class);

        Path statusPath = mock(Path.class);
        Path categoryPath = mock(Path.class);
        Path categoryIdPath = mock(Path.class);
        Path salePricePath = mock(Path.class);
        Path pricePath = mock(Path.class);
        Path typePath = mock(Path.class);
        Path rootIdPath = mock(Path.class);
        when(root.get("productStatus")).thenReturn(statusPath);
        when(root.get("category")).thenReturn(categoryPath);
        when(categoryPath.get("id")).thenReturn(categoryIdPath);
        when(root.get("salePrice")).thenReturn(salePricePath);
        when(root.get("price")).thenReturn(pricePath);
        when(root.get("type")).thenReturn(typePath);
        when(root.get("id")).thenReturn(rootIdPath);

        Predicate pred = mock(Predicate.class);
        when(statusPath.in(any(Object[].class))).thenReturn(pred);
        when(categoryIdPath.in(anyCollection())).thenReturn(pred);
        when(cb.isNotNull(any())).thenReturn(pred);
        when(cb.greaterThan(any(Expression.class), any(BigDecimal.class))).thenReturn(pred);
        when(cb.lessThan(any(Expression.class), any(BigDecimal.class))).thenReturn(pred);
        when(cb.between(any(Expression.class), any(BigDecimal.class), any(BigDecimal.class))).thenReturn(pred);
        when(cb.or(any(Predicate[].class))).thenReturn(pred);
        when(cb.and(any(Predicate[].class))).thenReturn(pred);
        when(cb.lower(any())).thenReturn(mock(Expression.class));
        when(cb.like(any(), anyString())).thenReturn(pred);
        when(cb.equal(any(), any())).thenReturn(pred);
        when(cb.isTrue(any())).thenReturn(pred);
        when(cb.greaterThan(any(Expression.class), any(Integer.class))).thenReturn(pred);
        when(cb.exists(any(Subquery.class))).thenReturn(pred);

        CriteriaBuilder.Coalesce<BigDecimal> coalesce = mock(CriteriaBuilder.Coalesce.class);
        when(cb.<BigDecimal>coalesce()).thenReturn(coalesce);
        when(coalesce.value(any(Expression.class))).thenReturn(coalesce);

        Subquery<Long> sizeSub = mock(Subquery.class);
        Subquery<Long> colorSub = mock(Subquery.class);
        when(query.subquery(Long.class)).thenReturn(sizeSub, colorSub);

        Root<ProductVariant> pvRoot = mock(Root.class);
        Join<ProductVariant, ProductColor> pvColorJoin = mock(Join.class);
        Path pvColorProdPath = mock(Path.class);
        Path pvColorProdIdPath = mock(Path.class);
        Path pvActivePath = mock(Path.class);
        Path pvStockPath = mock(Path.class);
        Path pvSizePath = mock(Path.class);
        when(sizeSub.from(ProductVariant.class)).thenReturn(pvRoot);
        when(pvRoot.<ProductVariant, ProductColor>join("color", JoinType.INNER)).thenReturn(pvColorJoin);
        when(pvColorJoin.get("product")).thenReturn(pvColorProdPath);
        when(pvColorProdPath.get("id")).thenReturn(pvColorProdIdPath);
        when(pvRoot.get("active")).thenReturn(pvActivePath);
        when(pvRoot.get("stock")).thenReturn(pvStockPath);
        when(pvRoot.get("size")).thenReturn(pvSizePath);
        when(pvSizePath.in(anyCollection())).thenReturn(pred);
        when(sizeSub.select(any())).thenReturn(sizeSub);
        when(sizeSub.where(any(Predicate[].class))).thenReturn(sizeSub);

        Root<ProductColor> pcRoot = mock(Root.class);
        Path pcProdPath = mock(Path.class);
        Path pcProdIdPath = mock(Path.class);
        Path pcColorNamePath = mock(Path.class);
        when(colorSub.from(ProductColor.class)).thenReturn(pcRoot);
        when(pcRoot.get("product")).thenReturn(pcProdPath);
        when(pcProdPath.get("id")).thenReturn(pcProdIdPath);
        when(pcRoot.get("colorName")).thenReturn(pcColorNamePath);
        when(colorSub.select(any())).thenReturn(colorSub);
        when(colorSub.where(any(Predicate[].class))).thenReturn(colorSub);

        Predicate result = spec.toPredicate(root, query, cb);

        assertNotNull(result);
        verify(cb, atLeastOnce()).and(any(Predicate[].class));
        verify(cb, times(2)).exists(any(Subquery.class));
    }

    @SuppressWarnings({"unchecked", "rawtypes"})
    @Test
    void build_withEmptyFilterAndUnknownTokens_appliesOnlyBaselineStatusPredicate() {
        ProductFilterSpecificationBuilder builder = new ProductFilterSpecificationBuilder();
        ProductListService.ProductListFilter filter = ProductListService.ProductListFilter.builder()
                .genders(List.of("UNKNOWN"))
                .priceRanges(List.of("UNKNOWN_RANGE"))
                .build();

        Specification<Product> spec = builder.build(filter);

        Root<Product> root = mock(Root.class);
        CriteriaQuery<?> query = mock(CriteriaQuery.class);
        CriteriaBuilder cb = mock(CriteriaBuilder.class);
        Path statusPath = mock(Path.class);
        Path salePricePath = mock(Path.class);
        Path pricePath = mock(Path.class);
        Predicate pred = mock(Predicate.class);

        when(root.get("productStatus")).thenReturn(statusPath);
        when(root.get("salePrice")).thenReturn(salePricePath);
        when(root.get("price")).thenReturn(pricePath);
        when(statusPath.in(any(Object[].class))).thenReturn(pred);
        CriteriaBuilder.Coalesce<BigDecimal> coalesce = mock(CriteriaBuilder.Coalesce.class);
        when(cb.<BigDecimal>coalesce()).thenReturn(coalesce);
        when(coalesce.value(any(Expression.class))).thenReturn(coalesce);
        when(cb.and(any(Predicate[].class))).thenReturn(pred);

        Predicate result = spec.toPredicate(root, query, cb);

        assertNotNull(result);
        verify(cb, never()).exists(any(Subquery.class));
        verify(root, never()).get("category");
    }
}
