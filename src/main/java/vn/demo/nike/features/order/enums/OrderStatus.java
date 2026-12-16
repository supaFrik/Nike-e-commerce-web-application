package vn.demo.nike.features.order.enums;

public enum OrderStatus {
    PENDING_PAYMENT,
    PAID,
    PAYMENT_FAILED,
    PROCESSING,
    SHIPPING,
    DELIVERED,
    CANCELLED;

    public boolean isPaid() {
        return this == PAID
                || this == PROCESSING
                || this == SHIPPING
                || this == DELIVERED;
    }

    public boolean isUnpaidResumable() {
        return this == PENDING_PAYMENT || this == PAYMENT_FAILED;
    }
}
