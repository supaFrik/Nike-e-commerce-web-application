package vn.demo.nike.features.admin.product.service;

import jakarta.transaction.Transactional;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;
import vn.demo.nike.features.admin.product.dto.request.AdminProductColorRequest;
import vn.demo.nike.features.admin.product.dto.request.AdminStockUpdateRequest;
import vn.demo.nike.features.admin.product.dto.response.AdminProductVariantMatrixResponse;
import vn.demo.nike.features.catalog.product.repository.ProductVariantRepository;
import java.util.ArrayList;
import vn.demo.nike.features.admin.product.dto.response.AdminCreatedProductResponse;
import vn.demo.nike.features.admin.product.dto.response.AdminProductCategoryOptionResponse;
import vn.demo.nike.features.admin.product.dto.request.AdminProductCreateRequest;
import vn.demo.nike.features.admin.product.dto.request.AdminProductVariantRequest;
import vn.demo.nike.features.admin.product.dto.response.AdminProductFormResponse;
import vn.demo.nike.features.admin.product.exception.ProductNotFoundException;
import vn.demo.nike.features.catalog.cart.repository.CartItemRepository;
import vn.demo.nike.features.catalog.category.entity.Category;
import vn.demo.nike.features.catalog.category.exception.CategoryNotFoundException;
import vn.demo.nike.features.catalog.category.repository.CategoryRepository;
import vn.demo.nike.features.catalog.product.entity.Product;
import vn.demo.nike.features.catalog.product.entity.ProductColor;
import vn.demo.nike.features.catalog.product.entity.ProductImage;
import vn.demo.nike.features.catalog.product.entity.ProductVariant;
import vn.demo.nike.features.catalog.product.repository.ProductRepository;
import vn.demo.nike.shared.util.ProductImageUrlResolverUtil;
import vn.demo.nike.shared.util.StringUtil;

import java.util.Comparator;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.Set;
import java.util.stream.Collectors;

@Slf4j
@Service
@RequiredArgsConstructor
public class AdminProductService {

