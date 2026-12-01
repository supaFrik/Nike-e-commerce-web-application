package vn.demo.nike.features.catalog.cart.service;

import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.demo.nike.features.catalog.cart.exception.*;
import vn.demo.nike.features.catalog.product.entity.Product;
import vn.demo.nike.features.catalog.product.entity.ProductColor;
import vn.demo.nike.features.catalog.product.entity.ProductImage;
import vn.demo.nike.features.catalog.product.entity.ProductVariant;
import vn.demo.nike.features.catalog.product.enums.ProductStatus;
import vn.demo.nike.features.catalog.product.exception.InvalidProductStatusException;
import vn.demo.nike.features.catalog.product.repository.ProductVariantRepository;
import vn.demo.nike.features.user.entity.User;
import vn.demo.nike.features.user.repository.UserRepository;
import vn.demo.nike.features.user.request.CurrentUserProvider;
import vn.demo.nike.features.catalog.cart.entity.CartItem;
import vn.demo.nike.features.catalog.cart.repository.CartItemRepository;
import vn.demo.nike.features.catalog.cart.dto.request.AddToCartRequest;
import vn.demo.nike.features.catalog.cart.dto.request.UpdateCartItemQuantityRequest;
import vn.demo.nike.features.catalog.cart.dto.response.AddToCartResponse;
import vn.demo.nike.features.catalog.cart.dto.response.CartCountResponse;
import vn.demo.nike.features.catalog.cart.dto.response.CartItemViewResponse;
import vn.demo.nike.features.catalog.cart.dto.response.CartSummaryResponse;
import vn.demo.nike.shared.util.ProductImageUrlResolverUtil;

import java.math.BigDecimal;
import java.util.Comparator;
import java.util.List;

@Service
@RequiredArgsConstructor
public class CartService {
    private final CartItemRepository cartItemRepository;
    private final ProductVariantRepository productVariantRepository;
    private final CurrentUserProvider currentUserProvider;
    private final UserRepository userRepository;

    @Transactional
    public AddToCartResponse addToCart(AddToCartRequest request) {
        validateAddToCartRequest(request);

        Long userId = requireCurrentUserId();
        User user = getCurrentUser(userId);
        ProductVariant variant = getVariantOrThrow(request.getVariantId());

        ensureVariantCanBePurchased(variant);

        CartItem cartItem = cartItemRepository.findByUser_IdAndVariant_Id(userId, request.getVariantId()).orElse(null);

        if (cartItem != null) {
            int newQty = request.getQuantity() + cartItem.getQuantity();
            ensureRequestedQuantityWithinStock(newQty, variant);
            cartItem.setQuantity(newQty);
        } else {
            ensureRequestedQuantityWithinStock(request.getQuantity(), variant);
            cartItem = new CartItem(user, variant, request.getQuantity());
        }

        cartItemRepository.save(cartItem);

        int itemCount = cartItemRepository.sumQuantityByUser_Id(userId);

        return new AddToCartResponse(
                true,
                "Added to cart successfully",
                itemCount
        );
    }

    @Transactional
    public CartSummaryResponse getCurrentCart() {
        Long userId = requireCurrentUserId();
        User user = getCurrentUser(userId);
        return buildCartSummary(user);
    }

    @Transactional
    public CartSummaryResponse updateCartItemQuantity(Long cartItemId, UpdateCartItemQuantityRequest request) {
        if(request == null || request.getQuantity() == null || request.getQuantity() <= 0) {
            throw new InvalidCartQuantityException();
        }

        Long currentUserId = requireCurrentUserId();
        User user = getCurrentUser(currentUserId);
        CartItem cartItem = cartItemRepository.findByIdAndUser_Id(cartItemId, currentUserId)
                .orElseThrow(() -> new CartItemNotFoundException(cartItemId));

        ProductVariant variant = cartItem.getVariant();
        ensureVariantCanBePurchased(variant);
        ensureRequestedQuantityWithinStock(request.getQuantity(), variant);
        cartItem.setQuantity(request.getQuantity());
        cartItemRepository.save(cartItem);
        return buildCartSummary(user);
    }

    @Transactional
    public CartSummaryResponse removeCartItem(Long cartItemId) {
        Long userId = requireCurrentUserId();
        User user = getCurrentUser(userId);
        CartItem cartItem = cartItemRepository.findByIdAndUser_Id(cartItemId, userId).orElseThrow(() -> new CartItemNotFoundException(cartItemId));
        cartItemRepository.delete(cartItem);
        return buildCartSummary(user);
    }

    @Transactional(readOnly = true)
    public CartCountResponse getCartCount() {
        int itemCount =  cartItemRepository.sumQuantityByUser_Id(requireCurrentUserId());
        return new CartCountResponse(
                itemCount
        );
    }

    private void validateAddToCartRequest(AddToCartRequest request) {
        if (request == null || request.getVariantId() == null || request.getQuantity() == null || request.getQuantity() <= 0) {
            throw new InvalidCartQuantityException();
        }
    }


    private Long requireCurrentUserId() {
        Long userId = currentUserProvider.getCurrentUserId();
        if (userId == null) {
            throw new UnauthenticatedUserException();
        }
        return userId;
    }

    private User getCurrentUser(Long userId) {
        return userRepository.findById(userId)
                .orElseThrow(UnauthenticatedUserException::new);
    }

