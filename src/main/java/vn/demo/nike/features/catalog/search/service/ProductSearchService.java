package vn.demo.nike.features.catalog.search.service;

import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.lang.NonNull;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.demo.nike.features.catalog.search.dto.response.ProductSearchItemResponse;
import vn.demo.nike.features.catalog.search.dto.response.ProductSearchPageResponse;
import vn.demo.nike.features.catalog.search.entity.ProductSearchCriteria;
import vn.demo.nike.features.catalog.search.repository.ProductSearchRepository;
import vn.demo.nike.features.catalog.search.repository.projection.SearchProductProjection;
import vn.demo.nike.shared.util.ProductImageUrlResolverUtil;

import java.math.BigDecimal;
import java.util.List;

@Service
@RequiredArgsConstructor
public class ProductSearchService {

    private final ProductSearchRepository productSearchRepository;

    @Transactional(readOnly = true)
    public ProductSearchPageResponse search(@NonNull ProductSearchCriteria criteria) {
        Pageable pageable = PageRequest.of(criteria.getPage() - 1, criteria.getPageSize());

        Page<SearchProductProjection> page = productSearchRepository.search(
                escapeLike(criteria.getQuery()),
                criteria.getCategory(),
                criteria.getSort(),
                pageable
        );

        List<ProductSearchItemResponse> items = mapItems(page.getContent());

        return buildResponse(criteria, page, items);
    }

    private String escapeLike(String query) {
        if (query == null) {
            return null;
        }
        return query
                .replace("!", "!!")
                .replace("%", "!%")
                .replace("_", "!_");
    }

    private ProductSearchPageResponse buildResponse(ProductSearchCriteria criteria, Page<SearchProductProjection> page, List<ProductSearchItemResponse> items) {
        return new ProductSearchPageResponse(
                items,
                page.getTotalElements(),
                criteria.getPage(),
                criteria.getPageSize(),
                page.getTotalPages(),
                criteria.getQuery(),
                criteria.getCategory(),
                criteria.getSort()
        );
    }

    private List<ProductSearchItemResponse> mapItems(List<SearchProductProjection> content) {
        return content.stream().map(
                p -> {
                    boolean hasSale = p.getSalePrice() != null
                            && p.getSalePrice().compareTo(BigDecimal.ZERO) > 0
                            && (p.getPrice() == null || p.getSalePrice().compareTo(p.getPrice()) < 0);
                    return new ProductSearchItemResponse(
                            p.getId(),
                            p.getName(),
                            p.getPrice(),
                            p.getSalePrice(),
                            hasSale,
                            p.getCategoryName(),
                            ProductImageUrlResolverUtil.toPublicUrl(p.getImageUrl())
                    );
                }
        ).toList();
    }
}