    private final ProductRepository productRepository;
    private final CategoryRepository categoryRepository;
    private final CartItemRepository cartItemRepository;
    private final ProductVariantRepository productVariantRepository;
    private final ProductValidationService productValidationService;
    private final ProductCleanupService productCleanupService;
    private final ProductBuilderService productBuilderService;
    private final ProductFileMapService productFileMapService;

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
        return mapResponse(savedProduct);
    }

    @Transactional
    public AdminCreatedProductResponse updateProduct(Long productId,
                                                     AdminProductCreateRequest request,
                                                     List<MultipartFile> files,
                                                     List<String> fileClientKeys) {
        Product product = findProduct(productId);
        Map<String, MultipartFile> uploadedFiles = productFileMapService.buildFileMap(files, fileClientKeys);
        Map<Long, ProductImage> existingImages = indexExistingImages(product);
        List<Long> removedVariantIds = collectRemovedVariantIds(product, request);

        productValidationService.validateCreateOrUpdateRequest(request, uploadedFiles, existingImages);

        Category category = findCategory(request.getCategoryId());
        List<String> pathsToDelete = productCleanupService.collectProviderIdsToDelete(product, request, existingImages);

        if (!removedVariantIds.isEmpty()) {
            cartItemRepository.deleteByVariant_IdIn(removedVariantIds);
        }

        productBuilderService.applyProductFields(product, request, category);
        productBuilderService.rebuildColorBlocksKeepingExistingIds(product, request, uploadedFiles, existingImages);

        Product savedProduct = productRepository.save(product);
        productCleanupService.scheduleDeleteAfterCommit(pathsToDelete);
        return mapResponse(savedProduct);
    }

    @Transactional
    public void deleteProduct(Long productId) {
        Product product = findProduct(productId);
        List<String> pathsToDelete = productCleanupService.collectAllProviderIds(product);
        List<Long> variantIds = collectVariantIds(product);

        if (!variantIds.isEmpty()) {
            cartItemRepository.deleteByVariant_IdIn(variantIds);
        }
        productRepository.delete(product);
        productCleanupService.scheduleDeleteAfterCommit(pathsToDelete);
    }

    @Transactional
    public AdminProductFormResponse getProductForm(Long productId) {
        Product product = findProduct(productId);

        List<AdminProductFormResponse.AdminColorFormItem> colors = product.getColors().stream()
                .sorted(Comparator.comparing(color -> defaultOrder(color.getDisplayOrder())))
                .map(color -> new AdminProductFormResponse.AdminColorFormItem(
                        color.getColorName(),
                        color.getHexCode(),
                        color.getDisplayOrder(),
                        color.getImages().stream()
                                .sorted(Comparator.comparing(image -> defaultOrder(image.getOrderIndex())))
                                .map(image -> new AdminProductFormResponse.AdminImageFormItem(
                                        image.getId(),
                                        ProductImageUrlResolverUtil.toPublicUrl(image.getUrl()),
                                        image.getTitle(),
                                        image.getAltText(),
                                        image.getOrderIndex(),
                                        image.getIsMainForColor()
                                ))
                                .toList(),
                        color.getVariants().stream()
                                .sorted(Comparator.comparing(ProductVariant::getSize))
                                .map(variant -> new AdminProductFormResponse.AdminVariantFormItem(
                                        variant.getSku(),
                                        variant.getSize(),
                                        variant.getStock(),
                                        variant.getActive()
                                ))
                                .toList()
                ))
                .toList();

        return new AdminProductFormResponse(
                product.getId(),
                product.getName(),
                product.getDescription(),
                product.getType(),
                product.getCategory().getId(),
                product.getProductStatus(),
                product.getPrice(),
                product.getSalePrice(),
                colors
        );
    }

    @Transactional
    public List<AdminProductCategoryOptionResponse> getCategoryOptions() {
        return categoryRepository.findAll(Sort.by(Sort.Direction.ASC, "name")).stream()
                .map(category -> new AdminProductCategoryOptionResponse(category.getId(), category.getName()))
                .toList();
    }

    @Transactional
    public AdminProductVariantMatrixResponse getVariantMatrix(Long productId) {
        Product product = productRepository.findWithMatrixById(productId)
                .orElseThrow(() -> new ProductNotFoundException(productId));

        String mainImg = null;
        int totalStock = 0;

        List<AdminProductVariantMatrixResponse.ColorwayGroup> colorways = new ArrayList<>();
        for (ProductColor color : product.getColors()) {
            String colorImg = null;
            if (color.getImages() != null && !color.getImages().isEmpty()) {
                for (ProductImage img : color.getImages()) {
                    if (Boolean.TRUE.equals(img.getIsMainForColor())) {
                        colorImg = ProductImageUrlResolverUtil.toPublicUrl(img.getUrl());
                        break;
                    }
                }
                if (colorImg == null) {
                    colorImg = ProductImageUrlResolverUtil.toPublicUrl(color.getImages().get(0).getUrl());
                }
            }
            if (mainImg == null) {
                mainImg = colorImg;
            }

            List<AdminProductVariantMatrixResponse.VariantItem> variantItems = new ArrayList<>();
            if (color.getVariants() != null) {
                for (ProductVariant v : color.getVariants()) {
                    int st = v.getStock() != null ? v.getStock() : 0;
                    totalStock += st;
                    variantItems.add(new AdminProductVariantMatrixResponse.VariantItem(
                            v.getId(),
                            v.getSku(),
                            v.getSize(),
                            st,
                            v.getActive(),
                            v.getVersion()
                    ));
                }
            }
            variantItems.sort(Comparator.comparing(AdminProductVariantMatrixResponse.VariantItem::size));

            colorways.add(new AdminProductVariantMatrixResponse.ColorwayGroup(
                    color.getId(),
                    color.getColorName(),
                    color.getHexCode(),
                    colorImg,
                    variantItems
            ));
        }

        return new AdminProductVariantMatrixResponse(
                product.getId(),
                product.getName(),
                product.getCategory() != null ? product.getCategory().getName() : "Chưa phân loại",
                product.getPrice(),
                product.getSalePrice(),
                product.getProductStatus() != null ? product.getProductStatus().name() : "ACTIVE",
                mainImg,
                totalStock,
                colorways
        );
    }

    @Transactional
    public AdminProductVariantMatrixResponse updateVariantStock(Long productId, AdminStockUpdateRequest request) {
        Product product = productRepository.findWithMatrixById(productId)
                .orElseThrow(() -> new ProductNotFoundException(productId));

        Map<Long, ProductVariant> variantMap = product.getColors().stream()
                .flatMap(c -> c.getVariants().stream())
                .filter(v -> v.getId() != null)
                .collect(Collectors.toMap(ProductVariant::getId, v -> v));

        for (AdminStockUpdateRequest.VariantStockItem item : request.items()) {
            ProductVariant variant = variantMap.get(item.variantId());
            if (variant == null) {
                throw new IllegalArgumentException("Biến thể #" + item.variantId() + " không thuộc về sản phẩm này.");
            }

            if (item.expectedVersion() != null && !item.expectedVersion().equals(variant.getVersion())) {
                throw new org.springframework.orm.ObjectOptimisticLockingFailureException(ProductVariant.class, variant.getId());
            }

            variant.setStock(Math.max(0, item.stock()));
            productVariantRepository.save(variant);
        }

        int newTotalStock = product.getColors().stream()
                .flatMap(c -> c.getVariants().stream())
                .map(ProductVariant::getStock)
                .filter(Objects::nonNull)
                .reduce(0, Integer::sum);

        if (newTotalStock == 0) {
            product.setProductStatus(vn.demo.nike.features.catalog.product.enums.ProductStatus.OUT_OF_STOCK);
        } else if (newTotalStock <= 10) {
            product.setProductStatus(vn.demo.nike.features.catalog.product.enums.ProductStatus.FEW_LEFT);
        } else if (product.getProductStatus() == vn.demo.nike.features.catalog.product.enums.ProductStatus.OUT_OF_STOCK
                || product.getProductStatus() == vn.demo.nike.features.catalog.product.enums.ProductStatus.FEW_LEFT) {
            product.setProductStatus(vn.demo.nike.features.catalog.product.enums.ProductStatus.ACTIVE);
        }

        productRepository.save(product);
        return getVariantMatrix(productId);
    }

    private Map<Long, ProductImage> indexExistingImages(Product product) {
        Map<Long, ProductImage> existingImages = new HashMap<>();
        for (ProductColor color : product.getColors()) {
            for (ProductImage image : color.getImages()) {
                existingImages.put(image.getId(), image);
            }
        }
        return existingImages;
    }

    private List<Long> collectVariantIds(Product product) {
        return product.getColors().stream()
                .flatMap(color -> color.getVariants().stream())
                .map(ProductVariant::getId)
                .filter(Objects::nonNull)
                .collect(Collectors.toList());
    }

    private List<Long> collectRemovedVariantIds(Product product, AdminProductCreateRequest request) {
        Set<String> submittedVariantKeys = request.getColors().stream()
                .flatMap(color -> color.getVariants().stream()
                        .map(variant -> variantKey(color, variant)))
                .collect(Collectors.toSet());

        return product.getColors().stream()
                .flatMap(color -> color.getVariants().stream()
                        .filter(variant -> !submittedVariantKeys.contains(variantKey(color, variant)))
                        .map(ProductVariant::getId))
                .filter(Objects::nonNull)
                .toList();
    }

    private String variantKey(AdminProductColorRequest color, AdminProductVariantRequest variant) {
        return StringUtil.normalize(color.getColorName()) + "|" + StringUtil.normalize(variant.getSize());
    }

    private String variantKey(ProductColor color, ProductVariant variant) {
        return StringUtil.normalize(color.getColorName()) + "|" + StringUtil.normalize(variant.getSize());
    }

    private Product findProduct(Long productId) {
        return productRepository.findDetailById(productId)
                .orElseThrow(() -> new ProductNotFoundException(productId));
    }

    private Category findCategory(Long categoryId) {
        return categoryRepository.findById(categoryId)
                .orElseThrow(() -> new CategoryNotFoundException(categoryId));
    }

    private AdminCreatedProductResponse mapResponse(Product savedProduct) {
        return new AdminCreatedProductResponse(
                savedProduct.getId(),
                savedProduct.getName(),
                savedProduct.getCategory().getName(),
                savedProduct.getProductStatus()
        );
    }

    private Integer defaultOrder(Integer value) {
        return value == null ? Integer.MAX_VALUE : value;
    }
}
