package vn.demo.nike.infras.payment.common.exception;

import vn.demo.nike.infras.payment.common.enums.PaymentMethod;

public class InvalidPaymentMethodException extends RuntimeException {
    public InvalidPaymentMethodException(PaymentMethod paymentMethod) {
        super(String.format("Invalid PaymentMethod: %s", paymentMethod));
    }
}
