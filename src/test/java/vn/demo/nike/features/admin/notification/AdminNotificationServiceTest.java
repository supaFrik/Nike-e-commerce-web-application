package vn.demo.nike.features.admin.notification;

import org.junit.jupiter.api.Test;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.Pageable;
import vn.demo.nike.features.admin.notification.dto.AdminNotificationResponse;
import vn.demo.nike.features.admin.notification.entity.AdminNotification;
import vn.demo.nike.features.admin.notification.repository.AdminNotificationRepository;
import vn.demo.nike.features.admin.notification.service.AdminNotificationService;
import vn.demo.nike.features.ai.hitl.AiHitlTicketRepository;
import vn.demo.nike.features.ai.hitl.HitlStatus;
import vn.demo.nike.features.catalog.product.repository.ProductRepository;
import vn.demo.nike.features.order.entity.Order;
import vn.demo.nike.features.order.enums.OrderStatus;
import vn.demo.nike.features.order.repository.OrderRepository;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;

class AdminNotificationServiceTest {

    @Test
    void syncsOrderSignalsAndSupportsMarkRead() {
        AdminNotificationRepository notifRepo = mock(AdminNotificationRepository.class);
        OrderRepository orderRepo = mock(OrderRepository.class);
        ProductRepository productRepo = mock(ProductRepository.class);
        AiHitlTicketRepository hitlRepo = mock(AiHitlTicketRepository.class);

        Order order = new Order();
        order.setId(11L);
        order.setOrderStatus(OrderStatus.PENDING_PAYMENT);
        order.setShippingRecipientName("Nguyễn Văn A");
        order.setTotal(new BigDecimal("10315400"));

        when(orderRepo.findAll(any(Pageable.class))).thenReturn(new PageImpl<>(List.of(order)));
        when(productRepo.findAll(any(Pageable.class))).thenReturn(new PageImpl<>(List.of()));
        when(hitlRepo.findByStatusOrderByCreateDateDesc(HitlStatus.PENDING_APPROVAL)).thenReturn(List.of());
        when(notifRepo.existsBySourceKey("ORDER:11:PENDING_PAYMENT")).thenReturn(false);

        AdminNotification saved = AdminNotification.builder()
                .id(1L)
                .category("ORDER")
                .severity("WARN")
                .title("Đơn hàng #NK-000011 · Chờ thanh toán")
                .message("Nguyễn Văn A · Tổng 10.315.400 ₫")
                .targetUrl("/admin/order/11")
                .sourceKey("ORDER:11:PENDING_PAYMENT")
                .read(false)
                .createdAt(LocalDateTime.now())
                .build();

        when(notifRepo.findAllByOrderByReadAscCreatedAtDesc(any(Pageable.class))).thenReturn(List.of(saved));
        when(notifRepo.countByReadFalse()).thenReturn(1L);
        when(notifRepo.findById(1L)).thenReturn(Optional.of(saved));

        AdminNotificationService service = new AdminNotificationService(notifRepo, orderRepo, productRepo, hitlRepo);

        AdminNotificationResponse.FeedPayload feed = service.getFeed("ALL", 20);
        assertEquals(1L, feed.unreadCount());
        assertEquals(1, feed.items().size());
        assertEquals("/admin/order/11", feed.items().get(0).targetUrl());
        verify(notifRepo).save(any(AdminNotification.class));

        AdminNotificationResponse marked = service.markAsRead(1L);
        assertTrue(marked.read());

        assertEquals(0L, service.markAllAsRead());
        verify(notifRepo).markAllAsRead(any(LocalDateTime.class));
    }
}
