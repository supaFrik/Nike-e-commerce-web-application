package vn.demo.nike.features.order.service;

import org.springframework.stereotype.Component;
import vn.demo.nike.features.order.enums.ShippingMethod;

import java.math.BigDecimal;

/**
 * Single source of truth for order shipping fee thresholds and total pricing math.
 */
@Component
public class OrderPricingCalculator {

    public static final BigDecimal FREE_SHIPPING_THRESHOLD = new BigDecimal("1500000");

    public BigDecimal calculateShippingCost(ShippingMethod shippingMethod, BigDecimal subtotal) {
        if (shippingMethod == null) {
            return BigDecimal.ZERO;
        }
        BigDecimal safeSubtotal = defaultZero(subtotal);
        if (shippingMethod == ShippingMethod.STANDARD
                && safeSubtotal.compareTo(FREE_SHIPPING_THRESHOLD) >= 0) {
            return BigDecimal.ZERO;
        }
        return defaultZero(shippingMethod.getCost());
    }

    public BigDecimal calculateRawTotal(BigDecimal subtotal, BigDecimal shippingCost, BigDecimal discount) {
        return defaultZero(subtotal)
                .add(defaultZero(shippingCost))
                .subtract(defaultZero(discount));
    }

    public PricingBreakdown calculatePricing(ShippingMethod shippingMethod,
                                             BigDecimal subtotal,
                                             BigDecimal discount) {
        BigDecimal safeSubtotal = defaultZero(subtotal);
        BigDecimal safeDiscount = defaultZero(discount);
        BigDecimal shippingCost = calculateShippingCost(shippingMethod, safeSubtotal);
        BigDecimal total = calculateRawTotal(safeSubtotal, shippingCost, safeDiscount);
        return new PricingBreakdown(safeSubtotal, shippingCost, safeDiscount, total);
    }

    public PricingBreakdown calculateClampedPricing(ShippingMethod shippingMethod,
                                                    BigDecimal subtotal,
                                                    BigDecimal discount) {
        PricingBreakdown raw = calculatePricing(shippingMethod, subtotal, discount);
        BigDecimal clampedTotal = raw.total().compareTo(BigDecimal.ZERO) < 0
                ? BigDecimal.ZERO
                : raw.total();
        return new PricingBreakdown(raw.subtotal(), raw.shippingCost(), raw.discount(), clampedTotal);
    }

    private BigDecimal defaultZero(BigDecimal value) {
        return value != null ? value : BigDecimal.ZERO;
    }

    public record PricingBreakdown(
            BigDecimal subtotal,
            BigDecimal shippingCost,
            BigDecimal discount,
            BigDecimal total
    ) {
    }
}
