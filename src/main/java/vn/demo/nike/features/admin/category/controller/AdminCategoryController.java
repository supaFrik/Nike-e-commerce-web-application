package vn.demo.nike.features.admin.category.controller;

import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import vn.demo.nike.features.admin.category.dto.request.AdminCategoryCreateRequest;
import vn.demo.nike.features.admin.category.dto.request.AdminCategoryProductAssignRequest;
import vn.demo.nike.features.admin.category.dto.request.AdminCategoryProductReassignRequest;
import vn.demo.nike.features.admin.category.dto.response.AdminCategoryProductItemResponse;
import vn.demo.nike.features.admin.category.dto.response.AdminCategoryResponse;
import vn.demo.nike.features.admin.category.service.AdminCategoryService;

import java.util.List;

@RestController
@RequiredArgsConstructor
@RequestMapping("/admin/api/categories")
public class AdminCategoryController {

    private final AdminCategoryService adminCategoryService;

    @PostMapping
    public ResponseEntity<AdminCategoryResponse> createCategory(@Valid @RequestBody AdminCategoryCreateRequest request) {
        return ResponseEntity.ok(adminCategoryService.createCategory(request));
    }

    @PutMapping("/{id}")
    public ResponseEntity<AdminCategoryResponse> updateCategory(
            @PathVariable Long id,
            @Valid @RequestBody AdminCategoryCreateRequest request
    ) {
        return ResponseEntity.ok(adminCategoryService.updateCategory(id, request));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deleteCategory(@PathVariable Long id) {
        adminCategoryService.deleteCategory(id);
        return ResponseEntity.noContent().build();
    }

    @GetMapping("/{id}/products")
    public ResponseEntity<List<AdminCategoryProductItemResponse>> getCategoryProducts(@PathVariable Long id) {
        return ResponseEntity.ok(adminCategoryService.getProductsByCategory(id));
    }

    @GetMapping("/{id}/available-products")
    public ResponseEntity<List<AdminCategoryProductItemResponse>> getAvailableProducts(@PathVariable Long id) {
        return ResponseEntity.ok(adminCategoryService.getAvailableProductsForCategory(id));
    }

    @PutMapping("/{id}/products/reassign")
    public ResponseEntity<Void> reassignProduct(
            @PathVariable Long id,
            @Valid @RequestBody AdminCategoryProductReassignRequest request
    ) {
        adminCategoryService.reassignProduct(id, request);
        return ResponseEntity.ok().build();
    }

    @PutMapping("/{id}/products/assign")
    public ResponseEntity<Void> assignProducts(
            @PathVariable Long id,
            @Valid @RequestBody AdminCategoryProductAssignRequest request
    ) {
        adminCategoryService.assignProducts(id, request);
        return ResponseEntity.ok().build();
    }
}
