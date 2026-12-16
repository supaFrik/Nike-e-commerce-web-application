package vn.demo.nike.infras.payment.common.service;

import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import vn.demo.nike.features.catalog.cart.repository.CartItemRepository;
import vn.demo.nike.features.catalog.product.service.ProductInventoryService;
import vn.demo.nike.features.order.entity.Order;
import vn.demo.nike.features.order.entity.OrderItem;
import vn.demo.nike.features.order.enums.OrderStatus;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Objects;

/**
 * Shared post-payment order finalizer used by online payment gateways (VNPay, SePay)
 * to deduct variant inventory, clear purchased cart items, and transition the order to PROCESSING.
 */
@Service
@RequiredArgsConstructor
public class OrderPaymentFinalizer {

    private final ProductInventoryService productInventoryService;
    private final CartItemRepository cartItemRepository;

    public void finalizePaidOrder(Order order) {
        if (order == null) {
            throw new IllegalArgumentException("Order must not be null");
        }

        deductStock(order);
        clearPurchasedCartItems(order);

        order.setOrderStatus(OrderStatus.PROCESSING);
        order.setStatusUpdatedAt(LocalDateTime.now());
    }

    private void deductStock(Order order) {
        List<OrderItem> items = order.getItems();
        if (items == null || items.isEmpty()) {
            return;
        }
        for (OrderItem item : items) {
            productInventoryService.deductVariantStockForOrder(
                    item.getVariantId(),
                    item.getQuantity(),
                    order.getId(),
                    order.getOrderStatus()
            );
        }
    }

    private void clearPurchasedCartItems(Order order) {
        if (order.getUser() == null || order.getUser().getId() == null) {
            return;
        }
        List<OrderItem> items = order.getItems();
        if (items == null || items.isEmpty()) {
            return;
        }

        Long userId = order.getUser().getId();
        List<Long> variantIds = items.stream()
                .map(OrderItem::getVariantId)
                .filter(Objects::nonNull)
                .distinct()
                .toList();

        if (!variantIds.isEmpty()) {
            cartItemRepository.deleteByUser_IdAndVariant_IdIn(userId, variantIds);
        }
    }
}
