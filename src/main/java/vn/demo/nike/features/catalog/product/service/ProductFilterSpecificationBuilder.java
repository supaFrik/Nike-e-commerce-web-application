package vn.demo.nike.features.catalog.product.service;

import jakarta.persistence.criteria.CriteriaBuilder;
import jakarta.persistence.criteria.CriteriaQuery;
import jakarta.persistence.criteria.Expression;
import jakarta.persistence.criteria.Join;
import jakarta.persistence.criteria.JoinType;
import jakarta.persistence.criteria.Predicate;
import jakarta.persistence.criteria.Root;
import jakarta.persistence.criteria.Subquery;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.stereotype.Component;
import vn.demo.nike.features.catalog.product.entity.Product;
import vn.demo.nike.features.catalog.product.entity.ProductColor;
import vn.demo.nike.features.catalog.product.entity.ProductVariant;
import vn.demo.nike.features.catalog.product.enums.ProductStatus;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;

/**
 * Builds JPA Specifications for advanced catalog filtering.
 */
@Component
public class ProductFilterSpecificationBuilder {

    private static final BigDecimal TWO_MILLION = new BigDecimal("2000000");
    private static final BigDecimal FOUR_MILLION = new BigDecimal("4000000");
    private static final BigDecimal SIX_MILLION = new BigDecimal("6000000");

    private static final Map<String, Long> GENDER_CATEGORY_IDS = Map.of(
            "MEN", 1L,
            "WOMEN", 2L,
            "KIDS", 3L,
            "UNISEX", 4L
    );

    public Specification<Product> build(ProductListService.ProductListFilter filter) {
        return (root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();
            predicates.add(root.get("productStatus").in(ProductStatus.ACTIVE, ProductStatus.FEW_LEFT));

            addCategoryPredicates(filter, root, predicates);
            addSalePredicates(filter, root, cb, predicates);
            addPriceRangePredicates(filter, root, cb, predicates);
            addSportAndTypePredicates(filter, root, cb, predicates);
            addSizeSubquery(filter, root, query, cb, predicates);
            addColorSubquery(filter, root, query, cb, predicates);

            return cb.and(predicates.toArray(new Predicate[0]));
        };
    }

    private void addCategoryPredicates(ProductListService.ProductListFilter filter,
                                       Root<Product> root,
                                       List<Predicate> predicates) {
        Set<Long> categoryIds = new LinkedHashSet<>();
        if (filter.getCategoryId() != null) {
            categoryIds.add(filter.getCategoryId());
        }
        if (filter.getGenders() != null) {
            for (String gender : filter.getGenders()) {
                if (gender == null) {
                    continue;
                }
                Long mappedId = GENDER_CATEGORY_IDS.get(gender.trim().toUpperCase(Locale.ROOT));
                if (mappedId != null) {
                    categoryIds.add(mappedId);
                }
            }
        }
        if (filter.getSegments() != null) {
            for (String segment : filter.getSegments()) {
                if (segment != null && "KIDS".equalsIgnoreCase(segment.trim())) {
                    categoryIds.add(3L);
                }
            }
        }
        if (!categoryIds.isEmpty()) {
            predicates.add(root.get("category").get("id").in(categoryIds));
        }
    }

    private void addSalePredicates(ProductListService.ProductListFilter filter,
                                   Root<Product> root,
                                   CriteriaBuilder cb,
                                   List<Predicate> predicates) {
        if (Boolean.TRUE.equals(filter.getSale())) {
            predicates.add(cb.isNotNull(root.get("salePrice")));
            predicates.add(cb.greaterThan(root.get("salePrice"), BigDecimal.ZERO));
        }
    }

    private void addPriceRangePredicates(ProductListService.ProductListFilter filter,
                                         Root<Product> root,
                                         CriteriaBuilder cb,
                                         List<Predicate> predicates) {
        if (filter.getPriceRanges() == null || filter.getPriceRanges().isEmpty()) {
            return;
        }
        List<Predicate> pricePreds = new ArrayList<>();
        Expression<BigDecimal> effectivePrice = cb.<BigDecimal>coalesce()
                .value(root.get("salePrice"))
                .value(root.get("price"));
        for (String range : filter.getPriceRanges()) {
            if (range == null) {
                continue;
            }
            switch (range.trim().toUpperCase(Locale.ROOT)) {
                case "UNDER_2M" -> pricePreds.add(cb.lessThan(effectivePrice, TWO_MILLION));
                case "2M_4M" -> pricePreds.add(cb.between(effectivePrice, TWO_MILLION, FOUR_MILLION));
                case "4M_6M" -> pricePreds.add(cb.between(effectivePrice, FOUR_MILLION, SIX_MILLION));
                case "OVER_6M" -> pricePreds.add(cb.greaterThan(effectivePrice, SIX_MILLION));
                default -> { }
            }
        }
        if (!pricePreds.isEmpty()) {
            predicates.add(cb.or(pricePreds.toArray(new Predicate[0])));
        }
    }

    private void addSportAndTypePredicates(ProductListService.ProductListFilter filter,
                                           Root<Product> root,
                                           CriteriaBuilder cb,
                                           List<Predicate> predicates) {
        List<String> sportTokens = new ArrayList<>();
        if (filter.getType() != null && !filter.getType().isBlank()) {
            sportTokens.add(filter.getType().trim());
        }
        if (filter.getSports() != null) {
            for (String sport : filter.getSports()) {
                if (sport != null && !sport.isBlank()) {
                    String normalized = "TRAINING_GYM".equalsIgnoreCase(sport.trim()) ? "Training" : sport.trim();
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
    }

    private void addSizeSubquery(ProductListService.ProductListFilter filter,
                                 Root<Product> root,
                                 CriteriaQuery<?> query,
                                 CriteriaBuilder cb,
                                 List<Predicate> predicates) {
        if (filter.getSizes() == null || filter.getSizes().isEmpty()) {
            return;
        }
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

    private void addColorSubquery(ProductListService.ProductListFilter filter,
                                  Root<Product> root,
                                  CriteriaQuery<?> query,
                                  CriteriaBuilder cb,
                                  List<Predicate> predicates) {
        if (filter.getColors() == null || filter.getColors().isEmpty()) {
            return;
        }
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
}
