package vn.demo.nike.features.ai.hitl;

import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Component;
import org.springframework.web.server.ResponseStatusException;
import vn.demo.nike.features.catalog.product.entity.ProductVariant;
import vn.demo.nike.features.catalog.product.repository.ProductVariantRepository;
import vn.demo.nike.features.order.entity.Order;
import vn.demo.nike.features.order.entity.OrderItem;
import vn.demo.nike.features.order.enums.OrderStatus;
import vn.demo.nike.features.order.repository.OrderRepository;

import java.util.Map;

@Slf4j
@Component
@RequiredArgsConstructor
public class AiHitlActionExecutor {

    private final OrderRepository orderRepository;
    private final ProductVariantRepository productVariantRepository;
    private final ObjectMapper objectMapper;

    public record StockAdjustmentResult(int previousStock, int newStock) {}

    public Order loadAuthorizedOrder(
            Long orderId,
            Long callerUserId,
            boolean isStaff,
            String toolName,
            Runnable onOwnerMismatch
    ) {
        if (isStaff) {
            return orderRepository.findWithDetailsById(orderId)
                    .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Order not found"));
        }
        Order order = orderRepository.findByIdAndUser_Id(orderId, callerUserId).orElse(null);
        if (order == null) {
            if (orderRepository.existsById(orderId)) {
                log.warn("SECURITY_AUDIT event=FORBIDDEN_OWNER_MISMATCH tool={} callerUserId={} targetOrderId={}",
                        toolName, callerUserId, orderId);
                if (onOwnerMismatch != null) {
                    onOwnerMismatch.run();
                }
            }
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Order not found");
        }
        return order;
    }

    public ProductVariant requireVariant(Long variantId, String notFoundMessage) {
        return productVariantRepository.findById(variantId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, notFoundMessage));
    }

    public void cancelOrderAndRestoreStock(Order order) {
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

    public StockAdjustmentResult applyStockAdjustment(ProductVariant variant, int delta) {
        int current = variant.getStock() != null ? variant.getStock() : 0;
        int updated = current + delta;
        if (updated < 0) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Resulting stock cannot be negative");
        }
        variant.setStock(updated);
        productVariantRepository.save(variant);
        return new StockAdjustmentResult(current, updated);
    }

    public HitlStatus executeApprovedAction(AiHitlTicket ticket) {
        if (ticket.getActionType() == HitlActionType.CANCEL_ORDER && ticket.getTargetOrderId() != null) {
            Order order = orderRepository.findWithDetailsById(ticket.getTargetOrderId())
                    .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Target order not found"));
            if (order.getOrderStatus() == OrderStatus.CANCELLED || order.getOrderStatus() == OrderStatus.DELIVERED) {
                throw new ResponseStatusException(HttpStatus.CONFLICT,
                        "Order cannot be cancelled in state " + order.getOrderStatus());
            }
            cancelOrderAndRestoreStock(order);
            return HitlStatus.EXECUTED;
        }
        if (ticket.getActionType() == HitlActionType.ADJUST_STOCK && ticket.getTargetVariantId() != null) {
            int delta = extractIntField(ticket.getProposedPayload(), "delta", 0);
            ProductVariant variant = requireVariant(ticket.getTargetVariantId(), "Target variant not found");
            applyStockAdjustment(variant, delta);
            return HitlStatus.EXECUTED;
        }
        return HitlStatus.APPROVED;
    }

    public int extractIntField(String json, String field, int defaultVal) {
        try {
            Map<?, ?> map = objectMapper.readValue(json, Map.class);
            Object v = map.get(field);
            return v instanceof Number n ? n.intValue() : defaultVal;
        } catch (Exception e) {
            return defaultVal;
        }
    }

    public String toJson(Object obj) {
        try {
            return objectMapper.writeValueAsString(obj);
        } catch (Exception e) {
            return "{}";
        }
    }
}
