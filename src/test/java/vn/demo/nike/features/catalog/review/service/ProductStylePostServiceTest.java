package vn.demo.nike.features.catalog.review.service;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.mock.web.MockMultipartFile;
import vn.demo.nike.features.admin.product.model.ImageMetaData;
import vn.demo.nike.features.admin.product.service.ProductImageStorageService;
import vn.demo.nike.features.catalog.product.entity.Product;
import vn.demo.nike.features.catalog.product.repository.ProductRepository;
import vn.demo.nike.features.catalog.review.dto.StylePostResponse;
import vn.demo.nike.features.catalog.review.entity.ProductStylePost;
import vn.demo.nike.features.catalog.review.enums.StylePostStatus;
import vn.demo.nike.features.catalog.review.repository.ProductStylePostRepository;
import vn.demo.nike.features.user.entity.User;

import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class ProductStylePostServiceTest {

    @Mock private ProductRepository productRepository;
    @Mock private ProductStylePostRepository productStylePostRepository;
    @Mock private ProductImageStorageService productImageStorageService;

    private ProductStylePostService service;

    @BeforeEach
    void setUp() {
        service = new ProductStylePostService(
                productRepository,
                productStylePostRepository,
                productImageStorageService
        );
    }

    @Test
    void uploadImg_usesProductImageStorageServiceAndSavesPendingPost() {
        Product product = new Product();
        product.setId(5L);
        User user = new User();
        user.setId(2L);
        MockMultipartFile file = new MockMultipartFile("file", "fit.jpg", "image/jpeg", new byte[]{1, 2, 3});

        when(productImageStorageService.upload(any(byte[].class), eq("styles"), eq("product-5")))
                .thenReturn(new ImageMetaData("https://cdn.example/fit.jpg", "pub-1"));
        when(productRepository.findById(5L)).thenReturn(Optional.of(product));
        when(productStylePostRepository.save(any(ProductStylePost.class)))
                .thenAnswer(inv -> inv.getArgument(0));

        StylePostResponse response = service.uploadImg(5L, user, file, "@runner");

        assertNotNull(response);
        assertEquals(StylePostStatus.PENDING, response.getStatus());
        assertEquals("https://cdn.example/fit.jpg", response.getImageUrl());
        verify(productImageStorageService).upload(any(byte[].class), eq("styles"), eq("product-5"));
    }

    @Test
    void disapprovePost_setsRejectedStatusAndSaves() {
        User admin = new User();
        admin.setId(1L);
        ProductStylePost post = ProductStylePost.builder()
                .status(StylePostStatus.PENDING)
                .build();

        when(productStylePostRepository.findById(10L)).thenReturn(Optional.of(post));

        service.disapprovePost(10L, admin);

        assertEquals(StylePostStatus.REJECTED, post.getStatus());
        assertEquals(admin, post.getReviewedBy());
        assertNotNull(post.getReviewedAt());
        verify(productStylePostRepository).save(post);
    }
}
