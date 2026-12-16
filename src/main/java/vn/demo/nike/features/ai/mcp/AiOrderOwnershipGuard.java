package vn.demo.nike.features.ai.mcp;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Component;
import org.springframework.web.server.ResponseStatusException;
import vn.demo.nike.features.order.entity.Order;
import vn.demo.nike.features.order.repository.OrderRepository;

@Slf4j
@Component
@RequiredArgsConstructor
public class AiOrderOwnershipGuard {

    private final OrderRepository orderRepository;

    public Order loadAuthorizedOrder(Long orderId, Long callerUserId, boolean isAdmin, String toolName) {
        if (isAdmin) {
            return orderRepository.findWithDetailsById(orderId)
                    .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Order not found"));
        }

        Order order = orderRepository.findByIdAndUser_Id(orderId, callerUserId).orElse(null);
        if (order == null) {
            if (orderRepository.existsById(orderId)) {
                log.warn("SECURITY_AUDIT event=FORBIDDEN_OWNER_MISMATCH tool={} callerUserId={} targetOrderId={}",
                        toolName, callerUserId, orderId);
            }
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Order not found");
        }
        return order;
    }
}
