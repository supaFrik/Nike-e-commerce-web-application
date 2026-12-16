package vn.demo.nike.features.export.core;

import org.springframework.stereotype.Component;
import vn.demo.nike.features.order.entity.Order;
import vn.demo.nike.features.order.entity.OrderItem;
import vn.demo.nike.features.order.service.OrderDisplayFormatter;

import java.math.BigDecimal;
import java.text.DecimalFormat;
import java.text.DecimalFormatSymbols;
import java.time.format.DateTimeFormatter;
import java.util.Locale;

@Component
public class OrderReceiptFormatter {

    private static final DateTimeFormatter DATE_FORMATTER = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");

    public static String formatOrderCode(Long orderId) {
        return orderId != null ? String.format("#NK-%06d", orderId) : "#NK-000000";
    }

    public String formatCreatedDate(Order order) {
        return order.getCreateDate() != null ? order.getCreateDate().format(DATE_FORMATTER) : "";
    }

    public String formatStatus(Order order) {
        return OrderDisplayFormatter.formatAdminOrderStatus(order.getOrderStatus());
    }

    public String formatPaymentMethod(Order order) {
        return order.getPaymentMethod() != null ? order.getPaymentMethod().name() : "COD";
    }

    public String formatShippingMethod(Order order) {
        return order.getShippingMethod() != null ? order.getShippingMethod().name() : "STANDARD";
    }

    public String formatAddress(Order order) {
        StringBuilder sb = new StringBuilder();
        appendPart(sb, order.getShippingLine1());
        appendPart(sb, order.getShippingLine2());
        appendPart(sb, order.getShippingCity());
        appendPart(sb, order.getShippingProvince());
        appendPart(sb, order.getShippingCountry());
        return sb.toString();
    }

    public String formatVnd(BigDecimal amount) {
        BigDecimal safeAmount = amount != null ? amount : BigDecimal.ZERO;
        DecimalFormatSymbols symbols = new DecimalFormatSymbols(Locale.forLanguageTag("vi-VN"));
        symbols.setGroupingSeparator('.');
        DecimalFormat df = new DecimalFormat("#,##0", symbols);
        return df.format(safeAmount) + " ₫";
    }

    public String formatShippingCost(BigDecimal shippingCost) {
        return (shippingCost == null || shippingCost.compareTo(BigDecimal.ZERO) == 0)
                ? "Miễn phí"
                : formatVnd(shippingCost);
    }

    public String formatColorSize(OrderItem item) {
        return String.format("%s · Size %s", safe(item.getColor()), safe(item.getSize()));
    }

    public String safe(String value) {
        return value != null ? value : "";
    }

    private void appendPart(StringBuilder sb, String part) {
        if (part != null && !part.isBlank()) {
            if (!sb.isEmpty()) {
                sb.append(", ");
            }
            sb.append(part.trim());
        }
    }
}
