package vn.demo.nike.features.catalog.product.service;

import jakarta.persistence.criteria.Expression;
import jakarta.persistence.criteria.Join;
import jakarta.persistence.criteria.JoinType;
import jakarta.persistence.criteria.Predicate;
import jakarta.persistence.criteria.Root;
import jakarta.persistence.criteria.Subquery;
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
import vn.demo.nike.features.catalog.product.entity.ProductColor;
import vn.demo.nike.features.catalog.product.entity.ProductImage;
import vn.demo.nike.features.catalog.product.entity.ProductVariant;
import vn.demo.nike.features.catalog.product.enums.ProductStatus;
import vn.demo.nike.features.catalog.product.repository.ProductRepository;
import vn.demo.nike.shared.util.ProductImageUrlResolverUtil;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Objects;
import java.util.Set;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class ProductListService {
    private final ProductRepository productRepository;
    private final ProductQueryResponseMapper productQueryResponseMapper;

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
        Specification<Product> spec = buildSpecification(filter);
        Page<Product> productPage = productRepository.findAll(spec, pageable);
        Page<ProductListItemView> itemPage = productPage.map(this::toProductListItemViewFromEntity);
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
            return item.withColorData(extractColorHexes(loaded), extractColorThumbnails(loaded));
        });
    }

    private ProductListItemView toProductListItemViewFromEntity(Product product) {
        boolean hasSale = product.getSalePrice() != null && product.getSalePrice().compareTo(BigDecimal.ZERO) > 0;
        String categoryName = product.getCategory() != null ? product.getCategory().getName() : "Uncategorized";
        List<ProductColor> sortedColors = sortColors(product);
        String heroImg = sortedColors.stream()
                .map(this::resolveColorMainImage)
                .filter(Objects::nonNull)
                .findFirst()
                .orElse(null);

        return new ProductListItemView(
                product.getId(),
                product.getName(),
                product.getPrice(),
                product.getSalePrice(),
                hasSale,
                product.getProductStatus(),
                product.getType(),
                categoryName,
                heroImg,
                sortedColors.size(),
                extractColorHexes(product),
                extractColorThumbnails(product)
        );
    }

    private Specification<Product> buildSpecification(ProductListFilter filter) {
        return (root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();
            predicates.add(root.get("productStatus").in(ProductStatus.ACTIVE, ProductStatus.FEW_LEFT));

            Set<Long> categoryIds = new LinkedHashSet<>();
            if (filter.getCategoryId() != null) {
                categoryIds.add(filter.getCategoryId());
            }
            if (filter.getGenders() != null) {
                for (String g : filter.getGenders()) {
                    if (g == null) continue;
                    switch (g.trim().toUpperCase(Locale.ROOT)) {
                        case "MEN" -> categoryIds.add(1L);
                        case "WOMEN" -> categoryIds.add(2L);
                        case "KIDS" -> categoryIds.add(3L);
                        case "UNISEX" -> categoryIds.add(4L);
                        default -> { }
                    }
                }
            }
            if (filter.getSegments() != null) {
                for (String s : filter.getSegments()) {
                    if ("KIDS".equalsIgnoreCase(s != null ? s.trim() : "")) {
                        categoryIds.add(3L);
                    }
                }
            }
            if (!categoryIds.isEmpty()) {
                predicates.add(root.get("category").get("id").in(categoryIds));
            }

            if (Boolean.TRUE.equals(filter.getSale())) {
                predicates.add(cb.isNotNull(root.get("salePrice")));
                predicates.add(cb.greaterThan(root.get("salePrice"), BigDecimal.ZERO));
            }

            if (filter.getPriceRanges() != null && !filter.getPriceRanges().isEmpty()) {
                List<Predicate> pricePreds = new ArrayList<>();
                Expression<BigDecimal> effectivePrice = cb.<BigDecimal>coalesce()
                        .value(root.get("salePrice"))
                        .value(root.get("price"));
                for (String range : filter.getPriceRanges()) {
                    if (range == null) continue;
                    switch (range.trim().toUpperCase(Locale.ROOT)) {
                        case "UNDER_2M" -> pricePreds.add(cb.lessThan(effectivePrice, new BigDecimal("2000000")));
                        case "2M_4M" -> pricePreds.add(cb.between(effectivePrice, new BigDecimal("2000000"), new BigDecimal("4000000")));
                        case "4M_6M" -> pricePreds.add(cb.between(effectivePrice, new BigDecimal("4000000"), new BigDecimal("6000000")));
                        case "OVER_6M" -> pricePreds.add(cb.greaterThan(effectivePrice, new BigDecimal("6000000")));
                        default -> { }
                    }
                }
                if (!pricePreds.isEmpty()) {
                    predicates.add(cb.or(pricePreds.toArray(new Predicate[0])));
                }
            }

            List<String> sportTokens = new ArrayList<>();
            if (filter.getType() != null && !filter.getType().isBlank()) {
                sportTokens.add(filter.getType().trim());
            }
            if (filter.getSports() != null) {
                for (String sp : filter.getSports()) {
                    if (sp != null && !sp.isBlank()) {
                        String normalized = "TRAINING_GYM".equalsIgnoreCase(sp.trim()) ? "Training" : sp.trim();
                        sportTokens.add(normalized);
                    }
                }
            }
            if (!sportTokens.isEmpty()) {
                List<Predicate> typePreds = new ArrayList<>();
                for (String token : sportTokens) {
                    typePreds.add(cb.like(cb.lower(root.get("type")), "%" + token.toLowerCase(Locale.ROOT) + "%"));
                }
                predicates.add(cb.or(typePreds.toArray(new Predicate[0])));
            }

            if (filter.getSizes() != null && !filter.getSizes().isEmpty()) {
                Subquery<Long> sizeSub = query.subquery(Long.class);
                Root<ProductVariant> pv = sizeSub.from(ProductVariant.class);
                Join<ProductVariant, ProductColor> pc = pv.join("color", JoinType.INNER);
                sizeSub.select(pc.get("product").get("id"))
                        .where(
                                cb.equal(pc.get("product").get("id"), root.get("id")),
                                cb.isTrue(pv.get("active")),
                                cb.greaterThan(pv.get("stock"), 0),
                                pv.get("size").in(filter.getSizes())
                        );
                predicates.add(cb.exists(sizeSub));
            }

            if (filter.getColors() != null && !filter.getColors().isEmpty()) {
                Subquery<Long> colorSub = query.subquery(Long.class);
                Root<ProductColor> pc = colorSub.from(ProductColor.class);
                List<Predicate> colorMatches = new ArrayList<>();
                for (String color : filter.getColors()) {
                    if (color != null && !color.isBlank()) {
                        colorMatches.add(cb.like(cb.lower(pc.get("colorName")), "%" + color.trim().toLowerCase(Locale.ROOT) + "%"));
                    }
                }
                if (!colorMatches.isEmpty()) {
                    colorSub.select(pc.get("product").get("id"))
                            .where(
                                    cb.equal(pc.get("product").get("id"), root.get("id")),
                                    cb.or(colorMatches.toArray(new Predicate[0]))
                            );
                    predicates.add(cb.exists(colorSub));
                }
            }

            return cb.and(predicates.toArray(new Predicate[0]));
        };
    }

    private List<ProductColor> sortColors(Product product) {
        if (product.getColors() == null || product.getColors().isEmpty()) {
            return List.of();
        }
        return product.getColors().stream()
                .sorted(Comparator.comparing(
                        ProductColor::getDisplayOrder,
                        Comparator.nullsLast(Integer::compareTo)
                ))
                .toList();
    }

    private String resolveColorMainImage(ProductColor color) {
        if (color.getImages() == null || color.getImages().isEmpty()) {
            return null;
        }
        return color.getImages().stream()
                .sorted(Comparator
                        .comparing((ProductImage img) -> Boolean.TRUE.equals(img.getIsMainForColor()), Comparator.reverseOrder())
                        .thenComparing(ProductImage::getOrderIndex, Comparator.nullsLast(Integer::compareTo)))
                .map(ProductImage::getUrl)
                .map(ProductImageUrlResolverUtil::toPublicUrl)
                .filter(url -> url != null && !url.isBlank())
                .findFirst()
                .orElse(null);
    }

    private List<String> extractColorHexes(Product product) {
        return sortColors(product).stream()
                .map(ProductColor::getHexCode)
                .filter(hex -> hex != null && !hex.isBlank())
                .map(String::trim)
                .toList();
    }

    private List<ProductListItemView.ColorThumbnail> extractColorThumbnails(Product product) {
        return sortColors(product).stream()
                .map(c -> {
                    String imgUrl = resolveColorMainImage(c);
                    if (imgUrl == null) return null;
                    return new ProductListItemView.ColorThumbnail(
                            c.getId(),
                            c.getColorName(),
                            c.getHexCode(),
                            imgUrl
                    );
                })
                .filter(Objects::nonNull)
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
