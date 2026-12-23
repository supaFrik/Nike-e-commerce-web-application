package vn.demo.nike.features.ai.mcp;

import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Component;
import org.springframework.web.server.ResponseStatusException;
import vn.demo.nike.features.ai.mcp.dto.AiToolDtos.CheckStockRequest;
import vn.demo.nike.features.ai.mcp.dto.AiToolDtos.CouponValidationDto;
import vn.demo.nike.features.ai.mcp.dto.AiToolDtos.ProductDetailDto;
import vn.demo.nike.features.ai.mcp.dto.AiToolDtos.ProductSummaryDto;
import vn.demo.nike.features.ai.mcp.dto.AiToolDtos.SearchProductsRequest;
import vn.demo.nike.features.ai.mcp.dto.AiToolDtos.ValidateCouponRequest;
import vn.demo.nike.features.ai.mcp.dto.AiToolDtos.VariantStockDto;
import vn.demo.nike.features.catalog.product.entity.Product;
import vn.demo.nike.features.catalog.product.entity.ProductColor;
import vn.demo.nike.features.catalog.product.entity.ProductVariant;
import vn.demo.nike.features.catalog.product.enums.ProductStatus;
import vn.demo.nike.features.catalog.product.repository.ProductRepository;
import vn.demo.nike.features.coupon.entity.Coupon;
import vn.demo.nike.features.coupon.repository.CouponRepository;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import java.util.Locale;

@Component
@RequiredArgsConstructor
public class AiMcpCatalogToolHandler {

    private final ProductRepository productRepository;
    private final CouponRepository couponRepository;

    public List<ProductSummaryDto> searchProducts(SearchProductsRequest req) {
        int limit = req.limit() != null ? req.limit() : 8;
        String q = req.query() != null ? req.query().trim().toLowerCase(Locale.ROOT) : "";
        String cat = req.category() != null ? req.category().trim().toLowerCase(Locale.ROOT) : "";

        return productRepository.findAll().stream()
                .filter(p -> p.getProductStatus() != ProductStatus.OUT_OF_STOCK)
                .filter(p -> q.isEmpty()
                        || (p.getName() != null && p.getName().toLowerCase(Locale.ROOT).contains(q))
                        || (p.getType() != null && p.getType().toLowerCase(Locale.ROOT).contains(q)))
                .filter(p -> matchesCategoryFilter(p, cat))
                .filter(p -> matchesSizeFilter(p, req.size()))
                .filter(p -> req.maxPrice() == null || effectivePrice(p).compareTo(req.maxPrice()) <= 0)
                .sorted(Comparator.comparingInt(p -> categoryMatchRank(p, cat)))
                .limit(limit)
                .map(p -> new ProductSummaryDto(
                        p.getId(),
                        p.getName(),
                        p.getCategory() != null ? p.getCategory().getName() : "Uncategorized",
                        p.getType(),
                        p.getPrice(),
                        p.getSalePrice(),
                        p.getProductStatus().name(),
                        p.getColors() != null ? p.getColors().size() : 0,
                        resolvePrimaryImageUrl(p)
                ))
                .toList();
    }

