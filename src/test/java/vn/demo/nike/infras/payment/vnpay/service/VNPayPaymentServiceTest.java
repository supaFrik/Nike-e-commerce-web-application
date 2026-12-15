package vn.demo.nike.infras.payment.vnpay.service;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import vn.demo.nike.features.catalog.cart.repository.CartItemRepository;
import vn.demo.nike.features.catalog.product.service.ProductInventoryService;
import vn.demo.nike.features.order.entity.Order;
import vn.demo.nike.features.order.entity.OrderItem;
import vn.demo.nike.features.order.enums.OrderStatus;
import vn.demo.nike.features.order.repository.OrderRepository;
import vn.demo.nike.features.user.entity.User;
import vn.demo.nike.infras.payment.vnpay.config.VNPayProperties;
import vn.demo.nike.infras.payment.vnpay.dto.VNPayIpnResponse;
import vn.demo.nike.infras.payment.common.entity.PaymentTransaction;
import vn.demo.nike.infras.payment.common.enums.PaymentMethod;
import vn.demo.nike.infras.payment.common.enums.PaymentStatus;
import vn.demo.nike.infras.payment.common.repository.PaymentTransactionRepository;

import java.math.BigDecimal;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class VNPayPaymentServiceTest {

    @Mock private VNPaySignatureService vnPaySignatureService;
    @Mock private PaymentTransactionRepository paymentTransactionRepository;
    @Mock private OrderRepository orderRepository;
    @Mock private ProductInventoryService productInventoryService;
    @Mock private CartItemRepository cartItemRepository;

    private VNPayProperties properties;
    private VNPayPaymentService vnPayPaymentService;

    @BeforeEach
    void setUp() {
        properties = new VNPayProperties();
        properties.setTmnCode("TMNCODE1");
        properties.setHashSecret("SECRET_KEY_1234567890123456789012");
        properties.setPayUrl("https://sandbox.vnpayment.vn/paymentv2/vpcpay.html");
        properties.setReturnUrl("http://localhost:8080/api/payments/vnpay/return");

        vnPayPaymentService = new VNPayPaymentService(
                properties,
                vnPaySignatureService,
                paymentTransactionRepository,
                orderRepository,
                productInventoryService,
                cartItemRepository
        );
    }

    @Test
    void handleIpn_returns97WhenSignatureInvalid() {
        when(vnPaySignatureService.hmacSHA512(anyString(), anyString())).thenReturn("expected-hash");

        VNPayIpnResponse response = vnPayPaymentService.handleIpn(Map.of(
                "vnp_TxnRef", "ORD1T123",
                "vnp_SecureHash", "wrong-hash"
        ));

        assertEquals("97", response.getRspCode());
        verifyNoInteractions(paymentTransactionRepository, productInventoryService);
    }

    @Test
    void handleIpn_deductsStockAndClearsCartWhenPaymentSucceeds() {
        when(vnPaySignatureService.hmacSHA512(anyString(), anyString())).thenReturn("valid-hash");

        User user = new User();
        user.setId(5L);
        OrderItem item = new OrderItem();
        item.setVariantId(77L);
        item.setQuantity(2);

        Order order = new Order();
        order.setId(10L);
        order.setUser(user);
        order.setPaymentMethod(PaymentMethod.VNPAY);
        order.setOrderStatus(OrderStatus.PENDING_PAYMENT);
        order.setItems(List.of(item));

        PaymentTransaction tx = PaymentTransaction.builder()
                .order(order)
                .txnRef("ORD10T12345678")
                .amount(BigDecimal.valueOf(250000))
                .status(PaymentStatus.PENDING)
                .ipnProcessed(false)
                .build();

        when(paymentTransactionRepository.findByTxnRefForUpdate("ORD10T12345678"))
                .thenReturn(Optional.of(tx));

        Map<String, String> params = new HashMap<>();
        params.put("vnp_TxnRef", "ORD10T12345678");
        params.put("vnp_Amount", "25000000");
        params.put("vnp_ResponseCode", "00");
        params.put("vnp_TransactionStatus", "00");
        params.put("vnp_TransactionNo", "14567890");
        params.put("vnp_BankCode", "NCB");
        params.put("vnp_PayDate", "20261203190000");
        params.put("vnp_SecureHash", "valid-hash");

        VNPayIpnResponse response = vnPayPaymentService.handleIpn(params);

        assertEquals("00", response.getRspCode());
        assertEquals(OrderStatus.PROCESSING, order.getOrderStatus());
        assertEquals(PaymentStatus.SUCCESS, tx.getStatus());
        assertTrue(tx.isIpnProcessed());
        verify(productInventoryService).deductVariantStockForOrder(77L, 2, 10L, OrderStatus.PENDING_PAYMENT);
        verify(cartItemRepository).deleteByUser_IdAndVariant_IdIn(5L, List.of(77L));
        verify(paymentTransactionRepository).save(tx);
        verify(orderRepository).save(order);
    }
}
