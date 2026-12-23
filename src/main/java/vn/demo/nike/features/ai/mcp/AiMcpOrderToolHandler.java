package vn.demo.nike.features.ai.mcp;

import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Component;
import vn.demo.nike.features.ai.mcp.dto.AiToolDtos.AddToCartToolRequest;
import vn.demo.nike.features.ai.mcp.dto.AiToolDtos.OrderItemBriefDto;
import vn.demo.nike.features.ai.mcp.dto.AiToolDtos.OrderSummaryDto;
import vn.demo.nike.features.ai.mcp.dto.AiToolDtos.PaymentStatusDto;
import vn.demo.nike.features.catalog.cart.dto.request.AddToCartRequest;
import vn.demo.nike.features.catalog.cart.dto.response.AddToCartResponse;
import vn.demo.nike.features.catalog.cart.service.CartService;
import vn.demo.nike.features.order.entity.Order;
import vn.demo.nike.features.order.repository.OrderRepository;
import vn.demo.nike.infras.payment.common.entity.PaymentTransaction;
import vn.demo.nike.infras.payment.common.repository.PaymentTransactionRepository;

import java.math.BigDecimal;
import java.util.List;

@Component
@RequiredArgsConstructor
public class AiMcpOrderToolHandler {

    private final OrderRepository orderRepository;
    private final PaymentTransactionRepository paymentTransactionRepository;
    private final CartService cartService;
    private final AiOrderOwnershipGuard ownershipGuard;

    public List<OrderSummaryDto> listMyOrders(Long callerUserId) {
        return orderRepository.findAllByUser_IdOrderByCreateDateDesc(callerUserId).stream()
                .limit(10)
                .map(this::toOrderSummary)
                .toList();
    }

    public OrderSummaryDto getOrderStatus(Long orderId, Long callerUserId, boolean isAdmin) {
        Order order = ownershipGuard.loadAuthorizedOrder(orderId, callerUserId, isAdmin, "get_order_status");
        return toOrderSummary(order);
    }

    public List<PaymentStatusDto> getPaymentStatus(Long orderId, Long callerUserId, boolean isAdmin) {
        // Reuses owner-isolated order verification (uniform 404 + audit log on mismatch)
        ownershipGuard.loadAuthorizedOrder(orderId, callerUserId, isAdmin, "get_payment_status");
        List<PaymentTransaction> txns = paymentTransactionRepository.findByOrder_IdOrderByCreateDateDesc(orderId);
        return txns.stream()
                .map(tx -> new PaymentStatusDto(
                        orderId,
                        tx.getProvider().name(),
                        tx.getTxnRef(),
                        tx.getAmount(),
                        tx.getStatus().name(),
                        tx.getResponseCode(),
                        tx.getCreateDate()
                ))
                .toList();
    }

    public AddToCartResponse addToCart(AddToCartToolRequest req) {
        AddToCartRequest cartRequest = new AddToCartRequest();
        cartRequest.setVariantId(req.variantId());
        cartRequest.setQuantity(req.quantity());
        return cartService.addToCart(cartRequest);
    }

    private OrderSummaryDto toOrderSummary(Order o) {
        List<OrderItemBriefDto> itemDtos = o.getItems() == null ? List.of() : o.getItems().stream()
                .map(it -> new OrderItemBriefDto(
                        it.getProductId(),
                        it.getProductName(),
                        it.getColor(),
                        it.getSize(),
                        it.getQuantity() != null ? it.getQuantity() : 0,
                        it.getLineTotal() != null ? it.getLineTotal() : BigDecimal.ZERO
                ))
                .toList();
        return new OrderSummaryDto(
                o.getId(),
                o.getOrderStatus().name(),
                o.getSubtotal(),
                o.getShippingCost(),
                o.getDiscount(),
                o.getTotal(),
                o.getPaymentMethod().name(),
                o.getShippingMethod().name(),
                o.getCouponCode(),
                itemDtos.size(),
                o.getCreateDate(),
                o.getShippingRecipientName(),
                itemDtos
        );
    }
}
