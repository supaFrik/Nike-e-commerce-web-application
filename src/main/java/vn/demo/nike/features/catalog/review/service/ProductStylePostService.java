package vn.demo.nike.features.catalog.review.service;


import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;
import vn.demo.nike.features.admin.product.exception.InvalidUploadedImageException;
import vn.demo.nike.features.admin.product.exception.ProductNotFoundException;
import vn.demo.nike.features.admin.product.model.ImageMetaData;
import vn.demo.nike.features.admin.product.service.ProductImageStorageService;
import vn.demo.nike.features.catalog.product.entity.Product;
import vn.demo.nike.features.catalog.product.repository.ProductRepository;
import vn.demo.nike.features.catalog.review.dto.StylePostResponse;
import vn.demo.nike.features.catalog.review.entity.ProductStylePost;
import vn.demo.nike.features.catalog.review.enums.StylePostStatus;
import vn.demo.nike.features.catalog.review.exception.ProductStylePostNotFoundException;
import vn.demo.nike.features.catalog.review.repository.ProductStylePostRepository;
import vn.demo.nike.features.user.entity.User;

import java.io.IOException;
import java.time.LocalDateTime;
import java.util.List;

@Service
@RequiredArgsConstructor
public class ProductStylePostService {

    private static final long MAX_FILE_SIZE = 5 * 1024 * 1024;

    private static final List<String> ALLOWED_CONTENT_TYPES = List.of(
            "image/jpeg",
            "image/png",
            "image/webp"
    );

    private final ProductRepository productRepository;
    private final ProductStylePostRepository productStylePostRepository;
    private final ProductImageStorageService productImageStorageService;

    @Transactional
    public StylePostResponse uploadImg(Long productId, User currentUser, MultipartFile file, String socialHandle) {
        validateImageFile(file);
        String uploadedImageUrl;
        String publicId;
        try {
            byte[] fileBytes = file.getBytes();
            ImageMetaData metaData = productImageStorageService.upload(fileBytes, "styles", "product-" + productId);
            uploadedImageUrl = metaData.url();
            publicId = metaData.providerPublicId();
        } catch (IOException ex) {
            throw new InvalidUploadedImageException("Uploaded failed! Please check again.");
        }

        Product product = productRepository.findById(productId).orElseThrow(() -> new ProductNotFoundException(productId));

        ProductStylePost newPost = ProductStylePost.builder()
                .product(product)
                .user(currentUser)
                .imageUrl(uploadedImageUrl)
                .cloudinaryPublicId(publicId)
                .socialHandle(socialHandle)
                .status(StylePostStatus.PENDING)
                .build();

        ProductStylePost savedPost = productStylePostRepository.save(newPost);

        return StylePostResponse.fromEntity(savedPost);
    }

    private void validateImageFile(MultipartFile file) {
        if (file == null || file.isEmpty()) {
            throw new InvalidUploadedImageException("File cannot be empty");
        }
        if (file.getSize() > MAX_FILE_SIZE) {
            throw new InvalidUploadedImageException("File cannot exceed 5MB");
        }

        String contentType = file.getContentType();
        if (contentType == null || !ALLOWED_CONTENT_TYPES.contains(contentType)) {
            throw new InvalidUploadedImageException("Image type is not supported !");
        }
    }

    @Transactional(readOnly = true)
    public List<StylePostResponse> getAllPosts(Long productId) {
        List<ProductStylePost> posts = productStylePostRepository.findByProductIdAndStatusOrderByCreateDateDesc(productId, StylePostStatus.APPROVED);
        if (posts == null) {
            return List.of();
        }
        return posts.stream()
                .map(StylePostResponse::fromEntity)
                .toList();
    }

    @Transactional
    public void disapprovePost(Long postId, User adminUser) {
        ProductStylePost chosen = productStylePostRepository.findById(postId)
                .orElseThrow(() -> new ProductStylePostNotFoundException(postId));

        chosen.setStatus(StylePostStatus.REJECTED);
        chosen.setReviewedAt(LocalDateTime.now());
        chosen.setReviewedBy(adminUser);
        productStylePostRepository.save(chosen);
    }
}
