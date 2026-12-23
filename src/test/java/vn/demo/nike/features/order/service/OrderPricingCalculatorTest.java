package vn.demo.nike.features.order.service;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import vn.demo.nike.features.order.enums.ShippingMethod;

import java.math.BigDecimal;

import static org.junit.jupiter.api.Assertions.assertEquals;

class OrderPricingCalculatorTest {

    private OrderPricingCalculator calculator;

    @BeforeEach
    void setUp() {
        calculator = new OrderPricingCalculator();
    }

    @Test
    void calculateShippingCost_standardBelowThresholdChargesStandardFee() {
        BigDecimal cost = calculator.calculateShippingCost(
                ShippingMethod.STANDARD,
                new BigDecimal("1499999")
        );
        assertEquals(0, ShippingMethod.STANDARD.getCost().compareTo(cost));
    }

    @Test
    void calculateShippingCost_standardAtOrAboveThresholdIsFree() {
        assertEquals(0, BigDecimal.ZERO.compareTo(
                calculator.calculateShippingCost(ShippingMethod.STANDARD, new BigDecimal("1500000"))
        ));
        assertEquals(0, BigDecimal.ZERO.compareTo(
                calculator.calculateShippingCost(ShippingMethod.STANDARD, new BigDecimal("7500000"))
        ));
    }

    @Test
    void calculateShippingCost_expressAboveThresholdStillChargesExpressFee() {
        BigDecimal cost = calculator.calculateShippingCost(
                ShippingMethod.EXPRESS,
                new BigDecimal("10000000")
        );
        assertEquals(0, ShippingMethod.EXPRESS.getCost().compareTo(cost));
    }

    @Test
    void calculateShippingCost_pickupIsAlwaysFree() {
        BigDecimal cost = calculator.calculateShippingCost(
                ShippingMethod.PICKUP,
                new BigDecimal("100000")
        );
        assertEquals(0, BigDecimal.ZERO.compareTo(cost));
    }

    @Test
    void calculatePricing_computesSubtotalShippingAndDiscountWithoutClamping() {
        OrderPricingCalculator.PricingBreakdown breakdown = calculator.calculatePricing(
                ShippingMethod.STANDARD,
                new BigDecimal("100000"),
                new BigDecimal("200000")
        );

        assertEquals(0, new BigDecimal("100000").compareTo(breakdown.subtotal()));
        assertEquals(0, new BigDecimal("30000").compareTo(breakdown.shippingCost()));
        assertEquals(0, new BigDecimal("200000").compareTo(breakdown.discount()));
        assertEquals(0, new BigDecimal("-70000").compareTo(breakdown.total()));
    }

    @Test
    void calculateClampedPricing_clampsNegativeTotalToZero() {
        OrderPricingCalculator.PricingBreakdown breakdown = calculator.calculateClampedPricing(
                ShippingMethod.PICKUP,
                new BigDecimal("50000"),
                new BigDecimal("100000")
        );

        assertEquals(0, BigDecimal.ZERO.compareTo(breakdown.shippingCost()));
        assertEquals(0, BigDecimal.ZERO.compareTo(breakdown.total()));
    }

    @Test
    void calculatePricing_handlesNullInputsGracefully() {
        OrderPricingCalculator.PricingBreakdown breakdown = calculator.calculatePricing(null, null, null);

        assertEquals(0, BigDecimal.ZERO.compareTo(breakdown.subtotal()));
        assertEquals(0, BigDecimal.ZERO.compareTo(breakdown.shippingCost()));
        assertEquals(0, BigDecimal.ZERO.compareTo(breakdown.discount()));
        assertEquals(0, BigDecimal.ZERO.compareTo(breakdown.total()));
    }
}
