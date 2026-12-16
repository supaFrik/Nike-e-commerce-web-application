package vn.demo.nike.infras.payment.sepay.service;

import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Component;
import vn.demo.nike.infras.payment.sepay.config.SepayProperties;
import vn.demo.nike.shared.util.StringUtil;

import java.util.Locale;

/**
 * Encodes and decodes SePay transfer payment codes (configured prefix + 6-digit zero-padded order ID).
 */
@Component
@RequiredArgsConstructor
public class SepayPaymentCodeCodec {

    private final SepayProperties sepayProperties;

    public String encode(Long orderId) {
        if (orderId == null || orderId < 0) {
            throw new IllegalArgumentException("Order ID must be a non-negative number");
        }
        String prefix = StringUtil.trimToNull(sepayProperties.getPaymentPrefix());
        if (prefix == null) {
            throw new IllegalStateException("SePay payment prefix is missing");
        }
        return String.format("%s%06d", prefix.toUpperCase(Locale.ROOT), orderId);
    }

    public Long decodeOrderId(String code) {
        String cleanCode = StringUtil.trimToNull(code);
        String prefix = StringUtil.trimToNull(sepayProperties.getPaymentPrefix());
        if (cleanCode == null || prefix == null) {
            return null;
        }
        if (!cleanCode.toUpperCase(Locale.ROOT).startsWith(prefix.toUpperCase(Locale.ROOT))) {
            return null;
        }
        String digits = cleanCode.substring(prefix.length());
        if (digits.isEmpty() || !digits.chars().allMatch(Character::isDigit)) {
            return null;
        }
        try {
            return Long.parseLong(digits);
        } catch (NumberFormatException ex) {
            return null;
        }
    }
}
