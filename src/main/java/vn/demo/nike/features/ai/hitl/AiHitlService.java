package vn.demo.nike.features.ai.hitl;

import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;
import vn.demo.nike.features.catalog.product.entity.ProductVariant;
import vn.demo.nike.features.catalog.product.repository.ProductVariantRepository;
import vn.demo.nike.features.order.entity.Order;
import vn.demo.nike.features.order.enums.OrderStatus;
import vn.demo.nike.features.order.repository.OrderRepository;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;

@Service
public class AiHitlService {

    public static final BigDecimal HITL_REFUND_THRESHOLD_VND = new BigDecimal("500000");

    private final AiHitlTicketManager ticketManager;
    private final AiHitlActionExecutor actionExecutor;
    private final AiAuditLogRecorder auditLogRecorder;

    @Autowired
    public AiHitlService(
            AiHitlTicketManager ticketManager,
            AiHitlActionExecutor actionExecutor,
            AiAuditLogRecorder auditLogRecorder
    ) {
        this.ticketManager = ticketManager;
        this.actionExecutor = actionExecutor;
        this.auditLogRecorder = auditLogRecorder;
    }

    public AiHitlService(
            AiHitlTicketRepository ticketRepository,
            AiAuditLogRepository auditLogRepository,
            OrderRepository orderRepository,
            ProductVariantRepository productVariantRepository,
            ObjectMapper objectMapper
    ) {
        this(
                new AiHitlTicketManager(ticketRepository),
                new AiHitlActionExecutor(orderRepository, productVariantRepository, objectMapper),
                new AiAuditLogRecorder(auditLogRepository)
        );
    }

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
            actionExecutor.cancelOrderAndRestoreStock(order);
            auditLogRecorder.record(callerUserId, callerRole, "cancel_order", "EXECUTED", "order:" + orderId,
                    "Auto-cancelled PENDING_PAYMENT order");
            return new MutationOutcome(
                    "EXECUTED",
                    null,
                    "Order #" + orderId + " has been cancelled and variant stock restored.",
                    Map.of("orderId", orderId, "newStatus", OrderStatus.CANCELLED.name())
            );
        }

        // PAID / PROCESSING / SHIPPING -> route to HITL queue
        String payload = actionExecutor.toJson(Map.of(
                "tool", "cancel_order",
                "orderId", orderId,
                "reason", reason != null ? reason : ""
        ));
        AiHitlTicket ticket = ticketManager.createPendingTicket(
                HitlActionType.CANCEL_ORDER,
                callerUserId,
                callerRole,
                orderId,
                null,
                order.getTotal(),
                conversationSummary,
                "Customer requested cancellation of " + current + " order #" + orderId,
                "Order #" + orderId + " status=" + current + ", total=" + order.getTotal() + " VND",
                payload
        );
        auditLogRecorder.record(callerUserId, callerRole, "cancel_order", "HITL_REQUIRED", "order:" + orderId,
                "Created HITL ticket #" + ticket.getId());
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

        String payload = actionExecutor.toJson(Map.of(
                "tool", "request_refund",
                "orderId", orderId,
                "amountVnd", amount,
                "disputed", disputed,
                "reason", reason != null ? reason : ""
        ));
        AiHitlTicket ticket = ticketManager.createPendingTicket(
                HitlActionType.REFUND_ORDER,
                callerUserId,
                callerRole,
                orderId,
                null,
                amount,
                conversationSummary,
                "Refund request for order #" + orderId + ": " + reason,
                "Order #" + orderId + " total=" + amount + " VND, payment=" + order.getPaymentMethod() + ", disputed=" + disputed,
                payload
        );

        auditLogRecorder.record(callerUserId, callerRole, "request_refund", "HITL_REQUIRED", "order:" + orderId,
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
        ProductVariant variant = actionExecutor.requireVariant(variantId, "Variant not found");

        if (!canApproveDirectly) {
            String payload = actionExecutor.toJson(Map.of(
                    "tool", "adjust_variant_stock",
                    "variantId", variantId,
                    "delta", delta,
                    "reason", reason != null ? reason : ""
            ));
            AiHitlTicket ticket = ticketManager.createPendingTicket(
                    HitlActionType.ADJUST_STOCK,
                    callerUserId,
                    callerRole,
                    null,
                    variantId,
                    null,
                    conversationSummary,
                    "Support requested stock adjustment delta=" + delta + " for variant #" + variantId,
                    "Variant #" + variantId + " SKU=" + variant.getSku() + " currentStock=" + variant.getStock(),
                    payload
            );
            auditLogRecorder.record(callerUserId, callerRole, "adjust_variant_stock", "HITL_REQUIRED",
                    "variant:" + variantId, "Ticket #" + ticket.getId());
            return new MutationOutcome(
                    "HITL_REQUIRED",
                    ticket.getId(),
                    "Stock adjustment requires manager approval. Ticket #" + ticket.getId() + " created.",
                    Map.of("variantId", variantId, "ticketId", ticket.getId())
            );
        }

        AiHitlActionExecutor.StockAdjustmentResult adjusted = actionExecutor.applyStockAdjustment(variant, delta);
        auditLogRecorder.record(callerUserId, callerRole, "adjust_variant_stock", "EXECUTED", "variant:" + variantId,
                "Stock " + adjusted.previousStock() + " -> " + adjusted.newStock() + " (" + reason + ")");
        return new MutationOutcome(
                "EXECUTED",
                null,
                "Variant #" + variantId + " stock updated from " + adjusted.previousStock() + " to " + adjusted.newStock() + ".",
                Map.of("variantId", variantId, "previousStock", adjusted.previousStock(), "newStock", adjusted.newStock())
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
        if (actionType == null) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Action type is required");
        }
        boolean staff = isStaffRole(requesterRole);
        if (actionType == HitlActionType.CANCEL_ORDER || actionType == HitlActionType.REFUND_ORDER) {
            if (targetOrderId == null) {
                throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Target order is required");
            }
            loadAuthorizedOrder(targetOrderId, requesterUserId, requesterRole, staff, "create_hitl_ticket");
        } else if (actionType == HitlActionType.ADJUST_STOCK) {
            if (!staff) {
                throw new ResponseStatusException(HttpStatus.FORBIDDEN, "Staff role is required for stock adjustments");
            }
            if (targetVariantId == null) {
                throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Target variant is required");
            }
            actionExecutor.requireVariant(targetVariantId, "Target variant not found");
        }

        AiHitlTicket saved = ticketManager.createPendingTicket(
                actionType,
                requesterUserId,
                requesterRole,
                targetOrderId,
                targetVariantId,
                amountVnd,
                conversationSummary,
                "Escalated by VietWear AI Agent",
                retrievedEvidence,
                proposedPayload
        );
        auditLogRecorder.record(requesterUserId, requesterRole, "create_hitl_ticket", "CREATED",
                "ticket:" + saved.getId(), actionType.name());
        return ticketManager.toView(saved);
    }

    @Transactional(readOnly = true)
    public List<HitlTicketView> listTickets(HitlStatus statusFilter) {
        return ticketManager.listTickets(statusFilter);
    }

    @Transactional
    public HitlTicketView approveTicket(Long ticketId, Long reviewerUserId, String reviewerRole, String rationale) {
        AiHitlTicket ticket = ticketManager.requirePendingTicket(ticketId);
        HitlStatus finalStatus = actionExecutor.executeApprovedAction(ticket);
        AiHitlTicket saved = ticketManager.recordDecision(
                ticket,
                finalStatus,
                reviewerUserId,
                rationale,
                "Approved by " + reviewerRole
        );
        auditLogRecorder.record(reviewerUserId, reviewerRole, "hitl_approve", saved.getStatus().name(),
                "ticket:" + ticketId, saved.getDecisionRationale());
        return ticketManager.toView(saved);
    }

    @Transactional
    public HitlTicketView rejectTicket(Long ticketId, Long reviewerUserId, String reviewerRole, String rationale) {
        AiHitlTicket ticket = ticketManager.requirePendingTicket(ticketId);
        AiHitlTicket saved = ticketManager.recordDecision(
                ticket,
                HitlStatus.REJECTED,
                reviewerUserId,
                rationale,
                "Rejected by " + reviewerRole
        );
        auditLogRecorder.record(reviewerUserId, reviewerRole, "hitl_reject", "REJECTED",
                "ticket:" + ticketId, saved.getDecisionRationale());
        return ticketManager.toView(saved);
    }

    private boolean isStaffRole(String role) {
        return "ROLE_SUPPORT".equals(role) || "ROLE_MANAGER".equals(role) || "ROLE_ADMIN".equals(role);
    }

    private Order loadAuthorizedOrder(
            Long orderId,
            Long callerUserId,
            String callerRole,
            boolean isStaff,
            String toolName
    ) {
        return actionExecutor.loadAuthorizedOrder(
                orderId,
                callerUserId,
                isStaff,
                toolName,
                () -> auditLogRecorder.record(
                        callerUserId,
                        callerRole,
                        toolName,
                        "FORBIDDEN_OWNER_MISMATCH",
                        "order:" + orderId,
                        "Owner mismatch denied"
                )
        );
    }
}
