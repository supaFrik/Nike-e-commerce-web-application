package vn.demo.nike.features.checkout.service;

import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.demo.nike.features.catalog.product.entity.Product;
import vn.demo.nike.features.catalog.product.repository.ProductRepository;
import vn.demo.nike.features.catalog.product.service.ProductImageSelector;
import vn.demo.nike.features.catalog.cart.dto.response.CartItemViewResponse;
import vn.demo.nike.features.catalog.cart.dto.response.CartSummaryResponse;
import vn.demo.nike.features.catalog.cart.service.CartService;
import vn.demo.nike.features.order.entity.Order;
import vn.demo.nike.features.order.entity.OrderItem;
import vn.demo.nike.features.order.enums.OrderStatus;
import vn.demo.nike.features.order.enums.ShippingMethod;
import vn.demo.nike.features.checkout.dto.response.CheckoutPageResponse;
import vn.demo.nike.features.order.repository.OrderRepository;

import java.math.BigDecimal;
import java.util.List;
import java.util.Optional;

@Service
@RequiredArgsConstructor
public class CheckoutPageViewService {
    private final CartService cartService;
    private final OrderRepository orderRepository;
    private final ProductRepository productRepository;

    @Transactional
    public CheckoutPageResponse buildCheckoutPage(Long userId, Long orderId) {
        CartSummaryResponse cart = cartService.getCurrentCart();
        Optional<Order> order = resolveCheckoutOrder(userId, orderId);

        boolean resumableOrder = order.isPresent() && isUnpaidResumable(order.get());
        if (resumableOrder) {
            cart = buildSummaryFromOrder(order.get());
        }

        Order checkoutOrder = order.orElse(null);
        return new CheckoutPageResponse(
                cart,
                checkoutOrder,
                resumableOrder ? checkoutOrder.getShippingMethod() : ShippingMethod.STANDARD,
                cart.getItemCount() > 0,
                resumableOrder
        );
    }

    public boolean isUnpaidResumable(Order order) {
        if (order == null || order.getOrderStatus() == null) {
            return false;
        }
        return order.getOrderStatus() == OrderStatus.PENDING_PAYMENT
                || order.getOrderStatus() == OrderStatus.PAYMENT_FAILED;
    }

    private Optional<Order> resolveCheckoutOrder(Long userId, Long orderId) {
        if (orderId == null) {
            return Optional.empty();
        }
        return orderRepository.findByIdAndUser_Id(orderId, userId);
    }

    private CartSummaryResponse buildSummaryFromOrder(Order order) {
        List<CartItemViewResponse> items = order.getItems().stream()
                .map(this::toCartItemView)
                .toList();

        int itemCount = items.stream()
                .map(CartItemViewResponse::getQuantity)
                .filter(quantity -> quantity != null)
                .mapToInt(Integer::intValue)
                .sum();

        BigDecimal subtotal = defaultAmount(order.getSubtotal());
        BigDecimal discount = defaultAmount(order.getDiscount());
        BigDecimal total = defaultAmount(order.getTotal()).subtract(defaultAmount(order.getShippingCost()));

        return new CartSummaryResponse(items, itemCount, subtotal, discount, total);
    }

    private CartItemViewResponse toCartItemView(OrderItem item) {
        Product product = productRepository.findById(item.getProductId()).orElse(null);

        return new CartItemViewResponse(
                null,
                item.getProductId(),
                item.getProductName(),
                product != null && product.getCategory() != null ? product.getCategory().getName() : null,
                ProductImageSelector.resolveProductImageForColorName(product, item.getColor()),
                item.getColor(),
                item.getSize(),
                item.getUnitPrice(),
                item.getQuantity(),
                item.getLineTotal(),
                null,
                true,
                product != null && product.getProductStatus() != null ? product.getProductStatus().name() : null
        );
    }

    private BigDecimal defaultAmount(BigDecimal value) {
        return value == null ? BigDecimal.ZERO : value;
    }
}
