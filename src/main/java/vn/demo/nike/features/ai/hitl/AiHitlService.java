package vn.demo.nike.features.ai.hitl;

import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;
import vn.demo.nike.features.catalog.product.entity.ProductVariant;
import vn.demo.nike.features.catalog.product.repository.ProductVariantRepository;
import vn.demo.nike.features.order.entity.Order;
import vn.demo.nike.features.order.entity.OrderItem;
import vn.demo.nike.features.order.enums.OrderStatus;
import vn.demo.nike.features.order.repository.OrderRepository;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;

@Slf4j
@Service
@RequiredArgsConstructor
public class AiHitlService {

    public static final BigDecimal HITL_REFUND_THRESHOLD_VND = new BigDecimal("500000");

    private final AiHitlTicketRepository ticketRepository;
    private final AiAuditLogRepository auditLogRepository;
    private final OrderRepository orderRepository;
    private final ProductVariantRepository productVariantRepository;
    private final ObjectMapper objectMapper;

    public record MutationOutcome(
            String status, // EXECUTED | HITL_REQUIRED
            Long ticketId,
            String message,
            Map<String, Object> details
    ) {}

    public record HitlTicketView(
            Long id,
            String actionType,
            String status,
            Long requesterUserId,
            String requesterRole,
            Long targetOrderId,
            Long targetVariantId,
            BigDecimal amountVnd,
            String conversationSummary,
            String retrievedEvidence,
            String proposedPayload,
            Long reviewerUserId,
            String decisionRationale,
            LocalDateTime createdAt,
            LocalDateTime reviewedAt
    ) {}

    @Transactional
    public MutationOutcome cancelOrder(
            Long orderId,
            boolean confirmed,
            String reason,
            String conversationSummary,
            Long callerUserId,
            String callerRole,
            boolean isStaff
    ) {
        if (!confirmed) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Explicit user confirmation is required to cancel an order");
        }
        Order order = loadAuthorizedOrder(orderId, callerUserId, callerRole, isStaff, "cancel_order");
        OrderStatus current = order.getOrderStatus();

