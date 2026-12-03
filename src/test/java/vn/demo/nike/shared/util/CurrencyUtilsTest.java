package vn.demo.nike.shared.util;

import org.junit.jupiter.api.Test;

import java.math.BigDecimal;

import static org.junit.jupiter.api.Assertions.assertEquals;

class CurrencyUtilsTest {

    @Test
    void format_handlesNullBigDecimalNumberStringAndInvalidInput() {
        assertEquals("0₫", CurrencyUtils.format(null));
        assertEquals("1,500,000₫", CurrencyUtils.format(new BigDecimal("1500000")));
        assertEquals("250,000₫", CurrencyUtils.format(250000L));
        assertEquals("12,345₫", CurrencyUtils.format("12345"));
        assertEquals("N/A₫", CurrencyUtils.format("N/A"));
    }
}
