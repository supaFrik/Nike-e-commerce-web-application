package vn.demo.nike.features.catalog.product.service;

import lombok.Builder;
import lombok.Getter;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.demo.nike.features.catalog.product.dto.request.ProductListItemView;
import vn.demo.nike.features.catalog.product.dto.response.ProductQueryResponseMapper;
import vn.demo.nike.features.catalog.product.entity.Product;
import vn.demo.nike.features.catalog.product.repository.ProductRepository;

import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class ProductListService {
    private final ProductRepository productRepository;
    private final ProductQueryResponseMapper productQueryResponseMapper;
    private final ProductFilterSpecificationBuilder specificationBuilder;

    private static final int PAGE_SIZE = 20;

    private static final List<String> STANDARD_COLOR_GROUPS = List.of(
            "Black", "White", "Grey", "Red", "Blue", "Green", "Yellow", "Orange", "Pink", "Purple", "Brown"
    );

    @Getter
    @Builder
    public static class ProductListFilter {
        private final Long categoryId;
        private final String type;
        private final List<String> genders;
        private final List<String> segments;
        private final Boolean sale;
        private final List<String> priceRanges;
        private final List<String> sizes;
        private final List<String> colors;
        private final List<String> sports;

        public boolean hasAdvancedFilters() {
            return (genders != null && !genders.isEmpty())
                    || (segments != null && !segments.isEmpty())
                    || Boolean.TRUE.equals(sale)
                    || (priceRanges != null && !priceRanges.isEmpty())
                    || (sizes != null && !sizes.isEmpty())
                    || (colors != null && !colors.isEmpty())
                    || (sports != null && !sports.isEmpty());
        }
    }

    @Transactional(readOnly = true)
    public Page<ProductListItemView> getProductList(Long categoryId, String sort, int page) {
        return getProductList(categoryId, null, sort, page);
    }

    @Transactional(readOnly = true)
    public Page<ProductListItemView> getProductList(Long categoryId, String type, String sort, int page) {
        int safePage = Math.max(0, page);
        Pageable pageable = PageRequest.of(safePage, PAGE_SIZE, resolveSort(sort));
        String normalizedType = (type != null && !type.isBlank()) ? type.trim() : null;
        Page<ProductListItemView> itemPage = (normalizedType != null
                ? productRepository.findProductListByType(normalizedType, pageable)
                : productRepository.findProductList(categoryId, pageable))
                .map(productQueryResponseMapper::toProductListItemView);

        return enrichColorData(itemPage);
    }

    @Transactional(readOnly = true)
    public Page<ProductListItemView> getFilteredProductList(ProductListFilter filter, String sort, int page) {
        if (filter == null || !filter.hasAdvancedFilters()) {
            return getProductList(
                    filter != null ? filter.getCategoryId() : null,
                    filter != null ? filter.getType() : null,
                    sort,
                    page
            );
        }

        int safePage = Math.max(0, page);
        Pageable pageable = PageRequest.of(safePage, PAGE_SIZE, resolveSort(sort));
        Specification<Product> spec = specificationBuilder.build(filter);
        Page<Product> productPage = productRepository.findAll(spec, pageable);
        Page<ProductListItemView> itemPage = productPage.map(productQueryResponseMapper::toProductListItemViewFromEntity);
        return enrichColorData(itemPage);
    }

    public Page<ProductListItemView> getProductList(Long categoryId, String sort) {
        return getProductList(categoryId, sort, 0);
    }

    @Transactional(readOnly = true)
    public List<String> getAvailableSizes() {
        List<String> sizes = productRepository.findDistinctAvailableSizes();
        if (sizes == null || sizes.isEmpty()) {
            return List.of();
        }
        return sizes.stream()
                .filter(Objects::nonNull)
                .map(String::trim)
                .filter(s -> !s.isEmpty())
                .limit(24)
                .toList();
    }

    public List<String> getAvailableColorGroups() {
        return STANDARD_COLOR_GROUPS;
    }

    private Page<ProductListItemView> enrichColorData(Page<ProductListItemView> itemPage) {
        List<Long> ids = itemPage.getContent().stream()
                .map(ProductListItemView::getId)
                .toList();
        if (ids.isEmpty()) {
            return itemPage;
        }

        Map<Long, Product> productsById = productRepository.findWithColorsAndImagesByIdIn(ids).stream()
                .collect(Collectors.toMap(
                        Product::getId,
                        p -> p,
                        (existing, replacement) -> existing
                ));

        return itemPage.map(item -> {
            Product loaded = productsById.get(item.getId());
            if (loaded == null) {
                return item;
            }
            return item.withColorData(
                    ProductImageSelector.extractColorHexes(loaded),
                    ProductImageSelector.extractColorThumbnails(loaded)
            );
        });
    }

    private Sort resolveSort(String sort) {
        return switch (sort) {
            case "price_asc" -> Sort.by("price").ascending();
            case "price_desc" -> Sort.by("price").descending();
            case "newest" -> Sort.by("createDate").descending();
            default -> Sort.by("createDate").descending();
        };
    }
}
