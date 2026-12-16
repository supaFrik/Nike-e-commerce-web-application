package vn.demo.nike.infras.payment.sepay.service;

import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.demo.nike.features.checkout.exception.UnauthenticatedCheckoutException;
import vn.demo.nike.features.order.entity.Order;
import vn.demo.nike.features.order.enums.OrderStatus;
import vn.demo.nike.features.order.enums.ShippingMethod;
import vn.demo.nike.features.order.exception.InvalidOrderStateException;
import vn.demo.nike.features.order.exception.OrderIdAndUserIdNotFoundException;
import vn.demo.nike.features.order.repository.OrderRepository;
import vn.demo.nike.features.order.service.OrderPricingCalculator;
import vn.demo.nike.features.user.request.CurrentUserProvider;
import vn.demo.nike.infras.payment.common.enums.PaymentMethod;
import vn.demo.nike.infras.payment.common.exception.InvalidPaymentMethodException;
import vn.demo.nike.infras.payment.sepay.config.SepayProperties;
import vn.demo.nike.infras.payment.sepay.dto.SepayQrResponse;
import vn.demo.nike.infras.payment.sepay.dto.SepayStatusResponse;

import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.LinkedHashMap;
import java.util.Map;

@Service
@RequiredArgsConstructor
public class SepayPaymentService {
    private static final String VIETQR_URL = "https://vietqr.app/img?acc=%s&bank=%s&amount=%d&des=%s&template=compact";
    private static final DateTimeFormatter SEPAY_DATE_FORMAT = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss");

    private final OrderRepository orderRepository;
    private final CurrentUserProvider currentUserProvider;
    private final SepayProperties sepayProperties;
    private final SepayWebhookService sepayWebhookService;
    private final ObjectMapper objectMapper;
    private final OrderPricingCalculator orderPricingCalculator;
    private final SepayPaymentCodeCodec sepayPaymentCodeCodec;

    public SepayQrResponse getQr(Long orderId) {
        Order order = loadOwnedSepayOrder(orderId);

        if (order.getOrderStatus() != OrderStatus.PENDING_PAYMENT) {
            throw new InvalidOrderStateException(orderId, order.getOrderStatus(), OrderStatus.PENDING_PAYMENT);
        }

        return buildQrResponse(order);
    }

    @Transactional
    public SepayQrResponse updateShippingAndRefreshQr(Long orderId, String rawShippingMethod) {
        Order order = loadOwnedSepayOrder(orderId);
        if (order.getOrderStatus() != OrderStatus.PENDING_PAYMENT) {
            throw new InvalidOrderStateException(orderId, order.getOrderStatus(), OrderStatus.PENDING_PAYMENT);
        }

        ShippingMethod method = ShippingMethod.safeValueOf(rawShippingMethod);
        OrderPricingCalculator.PricingBreakdown pricing = orderPricingCalculator.calculateClampedPricing(
                method,
                order.getSubtotal(),
                order.getDiscount()
        );

        order.setShippingMethod(method);
        order.setShippingCost(pricing.shippingCost());
        order.setTotal(pricing.total());
        orderRepository.save(order);

        return buildQrResponse(order);
    }

    private SepayQrResponse buildQrResponse(Order order) {
        String paymentCode = sepayPaymentCodeCodec.encode(order.getId());

        String qrUrl = String.format(
                VIETQR_URL,
                sepayProperties.getAccountNumber(),
                sepayProperties.getBankCode(),
                order.getTotal().longValue(),
                URLEncoder.encode(paymentCode, StandardCharsets.UTF_8)
        );

        return new SepayQrResponse(
                order.getId(),
                paymentCode,
                order.getTotal(),
                sepayProperties.getBankCode(),
                sepayProperties.getAccountNumber(),
                qrUrl,
                order.getOrderStatus(),
                sepayProperties.isDemoMode()
        );
    }

    public SepayStatusResponse getStatus(Long orderId) {
        Order order = loadOwnedSepayOrder(orderId);
        OrderStatus status = order.getOrderStatus();

        boolean paid = status != null && status.isPaid();

        return new SepayStatusResponse(
                order.getId(),
                status,
                order.getTotal(),
                paid
        );
    }

    public boolean demoConfirmPayment(Long orderId) {
        if (!sepayProperties.isDemoMode()) {
            throw new IllegalStateException("SePay demo mode is disabled");
        }

        Order order = loadOwnedSepayOrder(orderId);
        if (order.getOrderStatus() != OrderStatus.PENDING_PAYMENT) {
            throw new InvalidOrderStateException(orderId, order.getOrderStatus(), OrderStatus.PENDING_PAYMENT);
        }

        String paymentCode = sepayPaymentCodeCodec.encode(order.getId());
        Map<String, Object> demoPayload = new LinkedHashMap<>();
        demoPayload.put("id", System.currentTimeMillis());
        demoPayload.put("gateway", sepayProperties.getBankCode());
        demoPayload.put("transactionDate", LocalDateTime.now().format(SEPAY_DATE_FORMAT));
        demoPayload.put("accountNumber", sepayProperties.getAccountNumber());
        demoPayload.put("subAccount", "");
        demoPayload.put("code", paymentCode);
        demoPayload.put("content", "Demo SePay payment " + paymentCode);
        demoPayload.put("transferType", "in");
        demoPayload.put("transferAmount", order.getTotal());
        demoPayload.put("referenceCode", "DEMO-" + order.getId());
        demoPayload.put("description", "Dev demo confirmation");

        try {
            String rawBody = objectMapper.writeValueAsString(demoPayload);
            return sepayWebhookService.processWebhook(rawBody);
        } catch (Exception ex) {
            throw new IllegalStateException("Failed to simulate SePay demo payment", ex);
        }
    }

    private Order loadOwnedSepayOrder(Long orderId) {
        Long currentUserId = currentUserProvider.getCurrentUserId();
        if (currentUserId == null) {
            throw new UnauthenticatedCheckoutException();
        }

        Order order = orderRepository.findByIdAndUser_Id(orderId, currentUserId)
                .orElseThrow(OrderIdAndUserIdNotFoundException::new);

        if (order.getPaymentMethod() != PaymentMethod.SEPAY) {
            throw new InvalidPaymentMethodException(order.getPaymentMethod());
        }

        return order;
    }
}
