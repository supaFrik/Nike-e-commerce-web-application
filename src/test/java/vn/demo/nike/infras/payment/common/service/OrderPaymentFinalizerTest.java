package vn.demo.nike.infras.payment.common.service;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InOrder;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import vn.demo.nike.features.catalog.cart.repository.CartItemRepository;
import vn.demo.nike.features.catalog.product.service.ProductInventoryService;
import vn.demo.nike.features.order.entity.Order;
import vn.demo.nike.features.order.entity.OrderItem;
import vn.demo.nike.features.order.enums.OrderStatus;
import vn.demo.nike.features.user.entity.User;

import java.util.List;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class OrderPaymentFinalizerTest {

    @Mock
    private ProductInventoryService productInventoryService;

    @Mock
    private CartItemRepository cartItemRepository;

    private OrderPaymentFinalizer finalizer;

    @BeforeEach
    void setUp() {
        finalizer = new OrderPaymentFinalizer(productInventoryService, cartItemRepository);
    }

    @Test
    void finalizePaidOrder_deductsStockClearsDistinctCartVariantsAndMarksProcessing() {
        User user = new User();
        user.setId(42L);

        OrderItem item1 = new OrderItem();
        item1.setVariantId(101L);
        item1.setQuantity(2);

        OrderItem item2 = new OrderItem();
        item2.setVariantId(101L);
        item2.setQuantity(1);

        OrderItem item3 = new OrderItem();
        item3.setVariantId(202L);
        item3.setQuantity(3);

        Order order = new Order();
        order.setId(99L);
        order.setUser(user);
        order.setOrderStatus(OrderStatus.PENDING_PAYMENT);
        order.setItems(List.of(item1, item2, item3));

        finalizer.finalizePaidOrder(order);

        InOrder inOrder = inOrder(productInventoryService, cartItemRepository);
        inOrder.verify(productInventoryService).deductVariantStockForOrder(101L, 2, 99L, OrderStatus.PENDING_PAYMENT);
        inOrder.verify(productInventoryService).deductVariantStockForOrder(101L, 1, 99L, OrderStatus.PENDING_PAYMENT);
        inOrder.verify(productInventoryService).deductVariantStockForOrder(202L, 3, 99L, OrderStatus.PENDING_PAYMENT);
        inOrder.verify(cartItemRepository).deleteByUser_IdAndVariant_IdIn(42L, List.of(101L, 202L));

        assertEquals(OrderStatus.PROCESSING, order.getOrderStatus());
        assertNotNull(order.getStatusUpdatedAt());
    }

    @Test
    void finalizePaidOrder_skipsCartDeletionWhenItemsHaveNoVariantIds() {
        User user = new User();
        user.setId(7L);

        OrderItem itemWithoutVariant = new OrderItem();
        itemWithoutVariant.setVariantId(null);
        itemWithoutVariant.setQuantity(1);

        Order order = new Order();
        order.setId(15L);
        order.setUser(user);
        order.setOrderStatus(OrderStatus.PENDING_PAYMENT);
        order.setItems(List.of(itemWithoutVariant));

        finalizer.finalizePaidOrder(order);

        verify(productInventoryService).deductVariantStockForOrder(null, 1, 15L, OrderStatus.PENDING_PAYMENT);
        verifyNoInteractions(cartItemRepository);
        assertEquals(OrderStatus.PROCESSING, order.getOrderStatus());
    }

    @Test
    void finalizePaidOrder_handlesEmptyItemsListSafely() {
        User user = new User();
        user.setId(8L);

        Order order = new Order();
        order.setId(20L);
        order.setUser(user);
        order.setOrderStatus(OrderStatus.PENDING_PAYMENT);
        order.setItems(List.of());

        finalizer.finalizePaidOrder(order);

        verifyNoInteractions(productInventoryService, cartItemRepository);
        assertEquals(OrderStatus.PROCESSING, order.getOrderStatus());
        assertNotNull(order.getStatusUpdatedAt());
    }

    @Test
    void finalizePaidOrder_rejectsNullOrder() {
        assertThrows(IllegalArgumentException.class, () -> finalizer.finalizePaidOrder(null));
        verifyNoInteractions(productInventoryService, cartItemRepository);
    }
}
