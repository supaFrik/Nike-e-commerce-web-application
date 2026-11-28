package vn.demo.nike.features.admin.order.dto.request;

import jakarta.validation.constraints.NotNull;
import vn.demo.nike.features.order.enums.OrderStatus;

public record AdminOrderUpdateStatusRequest(
        @NotNull(message = "Trạng thái đơn hàng không được để trống")
        OrderStatus status,
        Long expectedVersion,
        String trackingNumber,
        String carrier,
        String adminNote,
        String cancelReason
) {}
