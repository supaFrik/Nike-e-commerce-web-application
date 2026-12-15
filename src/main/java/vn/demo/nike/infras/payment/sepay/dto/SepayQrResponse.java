package vn.demo.nike.infras.payment.sepay.dto;

import vn.demo.nike.features.order.enums.OrderStatus;

import java.math.BigDecimal;

public record SepayQrResponse (Long orderId,
                               String paymentCode,
                               BigDecimal amount,
                               String bankCode,
                               String accountNumber,
                               String qrUrl,
                               OrderStatus orderStatus,
                               boolean demoMode) {
}
