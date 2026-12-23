package vn.demo.nike.features.ai;

import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.Test;
import org.springframework.web.server.ResponseStatusException;
import vn.demo.nike.features.ai.hitl.*;
import vn.demo.nike.features.catalog.product.entity.ProductVariant;
import vn.demo.nike.features.catalog.product.repository.ProductVariantRepository;
import vn.demo.nike.features.order.entity.Order;
import vn.demo.nike.features.order.entity.OrderItem;
import vn.demo.nike.features.order.enums.OrderStatus;
import vn.demo.nike.features.order.repository.OrderRepository;
import vn.demo.nike.infras.payment.common.enums.PaymentMethod;

import java.math.BigDecimal;
import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;

class AiPhase2HitlAndMutationsTest {

    @Test
    void genericTicketCreationEnforcesOrderOwnershipAndStaffStockRole() {
        AiHitlTicketRepository ticketRepo = mock(AiHitlTicketRepository.class);
        AiAuditLogRepository auditRepo = mock(AiAuditLogRepository.class);
        OrderRepository orderRepo = mock(OrderRepository.class);
        ProductVariantRepository variantRepo = mock(ProductVariantRepository.class);
        AiHitlService service = new AiHitlService(ticketRepo, auditRepo, orderRepo, variantRepo, new ObjectMapper());
        when(orderRepo.findByIdAndUser_Id(200L, 101L)).thenReturn(Optional.empty());
        when(orderRepo.existsById(200L)).thenReturn(true);

        ResponseStatusException mismatch = assertThrows(ResponseStatusException.class, () -> service.createEscalationTicket(
                HitlActionType.CANCEL_ORDER, 101L, "ROLE_USER", 200L, null, null, "summary", null, "{}"));
        assertEquals(404, mismatch.getStatusCode().value());

        ResponseStatusException forbidden = assertThrows(ResponseStatusException.class, () -> service.createEscalationTicket(
                HitlActionType.ADJUST_STOCK, 101L, "ROLE_USER", null, 55L, null, "summary", null, "{}"));
        assertEquals(403, forbidden.getStatusCode().value());
        verify(ticketRepo, never()).save(any());
    }

    @Test
    void approvingStaleCancelTicketReturnsConflictWithoutRestoringStock() {
        AiHitlTicketRepository ticketRepo = mock(AiHitlTicketRepository.class);
        AiAuditLogRepository auditRepo = mock(AiAuditLogRepository.class);
        OrderRepository orderRepo = mock(OrderRepository.class);
        ProductVariantRepository variantRepo = mock(ProductVariantRepository.class);
        AiHitlService service = new AiHitlService(ticketRepo, auditRepo, orderRepo, variantRepo, new ObjectMapper());
        Order order = Order.builder().orderStatus(OrderStatus.DELIVERED).items(List.of()).build();
        when(ticketRepo.findById(1L)).thenReturn(Optional.of(AiHitlTicket.builder()
                .actionType(HitlActionType.CANCEL_ORDER).status(HitlStatus.PENDING_APPROVAL)
                .targetOrderId(200L).requesterRole("ROLE_USER").conversationSummary("s").proposedPayload("{}").build()));
        when(orderRepo.findWithDetailsById(200L)).thenReturn(Optional.of(order));

        ResponseStatusException conflict = assertThrows(ResponseStatusException.class, () -> service.approveTicket(1L, 2L, "ROLE_MANAGER", "stale"));
        assertEquals(409, conflict.getStatusCode().value());
        verify(variantRepo, never()).findById(any());
        verify(orderRepo, never()).save(any());
    }
    @Test
    void pendingPaymentOrderAutoCancelsAndRestoresStock() {
        AiHitlTicketRepository ticketRepo = mock(AiHitlTicketRepository.class);
        AiAuditLogRepository auditRepo = mock(AiAuditLogRepository.class);
        OrderRepository orderRepo = mock(OrderRepository.class);
        ProductVariantRepository variantRepo = mock(ProductVariantRepository.class);
        AiHitlService service = new AiHitlService(ticketRepo, auditRepo, orderRepo, variantRepo, new ObjectMapper());

        ProductVariant variant = ProductVariant.builder().sku("AF1-W-42").stock(4).build();
        variant.setId(55L);

        OrderItem item = OrderItem.builder().variantId(55L).quantity(2).build();
        Order order = Order.builder()
                .orderStatus(OrderStatus.PENDING_PAYMENT)
                .total(new BigDecimal("2500000"))
                .paymentMethod(PaymentMethod.COD)
                .items(List.of(item))
                .build();
        order.setId(1001L);

        when(orderRepo.findByIdAndUser_Id(1001L, 101L)).thenReturn(Optional.of(order));
        when(variantRepo.findById(55L)).thenReturn(Optional.of(variant));

        AiHitlService.MutationOutcome out = service.cancelOrder(1001L, true, "Changed mind", "User confirmed cancel", 101L, "ROLE_USER", false);

        assertEquals("EXECUTED", out.status());
        assertEquals(OrderStatus.CANCELLED, order.getOrderStatus());
        assertEquals(6, variant.getStock());
        verify(ticketRepo, never()).save(any());
        verify(auditRepo, times(1)).save(any(AiAuditLog.class));
    }