    public ProductDetailDto getProductDetail(Long productId) {
        Product product = productRepository.findWithMatrixById(productId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Product not found"));
        return toProductDetail(product, null, null);
    }

    public ProductDetailDto checkVariantStock(CheckStockRequest req) {
        Product product = productRepository.findWithMatrixById(req.productId())
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Product not found"));
        return toProductDetail(product, req.colorName(), req.size());
    }

    public CouponValidationDto validateCoupon(ValidateCouponRequest req) {
        Coupon coupon = couponRepository.findByCodeIgnoreCase(req.code().trim()).orElse(null);
        if (coupon == null) {
            return new CouponValidationDto(false, req.code(), "Coupon not found", null, null, null, null);
        }
        LocalDateTime now = LocalDateTime.now();
        if (!Boolean.TRUE.equals(coupon.getActive())) {
            return invalidCoupon(coupon, "Coupon is inactive");
        }
        if (now.isBefore(coupon.getStartDate()) || now.isAfter(coupon.getEndDate())) {
            return invalidCoupon(coupon, "Coupon is expired or not yet active");
        }
        if (coupon.getUsageLimit() != null && coupon.getUsageCount() != null
                && coupon.getUsageCount() >= coupon.getUsageLimit()) {
            return invalidCoupon(coupon, "Coupon usage limit reached");
        }
        if (req.orderSubtotal() != null && coupon.getMinimumOrderAmount() != null
                && req.orderSubtotal().compareTo(coupon.getMinimumOrderAmount()) < 0) {
            return invalidCoupon(coupon, "Order subtotal below minimum order amount");
        }
        return new CouponValidationDto(
                true,
                coupon.getCode(),
                "Valid",
                coupon.getDiscountType().name(),
                coupon.getDiscountValue(),
                coupon.getMinimumOrderAmount(),
                coupon.getMaximumDiscount()
        );
    }

    public static int computeTotalStock(Product product) {
        if (product == null || product.getColors() == null) {
            return 0;
        }
        int totalStock = 0;
        for (ProductColor color : product.getColors()) {
            if (color.getVariants() != null) {
                for (ProductVariant variant : color.getVariants()) {
                    if (variant.getStock() != null) {
                        totalStock += variant.getStock();
                    }
                }
            }
        }
        return totalStock;
    }

    private boolean matchesCategoryFilter(Product p, String cat) {
        if (cat.isEmpty()) return true;
        String pCat = normalizedCategoryName(p);
        if (cat.equals("nam") || cat.equals("men") || cat.equals("male")) {
            return pCat.contains("nam") || pCat.contains("men") || pCat.contains("unisex");
        }
        if (cat.equals("nữ") || cat.equals("nu") || cat.equals("women") || cat.equals("female")) {
            return pCat.contains("nữ") || pCat.contains("women") || pCat.contains("unisex");
        }
        if (cat.equals("trẻ em") || cat.equals("tre em") || cat.contains("kid")) {
            return pCat.contains("trẻ em") || pCat.contains("kid");
        }
        return pCat.contains(cat);
    }

    private boolean matchesSizeFilter(Product product, String sizeFilter) {
        if (sizeFilter == null || sizeFilter.isBlank()) return true;
        String requested = normalizeSize(sizeFilter);
        if (product.getColors() == null) return false;
        return product.getColors().stream()
                .filter(color -> color.getVariants() != null)
                .flatMap(color -> color.getVariants().stream())
                .anyMatch(v -> Boolean.TRUE.equals(v.getActive())
                        && v.getStock() != null && v.getStock() > 0
                        && normalizeSize(v.getSize()).equals(requested));
    }

    private String normalizeSize(String size) {
        if (size == null) return "";
        String normalized = size.trim().toLowerCase(Locale.ROOT);
        return normalized.startsWith("eu ") ? normalized.substring(3).trim() : normalized;
    }

    private int categoryMatchRank(Product p, String cat) {
        if (cat.isEmpty()) return 0;
        String pCat = normalizedCategoryName(p);
        if ((cat.equals("nam") || cat.equals("men")) && (pCat.contains("nam") || pCat.contains("men"))) return 0;
        if ((cat.equals("nữ") || cat.equals("nu") || cat.equals("women")) && (pCat.contains("nữ") || pCat.contains("women"))) return 0;
        if (pCat.contains(cat)) return 0;
        return 1; // Unisex fallback ranked after exact gender match
    }

    private String normalizedCategoryName(Product p) {
        return (p.getCategory() != null && p.getCategory().getName() != null)
                ? p.getCategory().getName().trim().toLowerCase(Locale.ROOT)
                : "";
    }

    private String resolvePrimaryImageUrl(Product p) {
        if (p.getColors() == null || p.getColors().isEmpty()) return null;
        for (ProductColor color : p.getColors()) {
            if (color.getImages() == null || color.getImages().isEmpty()) continue;
            for (var img : color.getImages()) {
                if (Boolean.TRUE.equals(img.getIsMainForColor()) && img.getUrl() != null && !img.getUrl().isBlank()) {
                    return img.getUrl();
                }
            }
            for (var img : color.getImages()) {
                if (img.getUrl() != null && !img.getUrl().isBlank()) {
                    return img.getUrl();
                }
            }
        }
        return null;
    }

    private BigDecimal effectivePrice(Product p) {
        return (p.getSalePrice() != null && p.getSalePrice().compareTo(BigDecimal.ZERO) > 0)
                ? p.getSalePrice()
                : p.getPrice();
    }

    private ProductDetailDto toProductDetail(Product product, String colorFilter, String sizeFilter) {
        String cf = colorFilter != null ? colorFilter.trim().toLowerCase(Locale.ROOT) : "";
        String sf = sizeFilter != null ? sizeFilter.trim().toLowerCase(Locale.ROOT) : "";
        List<VariantStockDto> variants = new ArrayList<>();
        if (product.getColors() != null) {
            for (ProductColor color : product.getColors()) {
                if (!cf.isEmpty() && (color.getColorName() == null
                        || !color.getColorName().toLowerCase(Locale.ROOT).contains(cf))) {
                    continue;
                }
                if (color.getVariants() != null) {
                    for (ProductVariant v : color.getVariants()) {
                        if (!Boolean.TRUE.equals(v.getActive())) {
                            continue;
                        }
                        if (!sf.isEmpty() && !normalizeSize(v.getSize()).equals(normalizeSize(sf))) {
                            continue;
                        }
                        variants.add(new VariantStockDto(
                                v.getId(),
                                v.getSku(),
                                color.getColorName(),
                                v.getSize(),
                                v.getStock() != null ? v.getStock() : 0,
                                Boolean.TRUE.equals(v.getActive())
                        ));
                    }
                }
            }
        }
        return new ProductDetailDto(
                product.getId(),
                product.getName(),
                product.getDescription(),
                product.getCategory() != null ? product.getCategory().getName() : "Uncategorized",
                product.getType(),
                product.getPrice(),
                product.getSalePrice(),
                product.getProductStatus().name(),
                variants
        );
    }

    private CouponValidationDto invalidCoupon(Coupon coupon, String reason) {
        return new CouponValidationDto(
                false,
                coupon.getCode(),
                reason,
                coupon.getDiscountType().name(),
                coupon.getDiscountValue(),
                coupon.getMinimumOrderAmount(),
                coupon.getMaximumDiscount()
        );
    }
}
