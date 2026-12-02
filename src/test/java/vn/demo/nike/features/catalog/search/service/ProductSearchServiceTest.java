package vn.demo.nike.features.catalog.search.service;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.Pageable;
import vn.demo.nike.features.catalog.search.dto.request.ProductSearchRequest;
import vn.demo.nike.features.catalog.search.dto.response.ProductSearchPageResponse;
import vn.demo.nike.features.catalog.search.entity.ProductSearchCriteria;
import vn.demo.nike.features.catalog.search.repository.ProductSearchRepository;
import vn.demo.nike.features.catalog.search.repository.projection.SearchProductProjection;

import java.math.BigDecimal;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class ProductSearchServiceTest {

    @Mock
    private ProductSearchRepository productSearchRepository;

    @InjectMocks
    private ProductSearchService productSearchService;

    private SearchProductProjection projection(long id, String name, BigDecimal price, BigDecimal salePrice, String imageUrl) {
        return new SearchProductProjection() {
            @Override public Long getId() { return id; }
            @Override public String getName() { return name; }
            @Override public BigDecimal getPrice() { return price; }
            @Override public BigDecimal getSalePrice() { return salePrice; }
            @Override public String getCategoryName() { return "Nam"; }
            @Override public String getImageUrl() { return imageUrl; }
        };
    }

    @Test
    void criteria_clampsBoundsAndNormalizesSort() {
        ProductSearchRequest req = new ProductSearchRequest();
        req.setQuery("  air max  ");
        req.setCategory("  Nam ");
        req.setSort("invalid-sort");
        req.setPage(0);
        req.setPageSize(500);

        ProductSearchCriteria criteria = new ProductSearchCriteria(req);

        assertEquals("air max", criteria.getQuery());
        assertEquals("Nam", criteria.getCategory());
        assertEquals("newest", criteria.getSort());
        assertEquals(1, criteria.getPage());
        assertEquals(100, criteria.getPageSize());
    }

    @Test
    void search_escapesWildcardsAndPreservesOriginalQueryInResponse() {
        ProductSearchRequest req = new ProductSearchRequest();
        req.setQuery("100%_cotton!test");
        Page<SearchProductProjection> page = new PageImpl<>(List.of());
        when(productSearchRepository.search(any(), any(), any(), any(Pageable.class))).thenReturn(page);

        ProductSearchPageResponse response = productSearchService.search(new ProductSearchCriteria(req));

        verify(productSearchRepository).search(eq("100!%!_cotton!!test"), isNull(), eq("newest"), any(Pageable.class));
        assertEquals("100%_cotton!test", response.getQuery());
    }

    @Test
    void search_validatesHasSaleAndResolvesImageUrl() {
        List<SearchProductProjection> rows = List.of(
                projection(1L, "Valid Sale", new BigDecimal("200"), new BigDecimal("150"), "shoe.png"),
                projection(2L, "Zero Sale", new BigDecimal("200"), BigDecimal.ZERO, "/http://cdn.test/img.jpg"),
                projection(3L, "High Sale", new BigDecimal("200"), new BigDecimal("250"), null)
        );
        when(productSearchRepository.search(any(), any(), any(), any(Pageable.class))).thenReturn(new PageImpl<>(rows));

        ProductSearchPageResponse response = productSearchService.search(new ProductSearchCriteria(new ProductSearchRequest()));

        assertTrue(response.getItems().get(0).isHasSale());
        assertEquals("/uploads/products/shoe.png", response.getItems().get(0).getImageUrl());
        assertFalse(response.getItems().get(1).isHasSale());
        assertEquals("http://cdn.test/img.jpg", response.getItems().get(1).getImageUrl());
        assertFalse(response.getItems().get(2).isHasSale());
    }

    @Test
    void search_passesNormalizedSortAndZeroBasedPageable() {
        when(productSearchRepository.search(any(), any(), any(), any(Pageable.class))).thenReturn(new PageImpl<>(List.of()));

        ProductSearchRequest priceReq = new ProductSearchRequest();
        priceReq.setSort("price-low");
        priceReq.setPage(2);
        priceReq.setPageSize(24);
        productSearchService.search(new ProductSearchCriteria(priceReq));

        ArgumentCaptor<Pageable> captor = ArgumentCaptor.forClass(Pageable.class);
        verify(productSearchRepository).search(isNull(), isNull(), eq("price-low"), captor.capture());
        assertEquals(1, captor.getValue().getPageNumber());
        assertEquals(24, captor.getValue().getPageSize());
    }
}
