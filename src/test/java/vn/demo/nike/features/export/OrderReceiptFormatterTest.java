package vn.demo.nike.features.export;

import org.junit.jupiter.api.Test;
import vn.demo.nike.features.export.core.OrderReceiptFormatter;
import vn.demo.nike.features.export.core.OrderReceiptPdfService;
import vn.demo.nike.features.order.entity.Order;
import vn.demo.nike.features.order.entity.OrderItem;

import java.math.BigDecimal;
import java.time.LocalDateTime;

import static org.junit.jupiter.api.Assertions.assertEquals;

class OrderReceiptFormatterTest {

    private final OrderReceiptFormatter formatter = new OrderReceiptFormatter();

    @Test
    void formatsOrderCodeCurrencyAddressAndFallbacks() {
        assertEquals("#NK-000042", OrderReceiptFormatter.formatOrderCode(42L));
        assertEquals("#NK-000042", OrderReceiptPdfService.formatOrderCode(42L));
        assertEquals("#NK-000000", OrderReceiptFormatter.formatOrderCode(null));

        assertEquals("2.223.200 ₫", formatter.formatVnd(new BigDecimal("2223200")));
        assertEquals("0 ₫", formatter.formatVnd(null));
        assertEquals("Miễn phí", formatter.formatShippingCost(null));
        assertEquals("Miễn phí", formatter.formatShippingCost(BigDecimal.ZERO));
        assertEquals("30.000 ₫", formatter.formatShippingCost(new BigDecimal("30000")));

        Order order = Order.builder()
                .shippingLine1("123 Lê Lợi")
                .shippingLine2("   ")
                .shippingCity("Quận 1")
                .shippingProvince("TP. HCM")
                .shippingCountry("Việt Nam")
                .build();
        order.setCreateDate(LocalDateTime.of(2026, 6, 15, 14, 5));

        assertEquals("123 Lê Lợi, Quận 1, TP. HCM, Việt Nam", formatter.formatAddress(order));
        assertEquals("15/06/2026 14:05", formatter.formatCreatedDate(order));
        assertEquals("COD", formatter.formatPaymentMethod(order));
        assertEquals("STANDARD", formatter.formatShippingMethod(order));

        OrderItem item = OrderItem.builder().color("Black").size("42").build();
        assertEquals("Black · Size 42", formatter.formatColorSize(item));
        assertEquals("", formatter.safe(null));
    }
}
