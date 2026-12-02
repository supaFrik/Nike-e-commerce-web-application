package vn.demo.nike.features.catalog.search.entity;

import lombok.Getter;
import vn.demo.nike.features.catalog.search.dto.request.ProductSearchRequest;

import java.util.Set;

@Getter
public class ProductSearchCriteria {

    private static final int DEFAULT_PAGE = 1;
    private static final int DEFAULT_PAGE_SIZE = 24;
    private static final int MAX_PAGE_SIZE = 100;
    private static final Set<String> ALLOWED_SORTS = Set.of("newest", "price-low", "price-high", "featured");

    private final String query;
    private final String category;
    private final String sort;
    private final int page;
    private final int pageSize;

    public ProductSearchCriteria(ProductSearchRequest req) {
        this.query = normalize(req != null ? req.getQuery() : null, 100);
        this.category = normalize(req != null ? req.getCategory() : null, 50);
        String rawSort = req != null ? normalize(req.getSort(), 30) : null;
        this.sort = (rawSort != null && ALLOWED_SORTS.contains(rawSort)) ? rawSort : "newest";
        Integer rawPage = req != null ? req.getPage() : null;
        this.page = (rawPage == null || rawPage < DEFAULT_PAGE) ? DEFAULT_PAGE : rawPage;
        Integer rawSize = req != null ? req.getPageSize() : null;
        this.pageSize = (rawSize == null || rawSize <= 0) ? DEFAULT_PAGE_SIZE : Math.min(rawSize, MAX_PAGE_SIZE);
    }

    private String normalize(String input, int maxLength) {
        if (input == null) return null;
        String trimmed = input.trim();
        if (trimmed.isEmpty()) return null;
        return trimmed.length() > maxLength ? trimmed.substring(0, maxLength) : trimmed;
    }
}
