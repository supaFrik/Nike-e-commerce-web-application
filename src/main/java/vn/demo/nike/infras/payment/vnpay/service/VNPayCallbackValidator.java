package vn.demo.nike.infras.payment.vnpay.service;

import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Component;
import vn.demo.nike.infras.payment.common.entity.PaymentTransaction;
import vn.demo.nike.infras.payment.vnpay.config.VNPayProperties;

import java.util.HashMap;
import java.util.Map;
import java.util.Objects;

/**
 * Validates incoming VNPay return and IPN callbacks (signature, amount, and gateway result codes).
 */
@Component
@RequiredArgsConstructor
public class VNPayCallbackValidator {

    private final VNPayProperties vnPayProperties;
    private final VNPaySignatureService vnPaySignatureService;

    public Map<String, String> copyAndStripSignatureFields(Map<String, String> params) {
        Map<String, String> fields = new HashMap<>(params);
        fields.remove("vnp_SecureHash");
        fields.remove("vnp_SecureHashType");
        return fields;
    }

    public boolean isSignatureValid(Map<String, String> params) {
        if (params == null) {
            return false;
        }
        String secureHash = params.get("vnp_SecureHash");
        Map<String, String> fields = copyAndStripSignatureFields(params);
        String hashData = VNPayRequestBuilder.buildHashData(fields);
        String calculatedHash = vnPaySignatureService.hmacSHA512(
                vnPayProperties.getHashSecret(),
                hashData
        );
        return secureHash != null && Objects.equals(calculatedHash, secureHash);
    }

    public boolean isGatewayAmountValid(PaymentTransaction transaction, String amountRaw) {
        if (transaction == null || transaction.getAmount() == null || amountRaw == null || amountRaw.isBlank()) {
            return false;
        }

        try {
            long gatewayAmount = Long.parseLong(amountRaw);
            long expectedAmount = transaction.getAmount().longValueExact() * 100L;
            return gatewayAmount == expectedAmount;
        } catch (ArithmeticException | NumberFormatException ex) {
            return false;
        }
    }

    public boolean isGatewaySuccess(String responseCode, String transactionStatus) {
        return "00".equals(responseCode) && "00".equals(transactionStatus);
    }
}
