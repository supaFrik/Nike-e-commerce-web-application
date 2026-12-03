package vn.demo.nike.features.home.service;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.Pageable;
import vn.demo.nike.features.catalog.category.dto.response.RunningSectionView;
import vn.demo.nike.features.catalog.product.dto.request.ProductListItemView;
import vn.demo.nike.features.catalog.product.dto.response.ProductQueryResponseMapper;
import vn.demo.nike.features.catalog.product.repository.ProductRepository;

import java.math.BigDecimal;
import java.util.List;
import java.util.stream.IntStream;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class HomeServiceTest {

    @Mock private ProductRepository productRepository;
    @Mock private ProductQueryResponseMapper productQueryResponseMapper;
    @InjectMocks private HomeService homeService;

    private ProductListItemView view(long id) {
        return new ProductListItemView(id, "Shoe " + id, BigDecimal.valueOf(100), null, false, null, "Shoes", "Running", "hero.jpg", 2);
    }

    @Test
    void getRunningSection_returnsProductsWhenExists() {
        List<ProductListItemView> products = IntStream.rangeClosed(1, 8).mapToObj(i -> view((long) i)).toList();
        Page<ProductListItemView> page = new PageImpl<>(products);

        when(productRepository.findProductListByType(eq(HomeService.runningSectionType), any(Pageable.class))).thenReturn(page);
        when(productQueryResponseMapper.toProductListItemView(any())).thenAnswer(inv -> inv.getArgument(0));

        RunningSectionView result = homeService.getRunningSection();

        assertEquals("Giày chạy bộ", result.getCategoryName());
        assertEquals(8, result.getProducts().size());
    }

    @Test
    void getRunningSection_returnsEmptyListWhenException() {
        when(productRepository.findProductListByType(any(), any())).thenThrow(new RuntimeException("DB error"));

        RunningSectionView result = homeService.getRunningSection();

        assertEquals("Giày chạy bộ", result.getCategoryName());
        assertTrue(result.getProducts().isEmpty());
    }

    @Test
    void getRunningSection_returnsEmptyListWhenNoProducts() {
        when(productRepository.findProductListByType(eq(HomeService.runningSectionType), any(Pageable.class)))
                .thenReturn(new PageImpl<>(List.of()));

        RunningSectionView result = homeService.getRunningSection();

        assertEquals("Giày chạy bộ", result.getCategoryName());
        assertTrue(result.getProducts().isEmpty());
    }

    @Test
    void getTravelEssentials_returnsTravelProducts() {
        Page<ProductListItemView> page = new PageImpl<>(List.of(view(101L)));
        when(productRepository.findProductListByType(eq("Travel Essentials"), any(Pageable.class))).thenReturn(page);
        when(productQueryResponseMapper.toProductListItemView(any())).thenAnswer(inv -> inv.getArgument(0));

        List<ProductListItemView> result = homeService.getTravelEssentials();

        assertEquals(1, result.size());
        assertEquals(101L, result.get(0).getId());
    }
}
