package vn.demo.nike.features.admin.category.service;

import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.demo.nike.features.admin.category.dto.request.AdminCategoryCreateRequest;
import vn.demo.nike.features.admin.category.dto.response.AdminCategoryResponse;
import vn.demo.nike.features.catalog.category.entity.Category;
import vn.demo.nike.features.catalog.category.repository.CategoryRepository;

@Service
@RequiredArgsConstructor
public class AdminCategoryService {

    private final CategoryRepository categoryRepository;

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
