package vn.demo.nike.features.catalog.search.entity;

import lombok.Getter;
import vn.demo.nike.features.catalog.search.dto.request.ProductSearchRequest;

@Getter
public class ProductSearchCriteria {

    private final String query;
    private final String category;
    private final String sort;
    private final int page;
    private final int pageSize;

    public ProductSearchCriteria(ProductSearchRequest req) {
        this.query = req.getQuery() != null && !req.getQuery().trim().isBlank() ? req.getQuery().trim() : null;
        this.category = req.getCategory() != null && !req.getCategory().trim().isBlank() ? req.getCategory().trim() : null;
        this.sort = (req.getSort() == null || req.getSort().isBlank()) ? "newest" : req.getSort();
        this.page = req.getPage() == null ? 1 : req.getPage();
        this.pageSize = req.getPageSize() == null ? 24 : req.getPageSize();
    }
}