    private ProductVariant getVariantOrThrow(Long variantId) {
        return productVariantRepository.findById(variantId)
                .orElseThrow(() -> new VariantNotFoundException(variantId));
    }

    private void ensureVariantCanBePurchased(ProductVariant variant) {
        if (!Boolean.TRUE.equals(variant.getActive())) {
            throw new InactiveVariantException(variant.getId());
        }
        Product product = variant.getColor() != null ? variant.getColor().getProduct() : null;
        ProductStatus status = product != null ? product.getProductStatus() : null;
        if (status != null && !status.isPurchasable()) {
            throw new InvalidProductStatusException("Product is not available for purchase: " + status.getDisplayName());
        }
        if (variant.getStock() == null || variant.getStock() <= 0) {
            throw new InsufficientStockException("Phiên bản sản phẩm đã hết hàng");
        }
        if (product != null) {
            if (product.getProductStatus() == ProductStatus.OUT_OF_STOCK) {
                throw new InsufficientStockException("Sản phẩm '" + product.getName() + "' hiện đã hết hàng.");
            }
            if (product.getProductStatus() == ProductStatus.DISCONTINUED) {
                throw new InactiveVariantException("Sản phẩm '" + product.getName() + "' đã ngừng mở bán.");
            }
            if (product.getProductStatus() == ProductStatus.DRAFT) {
                throw new InactiveVariantException("Sản phẩm '" + product.getName() + "' chưa mở bán.");
            }
        }
    }

    private void ensureRequestedQuantityWithinStock(Integer quantity, ProductVariant variant) {
        if (quantity == null || quantity <= 0) {
            throw new InvalidCartQuantityException();
        }
        if (variant.getStock() == null || quantity > variant.getStock()) {
            throw new InsufficientStockException("Requested quantity exceeds available stock");
        }
    }

    private boolean isProductUnpurchasable(CartItem item) {
        ProductVariant variant = item.getVariant();
        Product product = variant != null && variant.getColor() != null ? variant.getColor().getProduct() : null;
        ProductStatus status = product != null ? product.getProductStatus() : null;
        return status != null && !status.isPurchasable();
    }

    private CartSummaryResponse buildCartSummary(User user) {
        List<CartItem> rawItems = cartItemRepository.findByUser_Id(user.getId());
        List<CartItem> unpurchasable = rawItems.stream()
                .filter(this::isProductUnpurchasable)
                .toList();
        if (!unpurchasable.isEmpty()) {
            cartItemRepository.deleteAll(unpurchasable);
            rawItems = rawItems.stream()
                    .filter(item -> !isProductUnpurchasable(item))
                    .toList();
        }

        List<CartItemViewResponse> items = rawItems.stream()
                .map(this::mapCartItem)
                .toList();

        int itemsCount = items.stream()
                .map(CartItemViewResponse::getQuantity)
                .filter(quantity -> quantity != null)
                .mapToInt(Integer::intValue)
                .sum();
        BigDecimal subTotal = calculateSubtotal(items);
        BigDecimal discount = BigDecimal.ZERO;
        BigDecimal total = subTotal.subtract(discount);

        return new CartSummaryResponse(
                items, itemsCount, subTotal, discount, total
        );
    }

    private CartItemViewResponse mapCartItem(CartItem cartItem) {
        ProductVariant variant = cartItem.getVariant();
        ProductColor color = variant.getColor();
        Product product = color.getProduct();

        BigDecimal unitPrice = resolveUnitPrice(cartItem);
        BigDecimal lineTotal = unitPrice.multiply(BigDecimal.valueOf(cartItem.getQuantity()));
        String categoryName = product.getCategory().getName() != null ? product.getCategory().getName() : null;
        return new CartItemViewResponse(
                cartItem.getId(),
                product.getId(),
                product.getName(),
                categoryName,
                resolveCartImage(cartItem),
                color.getColorName(),
                variant.getSize(),
                unitPrice,
                cartItem.getQuantity(),
                lineTotal,
                variant.getStock(),
                variant.getActive()
        );
    }

    private String resolveCartImage(CartItem cartItem) {
        ProductColor color = cartItem.getVariant().getColor();
        List<ProductImage> images = color.getImages();

        if(images == null || images.isEmpty()) {
            return null;
        }

        return images.stream()
                .sorted(Comparator.comparing(
                        ProductImage::getOrderIndex,
                        Comparator.nullsLast(Comparator.naturalOrder())
                ))
                .filter(image -> Boolean.TRUE.equals(image.getIsMainForColor()))
                .map(ProductImage::getUrl)
                .map(ProductImageUrlResolverUtil::toPublicUrl)
                .findFirst()
                .orElseGet(() -> images.stream()
                        .sorted(Comparator.comparing(
                                ProductImage::getOrderIndex,
                                Comparator.nullsLast(Integer::compareTo)
                        ))
                        .map(ProductImage::getUrl)
                        .map(ProductImageUrlResolverUtil::toPublicUrl)
                        .findFirst()
                        .orElse(null));
    }

    private BigDecimal resolveUnitPrice(CartItem cartItem) {
        Product product = cartItem.getVariant().getColor().getProduct();
        if(product.getSalePrice() != null) {
            return product.getSalePrice();
        }
        return product.getPrice();
    }

    private BigDecimal calculateSubtotal(List<CartItemViewResponse> items) {
        return items.stream()
                .map(CartItemViewResponse::getLineTotal)
                .reduce(BigDecimal.ZERO, BigDecimal::add);
    }
}
