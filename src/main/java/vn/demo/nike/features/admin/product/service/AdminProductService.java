package vn.demo.nike.features.admin.product.service;

import jakarta.transaction.Transactional;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;
import vn.demo.nike.features.admin.product.dto.request.AdminProductCreateRequest;
import vn.demo.nike.features.admin.product.dto.request.AdminStockUpdateRequest;
import vn.demo.nike.features.admin.product.dto.response.AdminCreatedProductResponse;
import vn.demo.nike.features.admin.product.dto.response.AdminProductCategoryOptionResponse;
import vn.demo.nike.features.admin.product.dto.response.AdminProductFormResponse;
import vn.demo.nike.features.admin.product.dto.response.AdminProductVariantMatrixResponse;
import vn.demo.nike.features.admin.product.exception.ProductNotFoundException;
import vn.demo.nike.features.catalog.cart.repository.CartItemRepository;
import vn.demo.nike.features.catalog.category.entity.Category;
import vn.demo.nike.features.catalog.category.exception.CategoryNotFoundException;
import vn.demo.nike.features.catalog.category.repository.CategoryRepository;
import vn.demo.nike.features.catalog.product.entity.Product;
import vn.demo.nike.features.catalog.product.entity.ProductImage;
import vn.demo.nike.features.catalog.product.repository.ProductRepository;

import java.util.List;
import java.util.Map;

@Slf4j
@Service
@RequiredArgsConstructor
public class AdminProductService {

    private final ProductRepository productRepository;
    private final CategoryRepository categoryRepository;
    private final CartItemRepository cartItemRepository;
    private final ProductValidationService productValidationService;
    private final ProductCleanupService productCleanupService;
    private final ProductBuilderService productBuilderService;
    private final ProductFileMapService productFileMapService;
    private final AdminProductViewMapper productViewMapper;
    private final AdminProductVariantService productVariantService;

    @Transactional
    public AdminCreatedProductResponse createProduct(AdminProductCreateRequest request,
                                                     List<MultipartFile> files,
                                                     List<String> fileClientKeys) {
        Map<String, MultipartFile> uploadedFiles = productFileMapService.buildFileMap(files, fileClientKeys);
        productValidationService.validateCreateOrUpdateRequest(request, uploadedFiles, Map.of());

        Category category = findCategory(request.getCategoryId());
        Product product = new Product();
        productBuilderService.applyProductFields(product, request, category);
        productBuilderService.rebuildColorBlocks(product, request, uploadedFiles, Map.of());

        Product savedProduct = productRepository.save(product);
        return productViewMapper.toCreatedResponse(savedProduct);
    }

    @Transactional
    public AdminCreatedProductResponse updateProduct(Long productId,
                                                     AdminProductCreateRequest request,
                                                     List<MultipartFile> files,
                                                     List<String> fileClientKeys) {
        Product product = findProduct(productId);
        Map<String, MultipartFile> uploadedFiles = productFileMapService.buildFileMap(files, fileClientKeys);
        Map<Long, ProductImage> existingImages = productVariantService.indexExistingImages(product);
        List<Long> removedVariantIds = productVariantService.collectRemovedVariantIds(product, request);

        productValidationService.validateCreateOrUpdateRequest(request, uploadedFiles, existingImages);

        Category category = findCategory(request.getCategoryId());
        List<String> pathsToDelete = productCleanupService.collectProviderIdsToDelete(request, existingImages);

        if (!removedVariantIds.isEmpty()) {
            cartItemRepository.deleteByVariant_IdIn(removedVariantIds);
        }

        productBuilderService.applyProductFields(product, request, category);
        productBuilderService.rebuildColorBlocksKeepingExistingIds(product, request, uploadedFiles, existingImages);

        Product savedProduct = productRepository.save(product);
        productCleanupService.scheduleDeleteAfterCommit(pathsToDelete);
        return productViewMapper.toCreatedResponse(savedProduct);
    }

    @Transactional
    public void deleteProduct(Long productId) {
        Product product = findProduct(productId);
        List<String> pathsToDelete = productCleanupService.collectAllProviderIds(product);
        List<Long> variantIds = productVariantService.collectVariantIds(product);

        if (!variantIds.isEmpty()) {
            cartItemRepository.deleteByVariant_IdIn(variantIds);
        }
        productRepository.delete(product);
        productCleanupService.scheduleDeleteAfterCommit(pathsToDelete);
    }

    @Transactional
    public AdminProductFormResponse getProductForm(Long productId) {
        return productViewMapper.toProductForm(findProduct(productId));
    }

    @Transactional
    public List<AdminProductCategoryOptionResponse> getCategoryOptions() {
        return categoryRepository.findAll(Sort.by(Sort.Direction.ASC, "name")).stream()
                .map(productViewMapper::toCategoryOption)
                .toList();
    }

    @Transactional
    public AdminProductVariantMatrixResponse getVariantMatrix(Long productId) {
        Product product = productRepository.findWithMatrixById(productId)
                .orElseThrow(() -> new ProductNotFoundException(productId));
        return productViewMapper.toVariantMatrix(product);
    }

    @Transactional
    public AdminProductVariantMatrixResponse updateVariantStock(Long productId, AdminStockUpdateRequest request) {
        Product product = productRepository.findWithMatrixById(productId)
                .orElseThrow(() -> new ProductNotFoundException(productId));

        productVariantService.applyStockUpdates(product, request);
        productRepository.save(product);
        return getVariantMatrix(productId);
    }

    private Product findProduct(Long productId) {
        return productRepository.findDetailById(productId)
                .orElseThrow(() -> new ProductNotFoundException(productId));
    }

    private Category findCategory(Long categoryId) {
        return categoryRepository.findById(categoryId)
                .orElseThrow(() -> new CategoryNotFoundException(categoryId));
    }
}
