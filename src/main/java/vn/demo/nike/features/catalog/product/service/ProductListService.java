package vn.demo.nike.features.catalog.product.service;

import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.demo.nike.features.catalog.product.dto.request.ProductListItemView;
import vn.demo.nike.features.catalog.product.dto.response.ProductQueryResponseMapper;
import vn.demo.nike.features.catalog.product.entity.Product;
import vn.demo.nike.features.catalog.product.entity.ProductColor;
import vn.demo.nike.features.catalog.product.repository.ProductRepository;

import java.util.Comparator;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class ProductListService {
    private final ProductRepository productRepository;
    private final ProductQueryResponseMapper productQueryResponseMapper;

    private static final int PAGE_SIZE = 20;

    @Transactional(readOnly = true)
    public Page<ProductListItemView> getProductList(Long categoryId, String sort, int page) {
        int safePage = Math.max(0, page);
        Pageable pageable = PageRequest.of(safePage, PAGE_SIZE, resolveSort(sort));
        Page<ProductListItemView> itemPage = productRepository.findProductList(categoryId, pageable)
                .map(productQueryResponseMapper::toProductListItemView);

        List<Long> ids = itemPage.getContent().stream()
                .map(ProductListItemView::getId)
                .toList();
        if (ids.isEmpty()) {
            return itemPage;
        }

        Map<Long, List<String>> colorHexesByProductId = productRepository.findWithColorsAndImagesByIdIn(ids).stream()
                .collect(Collectors.toMap(
                        Product::getId,
                        this::extractColorHexes,
                        (existing, replacement) -> existing
                ));

        return itemPage.map(item -> item.withColorHexes(colorHexesByProductId.getOrDefault(item.getId(), List.of())));
    }

    public Page<ProductListItemView> getProductList(Long categoryId, String sort) {
        return getProductList(categoryId, sort, 0);
    }

    private List<String> extractColorHexes(Product product) {
        if (product.getColors() == null || product.getColors().isEmpty()) {
            return List.of();
        }
        return product.getColors().stream()
                .sorted(Comparator.comparing(
                        ProductColor::getDisplayOrder,
                        Comparator.nullsLast(Integer::compareTo)
                ))
                .map(ProductColor::getHexCode)
                .filter(hex -> hex != null && !hex.isBlank())
                .map(String::trim)
                .toList();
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
