package vn.demo.nike.features.order.service;

import org.junit.jupiter.api.Test;
import vn.demo.nike.features.catalog.product.enums.ProductStatus;
import vn.demo.nike.features.order.enums.OrderStatus;
import vn.demo.nike.features.order.enums.ShippingMethod;
import vn.demo.nike.infras.payment.common.entity.PaymentTransaction;
import vn.demo.nike.infras.payment.common.enums.PaymentMethod;
import vn.demo.nike.infras.payment.common.enums.PaymentStatus;

import static org.junit.jupiter.api.Assertions.assertEquals;

class OrderDisplayFormatterTest {

    @Test
    void formatCustomerOrderStatus_handlesAllValuesAndNull() {
        assertEquals("Unknown", OrderDisplayFormatter.formatCustomerOrderStatus(null));
        assertEquals("Đang chờ thanh toán", OrderDisplayFormatter.formatCustomerOrderStatus(OrderStatus.PENDING_PAYMENT));
        assertEquals("Đang chờ thanh toán", OrderDisplayFormatter.formatCustomerOrderStatus(OrderStatus.PAYMENT_FAILED));
        assertEquals("Đã thanh toán", OrderDisplayFormatter.formatCustomerOrderStatus(OrderStatus.PAID));
        assertEquals("Đang chờ xử lý đơn hàng", OrderDisplayFormatter.formatCustomerOrderStatus(OrderStatus.PROCESSING));
        assertEquals("Đang giao", OrderDisplayFormatter.formatCustomerOrderStatus(OrderStatus.SHIPPING));
        assertEquals("Đã được giao", OrderDisplayFormatter.formatCustomerOrderStatus(OrderStatus.DELIVERED));
        assertEquals("Đã hủy", OrderDisplayFormatter.formatCustomerOrderStatus(OrderStatus.CANCELLED));
    }

    @Test
    void formatAdminOrderStatus_handlesAllValuesAndNull() {
        assertEquals("Chưa xác định", OrderDisplayFormatter.formatAdminOrderStatus(null));
        assertEquals("Chờ thanh toán", OrderDisplayFormatter.formatAdminOrderStatus(OrderStatus.PENDING_PAYMENT));
        assertEquals("Thanh toán thất bại", OrderDisplayFormatter.formatAdminOrderStatus(OrderStatus.PAYMENT_FAILED));
        assertEquals("Đã thanh toán", OrderDisplayFormatter.formatAdminOrderStatus(OrderStatus.PAID));
        assertEquals("Đang xử lý", OrderDisplayFormatter.formatAdminOrderStatus(OrderStatus.PROCESSING));
        assertEquals("Đang giao hàng", OrderDisplayFormatter.formatAdminOrderStatus(OrderStatus.SHIPPING));
        assertEquals("Đã giao thành công", OrderDisplayFormatter.formatAdminOrderStatus(OrderStatus.DELIVERED));
        assertEquals("Đã hủy", OrderDisplayFormatter.formatAdminOrderStatus(OrderStatus.CANCELLED));
    }

    @Test
    void formatPaymentAndShippingLabels_handlesAllValuesAndNull() {
        assertEquals("Unknown", OrderDisplayFormatter.formatCustomerPaymentMethod(null));
        assertEquals("VNPay", OrderDisplayFormatter.formatCustomerPaymentMethod(PaymentMethod.VNPAY));
        assertEquals("COD", OrderDisplayFormatter.formatCustomerPaymentMethod(PaymentMethod.COD));

        assertEquals("COD", OrderDisplayFormatter.formatAdminPaymentMethod(null));
        assertEquals("Thanh toán khi nhận hàng (COD)", OrderDisplayFormatter.formatAdminPaymentMethod(PaymentMethod.COD));
        assertEquals("Cổng thanh toán VNPay", OrderDisplayFormatter.formatAdminPaymentMethod(PaymentMethod.VNPAY));

        assertEquals("Tiêu chuẩn", OrderDisplayFormatter.formatAdminShippingMethod(null));
        assertEquals("Giao hỏa tốc", OrderDisplayFormatter.formatAdminShippingMethod(ShippingMethod.EXPRESS));
    }

    @Test
    void formatPaymentTransactionStatus_handlesNullAndStatuses() {
        assertEquals("Đang chờ", OrderDisplayFormatter.formatPaymentTransactionStatus(null));
        PaymentTransaction tx = new PaymentTransaction();
        tx.setStatus(PaymentStatus.SUCCESS);
        assertEquals("Đã thanh toán", OrderDisplayFormatter.formatPaymentTransactionStatus(tx));
        tx.setStatus(PaymentStatus.EXPIRED);
        assertEquals("Đã hết thời gian", OrderDisplayFormatter.formatPaymentTransactionStatus(tx));
    }

    @Test
    void formatProductStatus_handlesNullAndAllValues() {
        assertEquals("Chưa rõ", OrderDisplayFormatter.formatProductStatus(null));
        assertEquals("Đang bán", OrderDisplayFormatter.formatProductStatus(ProductStatus.ACTIVE));
        assertEquals("Sắp hết hàng", OrderDisplayFormatter.formatProductStatus(ProductStatus.FEW_LEFT));
        assertEquals("Hết hàng", OrderDisplayFormatter.formatProductStatus(ProductStatus.OUT_OF_STOCK));
    }
}
