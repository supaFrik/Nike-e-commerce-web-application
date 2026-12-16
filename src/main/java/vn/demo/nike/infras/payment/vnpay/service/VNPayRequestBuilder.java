package vn.demo.nike.infras.payment.vnpay.service;

import jakarta.servlet.http.HttpServletRequest;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Component;
import vn.demo.nike.features.order.entity.Order;
import vn.demo.nike.infras.payment.vnpay.config.VNPayProperties;
import vn.demo.nike.shared.util.StringUtil;

import java.math.BigDecimal;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.time.LocalDateTime;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * Builds and signs VNPay payment gateway request parameters and handles VNPay date/IP formatting.
 */
@Component
@RequiredArgsConstructor
public class VNPayRequestBuilder {

    private static final int SAFE_AUDIT_TEXT_LENGTH = 240;
    private static final ZoneId VNPAY_ZONE = ZoneId.of("Asia/Ho_Chi_Minh");
    private static final DateTimeFormatter VNPAY_DATE_FORMATTER = DateTimeFormatter.ofPattern("yyyyMMddHHmmss");

    private final VNPayProperties vnPayProperties;
    private final VNPaySignatureService vnPaySignatureService;

    public void validateGatewayConfiguration() {
        if (StringUtil.trimToNull(vnPayProperties.getTmnCode()) == null) {
            throw new IllegalStateException("VNPay tmnCode is missing");
        }
        if (StringUtil.trimToNull(vnPayProperties.getHashSecret()) == null) {
            throw new IllegalStateException("VNPay hashSecret is missing");
        }
        if (StringUtil.trimToNull(vnPayProperties.getPayUrl()) == null) {
            throw new IllegalStateException("VNPay payUrl is missing");
        }
        if (StringUtil.trimToNull(vnPayProperties.getReturnUrl()) == null) {
            throw new IllegalStateException("VNPay returnUrl is missing");
        }
    }

    public Map<String, String> buildPaymentParams(Order order,
                                                  String txnRef,
                                                  HttpServletRequest request,
                                                  LocalDateTime createTime,
                                                  LocalDateTime expireTime) {
        long amount = order.getTotal().multiply(new BigDecimal(100)).longValue();

        Map<String, String> params = new HashMap<>();
        params.put("vnp_Version", "2.1.0");
        params.put("vnp_Command", "pay");
        params.put("vnp_TmnCode", vnPayProperties.getTmnCode());
        params.put("vnp_Amount", String.valueOf(amount));
        params.put("vnp_CurrCode", "VND");

        params.put("vnp_TxnRef", txnRef);
        params.put("vnp_OrderInfo", "Thanh toan don hang " + order.getId());
        params.put("vnp_OrderType", "200000");

        params.put("vnp_Locale", resolveLocale(request.getParameter("language")));

        String bankCode = StringUtil.trimToNull(request.getParameter("bankCode"));
        if (bankCode != null) {
            params.put("vnp_BankCode", bankCode);
        }

        params.put("vnp_ReturnUrl", vnPayProperties.getReturnUrl());
        params.put("vnp_IpAddr", resolveClientIpAddress(request));
        params.put("vnp_CreateDate", formatVnPayDate(createTime));
        params.put("vnp_ExpireDate", formatVnPayDate(expireTime));

        return params;
    }

    public String buildSignedPaymentUrl(Map<String, String> params) {
        String hashData = buildHashData(params);
        String query = buildEncodedQuery(params);

        String secureHash = vnPaySignatureService.hmacSHA512(
                vnPayProperties.getHashSecret(),
                hashData
        );

        return vnPayProperties.getPayUrl()
                + "?" + query
                + "&vnp_SecureHash=" + secureHash;
    }

    public String generateTxnRef(Long orderId) {
        return "ORD" + orderId + "T" + vnPaySignatureService.getRandomNumber(8);
    }

    public String resolveClientIpAddress(HttpServletRequest request) {
        return normalizeGatewayIpAddress(vnPaySignatureService.getIpAddress(request));
    }

    public LocalDateTime currentVnPayTime() {
        return LocalDateTime.now(VNPAY_ZONE);
    }

    public String formatVnPayDate(LocalDateTime dateTime) {
        return dateTime.format(VNPAY_DATE_FORMATTER);
    }

    public LocalDateTime parseVnPayDate(String raw) {
        if (raw == null || raw.isBlank()) {
            return null;
        }
        return LocalDateTime.parse(raw, VNPAY_DATE_FORMATTER);
    }

    public String normalizeGatewayIpAddress(String ipAddress) {
        String normalized = StringUtil.trimToNull(ipAddress);
        if (normalized == null) {
            return "127.0.0.1";
        }
        if ("0:0:0:0:0:0:0:1".equals(normalized) || "::1".equals(normalized)) {
            return "127.0.0.1";
        }
        return normalized;
    }

    public String toSafeAuditText(String value) {
        String normalized = StringUtil.trimToNull(value);
        if (normalized == null) {
            return null;
        }
        if (normalized.length() <= SAFE_AUDIT_TEXT_LENGTH) {
            return normalized;
        }
        return normalized.substring(0, SAFE_AUDIT_TEXT_LENGTH);
    }

    public static String buildHashData(Map<String, String> params) {
        return buildSortedQuery(params, false);
    }

    public static String buildEncodedQuery(Map<String, String> params) {
        return buildSortedQuery(params, true);
    }

    private String resolveLocale(String language) {
        String normalized = StringUtil.trimToNull(language);
        return normalized == null ? "vn" : normalized;
    }

    private static String buildSortedQuery(Map<String, String> params, boolean encodeKey) {
        List<String> fieldNames = new ArrayList<>(params.keySet());
        Collections.sort(fieldNames);
        StringBuilder out = new StringBuilder();
        for (String fieldName : fieldNames) {
            String fieldValue = params.get(fieldName);
            if (fieldValue == null || fieldValue.isEmpty()) {
                continue;
            }
            if (!out.isEmpty()) {
                out.append('&');
            }
            String key = encodeKey ? URLEncoder.encode(fieldName, StandardCharsets.UTF_8) : fieldName;
            out.append(key).append('=').append(URLEncoder.encode(fieldValue, StandardCharsets.UTF_8));
        }
        return out.toString();
    }
}
