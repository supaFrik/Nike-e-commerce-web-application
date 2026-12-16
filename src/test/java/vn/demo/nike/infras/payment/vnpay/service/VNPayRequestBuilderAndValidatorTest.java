package vn.demo.nike.infras.payment.vnpay.service;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.mock.web.MockHttpServletRequest;
import vn.demo.nike.features.order.entity.Order;
import vn.demo.nike.infras.payment.common.entity.PaymentTransaction;
import vn.demo.nike.infras.payment.vnpay.config.VNPayProperties;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.Map;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class VNPayRequestBuilderAndValidatorTest {

    @Mock
    private VNPaySignatureService signatureService;

    private VNPayProperties properties;
    private VNPayRequestBuilder requestBuilder;
    private VNPayCallbackValidator callbackValidator;

    @BeforeEach
    void setUp() {
        properties = new VNPayProperties();
        properties.setTmnCode("TMNCODE1");
        properties.setHashSecret("SECRET_KEY_1234567890");
        properties.setPayUrl("https://sandbox.vnpayment.vn/paymentv2/vpcpay.html");
        properties.setReturnUrl("http://localhost:8080/api/payments/vnpay/return");

        requestBuilder = new VNPayRequestBuilder(properties, signatureService);
        callbackValidator = new VNPayCallbackValidator(properties, signatureService);
    }

    @Test
    void validateGatewayConfiguration_throwsWhenRequiredPropertyMissing() {
        assertDoesNotThrow(() -> requestBuilder.validateGatewayConfiguration());

        properties.setHashSecret("  ");
        IllegalStateException ex = assertThrows(IllegalStateException.class,
                () -> requestBuilder.validateGatewayConfiguration());
        assertEquals("VNPay hashSecret is missing", ex.getMessage());
    }

    @Test
    void buildPaymentParamsAndSignedUrl_formatsAmountsNormalizesIpv6AndSignsSortedQuery() {
        Order order = new Order();
        order.setId(55L);
        order.setTotal(new BigDecimal("150000"));

        MockHttpServletRequest request = new MockHttpServletRequest();
        request.setParameter("language", "en");
        request.setParameter("bankCode", "NCB");

        when(signatureService.getIpAddress(request)).thenReturn("0:0:0:0:0:0:0:1");
        when(signatureService.hmacSHA512(eq("SECRET_KEY_1234567890"), anyString())).thenReturn("signed-hash");

        LocalDateTime createdAt = LocalDateTime.of(2026, 12, 16, 10, 30, 0);
        LocalDateTime expireAt = createdAt.plusMinutes(15);

        Map<String, String> params = requestBuilder.buildPaymentParams(
                order, "ORD55T12345678", request, createdAt, expireAt
        );

        assertEquals("15000000", params.get("vnp_Amount"));
        assertEquals("en", params.get("vnp_Locale"));
        assertEquals("NCB", params.get("vnp_BankCode"));
        assertEquals("127.0.0.1", params.get("vnp_IpAddr"));
        assertEquals("20261216103000", params.get("vnp_CreateDate"));
        assertEquals("20261216104500", params.get("vnp_ExpireDate"));

        String signedUrl = requestBuilder.buildSignedPaymentUrl(params);
        assertTrue(signedUrl.startsWith(properties.getPayUrl() + "?"));
        assertTrue(signedUrl.endsWith("&vnp_SecureHash=signed-hash"));
    }

    @Test
    void callbackValidator_stripsSignatureFieldsAndValidatesSignatureAndAmount() {
        Map<String, String> params = Map.of(
                "vnp_TxnRef", "ORD55T12345678",
                "vnp_Amount", "15000000",
                "vnp_SecureHash", "expected-sig",
                "vnp_SecureHashType", "HMACSHA512"
        );

        Map<String, String> stripped = callbackValidator.copyAndStripSignatureFields(params);
        assertFalse(stripped.containsKey("vnp_SecureHash"));
        assertFalse(stripped.containsKey("vnp_SecureHashType"));

        when(signatureService.hmacSHA512("SECRET_KEY_1234567890", "vnp_Amount=15000000&vnp_TxnRef=ORD55T12345678"))
                .thenReturn("expected-sig");
        assertTrue(callbackValidator.isSignatureValid(params));

        PaymentTransaction tx = PaymentTransaction.builder()
                .amount(new BigDecimal("150000"))
                .build();
        assertTrue(callbackValidator.isGatewayAmountValid(tx, "15000000"));
        assertFalse(callbackValidator.isGatewayAmountValid(tx, "150000"));
        assertFalse(callbackValidator.isGatewayAmountValid(tx, "invalid"));
        assertTrue(callbackValidator.isGatewaySuccess("00", "00"));
        assertFalse(callbackValidator.isGatewaySuccess("24", "00"));
    }
}
