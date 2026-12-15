package vn.demo.nike.infras.payment.sepay.dto;

import vn.demo.nike.features.order.enums.OrderStatus;

import java.math.BigDecimal;

public record SepayStatusResponse (Long orderId,
                                   OrderStatus orderStatus,
                                   BigDecimal amount,
                                   boolean paid) {
}