    @Test
    void processingOrderCancelRoutesToHitlQueue() {
        AiHitlTicketRepository ticketRepo = mock(AiHitlTicketRepository.class);
        AiAuditLogRepository auditRepo = mock(AiAuditLogRepository.class);
        OrderRepository orderRepo = mock(OrderRepository.class);
        ProductVariantRepository variantRepo = mock(ProductVariantRepository.class);
        AiHitlService service = new AiHitlService(ticketRepo, auditRepo, orderRepo, variantRepo, new ObjectMapper());

        Order order = Order.builder()
                .orderStatus(OrderStatus.PROCESSING)
                .total(new BigDecimal("1800000"))
                .paymentMethod(PaymentMethod.VNPAY)
                .items(List.of())
                .build();
        order.setId(1002L);

        when(orderRepo.findByIdAndUser_Id(1002L, 101L)).thenReturn(Optional.of(order));
        when(ticketRepo.save(any(AiHitlTicket.class))).thenAnswer(inv -> {
            AiHitlTicket t = inv.getArgument(0);
            t.setId(77L);
            return t;
        });

        AiHitlService.MutationOutcome out = service.cancelOrder(1002L, true, "Need different size", "Summary", 101L, "ROLE_USER", false);

        assertEquals("HITL_REQUIRED", out.status());
        assertEquals(77L, out.ticketId());
        assertEquals(OrderStatus.PROCESSING, order.getOrderStatus());
    }

    @Test
    void highValueRefundRoutesToHitlAndManagerApproveExecutesStockTicket() {
        AiHitlTicketRepository ticketRepo = mock(AiHitlTicketRepository.class);
        AiAuditLogRepository auditRepo = mock(AiAuditLogRepository.class);
        OrderRepository orderRepo = mock(OrderRepository.class);
        ProductVariantRepository variantRepo = mock(ProductVariantRepository.class);
        AiHitlService service = new AiHitlService(ticketRepo, auditRepo, orderRepo, variantRepo, new ObjectMapper());

        Order order = Order.builder()
                .orderStatus(OrderStatus.DELIVERED)
                .total(new BigDecimal("1200000"))
                .paymentMethod(PaymentMethod.VNPAY)
                .items(List.of())
                .build();
        order.setId(1003L);
        when(orderRepo.findByIdAndUser_Id(1003L, 101L)).thenReturn(Optional.of(order));
        when(ticketRepo.save(any(AiHitlTicket.class))).thenAnswer(inv -> {
            AiHitlTicket t = inv.getArgument(0);
            if (t.getId() == null) t.setId(88L);
            return t;
        });

        AiHitlService.MutationOutcome refundOut = service.requestRefund(1003L, "Defective sole", false, "Summary", 101L, "ROLE_USER", false);
        assertEquals("HITL_REQUIRED", refundOut.status());
        assertEquals(88L, refundOut.ticketId());

        // Support stock adjustment -> HITL ticket -> Manager approves -> stock updated
        ProductVariant variant = ProductVariant.builder().sku("AF1-B-41").stock(10).build();
        variant.setId(99L);
        when(variantRepo.findById(99L)).thenReturn(Optional.of(variant));

        AiHitlTicket stockTicket = AiHitlTicket.builder()
                .actionType(HitlActionType.ADJUST_STOCK)
                .status(HitlStatus.PENDING_APPROVAL)
                .targetVariantId(99L)
                .requesterUserId(201L)
                .requesterRole("ROLE_SUPPORT")
                .conversationSummary("Recount")
                .proposedPayload("{\"variantId\":99,\"delta\":-3}")
                .build();
        stockTicket.setId(89L);
        when(ticketRepo.findById(89L)).thenReturn(Optional.of(stockTicket));

        AiHitlService.HitlTicketView approved = service.approveTicket(89L, 301L, "ROLE_MANAGER", "Verified warehouse count");
        assertEquals("EXECUTED", approved.status());
        assertEquals(7, variant.getStock());
        assertEquals(301L, approved.reviewerUserId());
    }
}
