package vn.demo.nike.features.admin.category.service;

import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.demo.nike.features.admin.category.dto.request.AdminCategoryCreateRequest;
import vn.demo.nike.features.admin.category.dto.request.AdminCategoryProductAssignRequest;
import vn.demo.nike.features.admin.category.dto.request.AdminCategoryProductReassignRequest;
import vn.demo.nike.features.admin.category.dto.response.AdminCategoryProductItemResponse;
import vn.demo.nike.features.admin.category.dto.response.AdminCategoryResponse;
import vn.demo.nike.features.catalog.category.entity.Category;
import vn.demo.nike.features.catalog.category.repository.CategoryRepository;
import vn.demo.nike.features.catalog.product.entity.Product;
import vn.demo.nike.features.catalog.product.entity.ProductColor;
import vn.demo.nike.features.catalog.product.entity.ProductImage;
import vn.demo.nike.features.catalog.product.entity.ProductVariant;
import vn.demo.nike.features.catalog.product.repository.ProductRepository;
import vn.demo.nike.shared.util.ProductImageUrlResolverUtil;

import java.util.Comparator;
import java.util.List;
import java.util.Objects;

@Service
@RequiredArgsConstructor
public class AdminCategoryService {

    private final CategoryRepository categoryRepository;
    private final ProductRepository productRepository;

    @Transactional
    public AdminCategoryResponse createCategory(AdminCategoryCreateRequest request) {
        String normalizedName = normalizeName(request.name());

        if (categoryRepository.existsByNameIgnoreCase(normalizedName)) {
            throw new IllegalArgumentException("Category name already exists.");
        }

        Category savedCategory = categoryRepository.save(Category.builder()
                .name(normalizedName)
                .build());

        return new AdminCategoryResponse(savedCategory.getId(), savedCategory.getName(), "/admin/category/list");
    }

    @Transactional
    public AdminCategoryResponse updateCategory(Long id, AdminCategoryCreateRequest request) {
        Category category = categoryRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy danh mục #" + id));

        String normalizedName = normalizeName(request.name());
        if (categoryRepository.existsByNameIgnoreCaseAndIdNot(normalizedName, id)) {
            throw new IllegalArgumentException("Tên danh mục '" + normalizedName + "' đã được sử dụng.");
        }

        category.setName(normalizedName);
        categoryRepository.save(category);
        return new AdminCategoryResponse(category.getId(), category.getName(), "/admin/category/list");
    }

    @Transactional
    public void deleteCategory(Long id) {
        Category category = categoryRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy danh mục #" + id));

        if (category.getProducts() != null && !category.getProducts().isEmpty()) {
            throw new IllegalArgumentException("Không thể xóa danh mục đang có " + category.getProducts().size() + " sản phẩm liên kết.");
        }

        categoryRepository.delete(category);
    }

    @Transactional(readOnly = true)
    public List<AdminCategoryProductItemResponse> getProductsByCategory(Long categoryId) {
        if (!categoryRepository.existsById(categoryId)) {
            throw new IllegalArgumentException("Không tìm thấy danh mục #" + categoryId);
        }
        return productRepository.findTop100ByCategoryIdOrderByNameAsc(categoryId).stream()
                .map(this::toCategoryProductItem)
                .toList();
    }

    @Transactional(readOnly = true)
    public List<AdminCategoryProductItemResponse> getAvailableProductsForCategory(Long categoryId) {
        if (!categoryRepository.existsById(categoryId)) {
            throw new IllegalArgumentException("Không tìm thấy danh mục #" + categoryId);
        }
        return productRepository.findTop100ByCategoryIdNotOrderByNameAsc(categoryId).stream()
                .map(this::toCategoryProductItem)
                .toList();
    }

    @Transactional
    public void reassignProduct(Long categoryId, AdminCategoryProductReassignRequest request) {
        if (!categoryRepository.existsById(categoryId)) {
            throw new IllegalArgumentException("Không tìm thấy danh mục nguồn #" + categoryId);
        }
        if (request.targetCategoryId().equals(categoryId)) {
            throw new IllegalArgumentException("Sản phẩm đã thuộc danh mục này.");
        }
        Category targetCategory = categoryRepository.findById(request.targetCategoryId())
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy danh mục đích #" + request.targetCategoryId()));

        Product product = productRepository.findById(request.productId())
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy sản phẩm #" + request.productId()));

        if (product.getCategory() == null || !product.getCategory().getId().equals(categoryId)) {
            throw new IllegalArgumentException("Sản phẩm không thuộc danh mục hiện tại.");
        }

        product.setCategory(targetCategory);
        productRepository.save(product);
    }

    @Transactional
    public void assignProducts(Long categoryId, AdminCategoryProductAssignRequest request) {
        Category targetCategory = categoryRepository.findById(categoryId)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy danh mục #" + categoryId));

        if (request.productIds() == null || request.productIds().isEmpty()) {
            throw new IllegalArgumentException("Vui lòng chọn ít nhất một sản phẩm.");
        }

        List<Product> products = productRepository.findAllById(request.productIds());
        for (Product p : products) {
            p.setCategory(targetCategory);
        }
        productRepository.saveAll(products);
    }

    private AdminCategoryProductItemResponse toCategoryProductItem(Product product) {
        String imageUrl = null;
        String sku = null;
        int totalStock = 0;

        if (product.getColors() != null) {
            for (ProductColor c : product.getColors()) {
                if (imageUrl == null && c.getImages() != null && !c.getImages().isEmpty()) {
                    for (ProductImage img : c.getImages()) {
                        if (Boolean.TRUE.equals(img.getIsMainForColor())) {
                            imageUrl = ProductImageUrlResolverUtil.toPublicUrl(img.getUrl());
                            break;
                        }
                    }
                    if (imageUrl == null) {
                        imageUrl = ProductImageUrlResolverUtil.toPublicUrl(c.getImages().get(0).getUrl());
                    }
                }
                if (c.getVariants() != null) {
                    for (ProductVariant v : c.getVariants()) {
                        if (sku == null && v.getSku() != null && !v.getSku().isBlank()) {
                            sku = v.getSku();
                        }
                        if (v.getStock() != null) {
                            totalStock += v.getStock();
                        }
                    }
                }
            }
        }

        if (sku == null) {
            sku = "NK-" + product.getId();
        }

        String statusLabel = product.getProductStatus() != null ? product.getProductStatus().name() : "ACTIVE";

        return new AdminCategoryProductItemResponse(
                product.getId(),
                product.getName(),
                sku,
                product.getCategory() != null ? product.getCategory().getName() : "",
                product.getPrice(),
                product.getSalePrice(),
                totalStock,
                imageUrl,
                statusLabel
        );
    }

    private String normalizeName(String name) {
        if (name == null) {
            throw new IllegalArgumentException("Category name is required.");
        }

        String normalized = name.trim().replaceAll("\\s+", " ");
        if (normalized.isBlank()) {
            throw new IllegalArgumentException("Category name is required.");
        }
        return normalized;
    }
}
