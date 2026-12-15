package vn.demo.nike.features.admin.order.dto.response;

import vn.demo.nike.features.order.enums.OrderStatus;
import vn.demo.nike.features.order.enums.ShippingMethod;
import vn.demo.nike.infras.payment.common.enums.PaymentMethod;

import java.math.BigDecimal;
import java.util.List;

public record AdminOrderDetailResponse(
        Long id,
        Long version,
        OrderStatus orderStatus,
        String statusLabel,
        ShippingMethod shippingMethod,
        String shippingMethodLabel,
        PaymentMethod paymentMethod,
        String paymentMethodLabel,
        String recipientName,
        String phone,
        String line1,
        String line2,
        String city,
        String province,
        String postalCode,
        String country,
        BigDecimal subtotal,
        BigDecimal shippingCost,
        BigDecimal discount,
        BigDecimal total,
        String couponCode,
        String trackingNumber,
        String carrier,
        String cancelReason,
        String adminNote,
        String createdAtLabel,
        String statusUpdatedAtLabel,
        String customerEmail,
        String customerUsername,
        List<AdminOrderItemDetailResponse> items
) {}
