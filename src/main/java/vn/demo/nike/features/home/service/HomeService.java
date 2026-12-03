package vn.demo.nike.features.home.service;

import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import vn.demo.nike.features.catalog.category.dto.response.RunningSectionView;
import vn.demo.nike.features.catalog.product.dto.request.ProductListItemView;
import vn.demo.nike.features.catalog.product.dto.response.ProductQueryResponseMapper;
import vn.demo.nike.features.catalog.product.repository.ProductRepository;

import java.util.List;

@Service
@RequiredArgsConstructor
public class HomeService {

    private final ProductRepository productRepository;
    private final ProductQueryResponseMapper productQueryResponseMapper;

    @Value("${app.home.running-section-type:Running Shoes}")
    private String runningSectionType = "Running Shoes";

    public RunningSectionView getRunningSection() {
        try {
            Pageable pageable = PageRequest.of(0, 8, Sort.by("createDate").descending());
            List<ProductListItemView> products = productRepository.findProductListByType(runningSectionType, pageable)
                    .map(productQueryResponseMapper::toProductListItemView)
                    .getContent();
            return new RunningSectionView(null, "Giày chạy bộ", products);
        } catch (Exception ex) {
            return new RunningSectionView(null, "Giày chạy bộ", List.of());
        }
    }

    public List<ProductListItemView> getTravelEssentials() {
        try {
            Pageable pageable = PageRequest.of(0, 10, Sort.by("id").ascending());
            return productRepository.findProductListByType("Travel Essentials", pageable)
                    .map(productQueryResponseMapper::toProductListItemView)
                    .getContent();
        } catch (Exception ex) {
            return List.of();
        }
    }
}