        if (current == OrderStatus.CANCELLED || current == OrderStatus.DELIVERED) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Order cannot be cancelled in state " + current);
        }

        if (current == OrderStatus.PENDING_PAYMENT) {
            executeOrderCancelAndRestoreStock(order);
            audit(callerUserId, callerRole, "cancel_order", "EXECUTED", "order:" + orderId, "Auto-cancelled PENDING_PAYMENT order");
            return new MutationOutcome(
                    "EXECUTED",
                    null,
                    "Order #" + orderId + " has been cancelled and variant stock restored.",
                    Map.of("orderId", orderId, "newStatus", OrderStatus.CANCELLED.name())
            );
        }

        // PAID / PROCESSING / SHIPPING -> route to HITL queue
        String payload = toJson(Map.of("tool", "cancel_order", "orderId", orderId, "reason", reason != null ? reason : ""));
        AiHitlTicket ticket = ticketRepository.save(AiHitlTicket.builder()
                .actionType(HitlActionType.CANCEL_ORDER)
                .status(HitlStatus.PENDING_APPROVAL)
                .requesterUserId(callerUserId)
                .requesterRole(callerRole)
                .targetOrderId(orderId)
                .amountVnd(order.getTotal())
                .conversationSummary(nonBlank(conversationSummary, "Customer requested cancellation of " + current + " order #" + orderId))
                .retrievedEvidence("Order #" + orderId + " status=" + current + ", total=" + order.getTotal() + " VND")
                .proposedPayload(payload)
                .build());
        audit(callerUserId, callerRole, "cancel_order", "HITL_REQUIRED", "order:" + orderId, "Created HITL ticket #" + ticket.getId());
        return new MutationOutcome(
                "HITL_REQUIRED",
                ticket.getId(),
                "Order #" + orderId + " is already " + current + ". Manager review ticket #" + ticket.getId() + " created.",
                Map.of("orderId", orderId, "ticketId", ticket.getId())
        );
    }

    @Transactional
    public MutationOutcome requestRefund(
            Long orderId,
            String reason,
            boolean disputed,
            String conversationSummary,
            Long callerUserId,
            String callerRole,
            boolean isStaff
    ) {
        Order order = loadAuthorizedOrder(orderId, callerUserId, callerRole, isStaff, "request_refund");
        BigDecimal amount = order.getTotal() != null ? order.getTotal() : BigDecimal.ZERO;
        boolean requiresManager = disputed || amount.compareTo(HITL_REFUND_THRESHOLD_VND) >= 0;

        String payload = toJson(Map.of(
                "tool", "request_refund",
                "orderId", orderId,
                "amountVnd", amount,
                "disputed", disputed,
                "reason", reason != null ? reason : ""
        ));
        AiHitlTicket ticket = ticketRepository.save(AiHitlTicket.builder()
                .actionType(HitlActionType.REFUND_ORDER)
                .status(HitlStatus.PENDING_APPROVAL)
                .requesterUserId(callerUserId)
                .requesterRole(callerRole)
                .targetOrderId(orderId)
                .amountVnd(amount)
                .conversationSummary(nonBlank(conversationSummary, "Refund request for order #" + orderId + ": " + reason))
                .retrievedEvidence("Order #" + orderId + " total=" + amount + " VND, payment=" + order.getPaymentMethod() + ", disputed=" + disputed)
                .proposedPayload(payload)
                .build());

        audit(callerUserId, callerRole, "request_refund", "HITL_REQUIRED", "order:" + orderId,
                "Ticket #" + ticket.getId() + " (thresholdTriggered=" + requiresManager + ")");

        return new MutationOutcome(
                "HITL_REQUIRED",
                ticket.getId(),
                "Refund request requires manager review. Ticket #" + ticket.getId() + " has been created.",
                Map.of("orderId", orderId, "ticketId", ticket.getId(), "amountVnd", amount)
        );
    }

    @Transactional
    public MutationOutcome adjustVariantStock(
            Long variantId,
            int delta,
            String reason,
            String conversationSummary,
            Long callerUserId,
            String callerRole,
            boolean canApproveDirectly
    ) {
        ProductVariant variant = productVariantRepository.findById(variantId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Variant not found"));

        if (!canApproveDirectly) {
            String payload = toJson(Map.of("tool", "adjust_variant_stock", "variantId", variantId, "delta", delta, "reason", reason != null ? reason : ""));
            AiHitlTicket ticket = ticketRepository.save(AiHitlTicket.builder()
                    .actionType(HitlActionType.ADJUST_STOCK)
                    .status(HitlStatus.PENDING_APPROVAL)
                    .requesterUserId(callerUserId)
                    .requesterRole(callerRole)
                    .targetVariantId(variantId)
                    .conversationSummary(nonBlank(conversationSummary, "Support requested stock adjustment delta=" + delta + " for variant #" + variantId))
                    .retrievedEvidence("Variant #" + variantId + " SKU=" + variant.getSku() + " currentStock=" + variant.getStock())
                    .proposedPayload(payload)
                    .build());
            audit(callerUserId, callerRole, "adjust_variant_stock", "HITL_REQUIRED", "variant:" + variantId, "Ticket #" + ticket.getId());
            return new MutationOutcome(
                    "HITL_REQUIRED",
                    ticket.getId(),
                    "Stock adjustment requires manager approval. Ticket #" + ticket.getId() + " created.",
                    Map.of("variantId", variantId, "ticketId", ticket.getId())
            );
        }

        int current = variant.getStock() != null ? variant.getStock() : 0;
        int updated = current + delta;
        if (updated < 0) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Resulting stock cannot be negative");
        }
        variant.setStock(updated);
        productVariantRepository.save(variant);
        audit(callerUserId, callerRole, "adjust_variant_stock", "EXECUTED", "variant:" + variantId,
                "Stock " + current + " -> " + updated + " (" + reason + ")");
        return new MutationOutcome(
                "EXECUTED",
                null,
                "Variant #" + variantId + " stock updated from " + current + " to " + updated + ".",
                Map.of("variantId", variantId, "previousStock", current, "newStock", updated)
        );
    }

    @Transactional
    public HitlTicketView createEscalationTicket(
            HitlActionType actionType,
            Long requesterUserId,
            String requesterRole,
            Long targetOrderId,
            Long targetVariantId,
            BigDecimal amountVnd,
            String conversationSummary,
            String retrievedEvidence,
            String proposedPayload
    ) {
        AiHitlTicket saved = ticketRepository.save(AiHitlTicket.builder()
                .actionType(actionType)
                .status(HitlStatus.PENDING_APPROVAL)
                .requesterUserId(requesterUserId)
                .requesterRole(requesterRole)
                .targetOrderId(targetOrderId)
                .targetVariantId(targetVariantId)
                .amountVnd(amountVnd)
                .conversationSummary(nonBlank(conversationSummary, "Escalated by VietWear AI Agent"))
                .retrievedEvidence(retrievedEvidence)
                .proposedPayload(nonBlank(proposedPayload, "{}"))
                .build());
        audit(requesterUserId, requesterRole, "create_hitl_ticket", "CREATED", "ticket:" + saved.getId(), actionType.name());
        return toView(saved);
    }

    @Transactional(readOnly = true)
    public List<HitlTicketView> listTickets(HitlStatus statusFilter) {
        List<AiHitlTicket> tickets = statusFilter != null
                ? ticketRepository.findByStatusOrderByCreateDateDesc(statusFilter)
                : ticketRepository.findTop50ByOrderByCreateDateDesc();
        return tickets.stream().map(this::toView).toList();
    }

    @Transactional
    public HitlTicketView approveTicket(Long ticketId, Long reviewerUserId, String reviewerRole, String rationale) {
        AiHitlTicket ticket = ticketRepository.findById(ticketId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "HITL ticket not found"));
        if (ticket.getStatus() != HitlStatus.PENDING_APPROVAL) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Ticket is already " + ticket.getStatus());
        }

        if (ticket.getActionType() == HitlActionType.CANCEL_ORDER && ticket.getTargetOrderId() != null) {
            Order order = orderRepository.findWithDetailsById(ticket.getTargetOrderId())
                    .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Target order not found"));
            executeOrderCancelAndRestoreStock(order);
            ticket.setStatus(HitlStatus.EXECUTED);
        } else if (ticket.getActionType() == HitlActionType.ADJUST_STOCK && ticket.getTargetVariantId() != null) {
            int delta = extractIntField(ticket.getProposedPayload(), "delta", 0);
            ProductVariant variant = productVariantRepository.findById(ticket.getTargetVariantId())
                    .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Target variant not found"));
            int nextStock = (variant.getStock() != null ? variant.getStock() : 0) + delta;
            if (nextStock < 0) {
                throw new ResponseStatusException(HttpStatus.CONFLICT, "Resulting stock cannot be negative");
            }
            variant.setStock(nextStock);
            productVariantRepository.save(variant);
            ticket.setStatus(HitlStatus.EXECUTED);
        } else {
            ticket.setStatus(HitlStatus.APPROVED);
        }

        ticket.setReviewerUserId(reviewerUserId);
        ticket.setDecisionRationale(nonBlank(rationale, "Approved by " + reviewerRole));
        ticket.setReviewedAt(LocalDateTime.now());
        AiHitlTicket saved = ticketRepository.save(ticket);
        audit(reviewerUserId, reviewerRole, "hitl_approve", saved.getStatus().name(), "ticket:" + ticketId, saved.getDecisionRationale());
        return toView(saved);
    }

    @Transactional
    public HitlTicketView rejectTicket(Long ticketId, Long reviewerUserId, String reviewerRole, String rationale) {
        AiHitlTicket ticket = ticketRepository.findById(ticketId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "HITL ticket not found"));
        if (ticket.getStatus() != HitlStatus.PENDING_APPROVAL) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Ticket is already " + ticket.getStatus());
        }
        ticket.setStatus(HitlStatus.REJECTED);
        ticket.setReviewerUserId(reviewerUserId);
        ticket.setDecisionRationale(nonBlank(rationale, "Rejected by " + reviewerRole));
        ticket.setReviewedAt(LocalDateTime.now());
        AiHitlTicket saved = ticketRepository.save(ticket);
        audit(reviewerUserId, reviewerRole, "hitl_reject", "REJECTED", "ticket:" + ticketId, saved.getDecisionRationale());
        return toView(saved);
    }

    private Order loadAuthorizedOrder(Long orderId, Long callerUserId, String callerRole, boolean isStaff, String toolName) {
        if (isStaff) {
            return orderRepository.findWithDetailsById(orderId)
                    .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Order not found"));
        }
        Order order = orderRepository.findByIdAndUser_Id(orderId, callerUserId).orElse(null);
        if (order == null) {
            if (orderRepository.existsById(orderId)) {
                log.warn("SECURITY_AUDIT event=FORBIDDEN_OWNER_MISMATCH tool={} callerUserId={} targetOrderId={}",
                        toolName, callerUserId, orderId);
                audit(callerUserId, callerRole, toolName, "FORBIDDEN_OWNER_MISMATCH", "order:" + orderId, "Owner mismatch denied");
            }
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Order not found");
        }
        return order;
    }

    private void executeOrderCancelAndRestoreStock(Order order) {
        order.setOrderStatus(OrderStatus.CANCELLED);
        if (order.getItems() != null) {
            for (OrderItem item : order.getItems()) {
                if (item.getVariantId() != null && item.getQuantity() != null && item.getQuantity() > 0) {
                    productVariantRepository.findById(item.getVariantId()).ifPresent(variant -> {
                        int cur = variant.getStock() != null ? variant.getStock() : 0;
                        variant.setStock(cur + item.getQuantity());
                        productVariantRepository.save(variant);
                    });
                }
            }
        }
        orderRepository.save(order);
    }

    private void audit(Long actorUserId, String actorRole, String toolName, String outcome, String target, String details) {
        auditLogRepository.save(AiAuditLog.builder()
                .actorUserId(actorUserId)
                .actorRole(actorRole)
                .toolName(toolName)
                .outcome(outcome)
                .targetResource(target)
                .details(details != null && details.length() > 1000 ? details.substring(0, 1000) : details)
                .build());
    }

    private int extractIntField(String json, String field, int defaultVal) {
        try {
            Map<?, ?> map = objectMapper.readValue(json, Map.class);
            Object v = map.get(field);
            return v instanceof Number n ? n.intValue() : defaultVal;
        } catch (Exception e) {
            return defaultVal;
        }
    }

    private String toJson(Object obj) {
        try {
            return objectMapper.writeValueAsString(obj);
        } catch (Exception e) {
            return "{}";
        }
    }

    private String nonBlank(String s, String fallback) {
        return (s != null && !s.isBlank()) ? s : fallback;
    }

    private HitlTicketView toView(AiHitlTicket t) {
        return new HitlTicketView(
                t.getId(),
                t.getActionType().name(),
                t.getStatus().name(),
                t.getRequesterUserId(),
                t.getRequesterRole(),
                t.getTargetOrderId(),
                t.getTargetVariantId(),
                t.getAmountVnd(),
                t.getConversationSummary(),
                t.getRetrievedEvidence(),
                t.getProposedPayload(),
                t.getReviewerUserId(),
                t.getDecisionRationale(),
                t.getCreateDate(),
                t.getReviewedAt()
        );
    }
}
