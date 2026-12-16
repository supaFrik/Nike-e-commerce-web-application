package vn.demo.nike.features.ai.hitl;

import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.Test;
import org.mockito.ArgumentCaptor;
import org.springframework.http.HttpStatus;
import org.springframework.web.server.ResponseStatusException;
import vn.demo.nike.features.catalog.product.entity.ProductVariant;
import vn.demo.nike.features.catalog.product.repository.ProductVariantRepository;
import vn.demo.nike.features.order.entity.Order;
import vn.demo.nike.features.order.entity.OrderItem;
import vn.demo.nike.features.order.enums.OrderStatus;
import vn.demo.nike.features.order.repository.OrderRepository;

import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;

class AiHitlComponentsTest {

    @Test
    void auditLogRecorderTruncatesDetailsBeyond1000Chars() {
        AiAuditLogRepository repo = mock(AiAuditLogRepository.class);
        AiAuditLogRecorder recorder = new AiAuditLogRecorder(repo);

        String longDetails = "x".repeat(1200);
        recorder.record(10L, "ROLE_ADMIN", "cancel_order", "EXECUTED", "order:5", longDetails);

        ArgumentCaptor<AiAuditLog> captor = ArgumentCaptor.forClass(AiAuditLog.class);
        verify(repo).save(captor.capture());
        assertEquals(1000, captor.getValue().getDetails().length());
        assertEquals("order:5", captor.getValue().getTargetResource());
    }

    @Test
    void actionExecutorRestoresStockAndGuardsNegativeStockAdjustment() {
        OrderRepository orderRepo = mock(OrderRepository.class);
        ProductVariantRepository variantRepo = mock(ProductVariantRepository.class);
        AiHitlActionExecutor executor = new AiHitlActionExecutor(orderRepo, variantRepo, new ObjectMapper());

        ProductVariant variant = ProductVariant.builder().sku("AF1-42").stock(2).build();
        variant.setId(55L);
        when(variantRepo.findById(55L)).thenReturn(Optional.of(variant));

        Order order = Order.builder()
                .orderStatus(OrderStatus.PROCESSING)
                .items(List.of(OrderItem.builder().variantId(55L).quantity(3).build()))
                .build();
        order.setId(100L);
        when(orderRepo.findWithDetailsById(100L)).thenReturn(Optional.of(order));

        AiHitlTicket cancelTicket = AiHitlTicket.builder()
                .actionType(HitlActionType.CANCEL_ORDER)
                .status(HitlStatus.PENDING_APPROVAL)
                .targetOrderId(100L)
                .build();

        HitlStatus cancelStatus = executor.executeApprovedAction(cancelTicket);
        assertEquals(HitlStatus.EXECUTED, cancelStatus);
        assertEquals(OrderStatus.CANCELLED, order.getOrderStatus());
        assertEquals(5, variant.getStock());

        ResponseStatusException negativeEx = assertThrows(
                ResponseStatusException.class,
                () -> executor.applyStockAdjustment(variant, -10)
        );
        assertEquals(HttpStatus.CONFLICT, negativeEx.getStatusCode());

        AiHitlTicket refundTicket = AiHitlTicket.builder()
                .actionType(HitlActionType.REFUND_ORDER)
                .status(HitlStatus.PENDING_APPROVAL)
                .targetOrderId(100L)
                .build();
        assertEquals(HitlStatus.APPROVED, executor.executeApprovedAction(refundTicket));
        assertEquals(7, executor.extractIntField("{\"delta\":7}", "delta", 0));
        assertEquals(0, executor.extractIntField("not-json", "delta", 0));
    }

    @Test
    void ticketManagerEnforcesPendingStateTransitionAndDefaultRationale() {
        AiHitlTicketRepository ticketRepo = mock(AiHitlTicketRepository.class);
        AiHitlTicketManager manager = new AiHitlTicketManager(ticketRepo);

        AiHitlTicket alreadyApproved = AiHitlTicket.builder()
                .actionType(HitlActionType.REFUND_ORDER)
                .status(HitlStatus.APPROVED)
                .build();
        alreadyApproved.setId(1L);
        when(ticketRepo.findById(1L)).thenReturn(Optional.of(alreadyApproved));

        ResponseStatusException conflict = assertThrows(
                ResponseStatusException.class,
                () -> manager.requirePendingTicket(1L)
        );
        assertEquals(HttpStatus.CONFLICT, conflict.getStatusCode());

        AiHitlTicket pending = AiHitlTicket.builder()
                .actionType(HitlActionType.REFUND_ORDER)
                .status(HitlStatus.PENDING_APPROVAL)
                .build();
        pending.setId(2L);
        when(ticketRepo.findById(2L)).thenReturn(Optional.of(pending));
        when(ticketRepo.save(any(AiHitlTicket.class))).thenAnswer(inv -> inv.getArgument(0));

        AiHitlTicket loaded = manager.requirePendingTicket(2L);
        AiHitlTicket decided = manager.recordDecision(loaded, HitlStatus.REJECTED, 99L, "   ", "Rejected by ROLE_MANAGER");
        assertEquals(HitlStatus.REJECTED, decided.getStatus());
        assertEquals(99L, decided.getReviewerUserId());
        assertEquals("Rejected by ROLE_MANAGER", decided.getDecisionRationale());
        assertNotNull(decided.getReviewedAt());
    }
}
