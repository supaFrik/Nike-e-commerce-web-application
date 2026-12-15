package vn.demo.nike.features.order.service;

import vn.demo.nike.features.catalog.product.enums.ProductStatus;
import vn.demo.nike.features.order.enums.OrderStatus;
import vn.demo.nike.features.order.enums.ShippingMethod;
import vn.demo.nike.infras.payment.common.entity.PaymentTransaction;
import vn.demo.nike.infras.payment.common.enums.PaymentMethod;

/**
 * Shared display-label formatter for order, payment, shipping, and product statuses.
 */
public final class OrderDisplayFormatter {

    private OrderDisplayFormatter() {
    }

    public static String formatCustomerOrderStatus(OrderStatus orderStatus) {
        if (orderStatus == null) {
            return "Unknown";
        }
        return switch (orderStatus) {
            case PENDING_PAYMENT, PAYMENT_FAILED -> "Đang chờ thanh toán";
            case PAID -> "Đã thanh toán";
            case PROCESSING -> "Đang chờ xử lý đơn hàng";
            case SHIPPING -> "Đang giao";
            case DELIVERED -> "Đã được giao";
            case CANCELLED -> "Đã hủy";
        };
    }

    public static String formatAdminOrderStatus(OrderStatus status) {
        if (status == null) {
            return "Chưa xác định";
        }
        return switch (status) {
            case PENDING_PAYMENT -> "Chờ thanh toán";
            case PAID -> "Đã thanh toán";
            case PAYMENT_FAILED -> "Thanh toán thất bại";
            case PROCESSING -> "Đang xử lý";
            case SHIPPING -> "Đang giao hàng";
            case DELIVERED -> "Đã giao thành công";
            case CANCELLED -> "Đã hủy";
        };
    }

    public static String formatCustomerPaymentMethod(PaymentMethod paymentMethod) {
        if (paymentMethod == null) {
            return "Unknown";
        }
        return switch (paymentMethod) {
            case COD -> "COD";
            case VNPAY -> "VNPay";
            case SEPAY -> "SePay";
            case CARD -> "Thẻ tín dụng / Ghi nợ";
            case PAYPAL -> "PayPal";
        };
    }

    public static String formatAdminPaymentMethod(PaymentMethod method) {
        if (method == null) {
            return "COD";
        }
        return switch (method) {
            case COD -> "Thanh toán khi nhận hàng (COD)";
            case VNPAY -> "Cổng thanh toán VNPay";
            case SEPAY -> "Cổng thanh toán SePay";
            case CARD -> "Thẻ tín dụng / Ghi nợ";
            case PAYPAL -> "PayPal";
        };
    }

    public static String formatAdminShippingMethod(ShippingMethod method) {
        if (method == null) {
            return "Tiêu chuẩn";
        }
        return switch (method) {
            case STANDARD -> "Giao tiêu chuẩn";
            case EXPRESS -> "Giao hỏa tốc";
            case PICKUP -> "Nhận tại cửa hàng";
        };
    }

    public static String formatPaymentTransactionStatus(PaymentTransaction paymentTransaction) {
        if (paymentTransaction == null || paymentTransaction.getStatus() == null) {
            return "Đang chờ";
        }
        return switch (paymentTransaction.getStatus()) {
            case INIT -> "Đang khởi tạo";
            case PENDING -> "Đang chờ";
            case SUCCESS -> "Đã thanh toán";
            case FAILED -> "Thất bại";
            case CANCELLED -> "Đã hủy";
            case EXPIRED -> "Đã hết thời gian";
        };
    }

    public static String formatProductStatus(ProductStatus status) {
        if (status == null) {
            return "Chưa rõ";
        }
        return switch (status) {
            case ACTIVE -> "Đang bán";
            case DRAFT -> "Nháp";
            case FEW_LEFT -> "Sắp hết hàng";
            case OUT_OF_STOCK -> "Hết hàng";
            case DISCONTINUED -> "Ngừng kinh doanh";
        };
    }
}
