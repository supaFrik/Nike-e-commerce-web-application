package vn.demo.nike.infras.payment.sepay.service;

import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.demo.nike.features.catalog.cart.repository.CartItemRepository;
import vn.demo.nike.features.catalog.product.service.ProductInventoryService;
import vn.demo.nike.features.order.entity.Order;
import vn.demo.nike.features.order.entity.OrderItem;
import vn.demo.nike.features.order.enums.OrderStatus;
import vn.demo.nike.features.order.repository.OrderRepository;
import vn.demo.nike.infras.payment.common.entity.PaymentTransaction;
import vn.demo.nike.infras.payment.common.enums.PaymentMethod;
import vn.demo.nike.infras.payment.common.enums.PaymentProvider;
import vn.demo.nike.infras.payment.common.enums.PaymentStatus;
import vn.demo.nike.infras.payment.common.repository.PaymentTransactionRepository;
import vn.demo.nike.infras.payment.sepay.config.SepayProperties;
import vn.demo.nike.infras.payment.sepay.dto.SepayWebhookPayload;
import vn.demo.nike.infras.payment.sepay.entity.SepayWebhookEvent;
import vn.demo.nike.infras.payment.sepay.repository.SepayWebhookEventRepository;

import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;
import java.math.BigDecimal;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.time.Instant;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.HexFormat;
import java.util.List;
import java.util.Objects;
import java.util.Optional;

@Slf4j
@Service
@RequiredArgsConstructor
public class SepayWebhookService {

    private static final long MAX_TIMESTAMP_DRIFT_SECONDS = 300;
    private static final DateTimeFormatter SEPAY_DATE_FORMAT = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss");

    private final SepayProperties sepayProperties;
    private final ObjectMapper objectMapper;
    private final SepayWebhookEventRepository sepayWebhookEventRepository;
    private final OrderRepository orderRepository;
    private final PaymentTransactionRepository paymentTransactionRepository;
    private final ProductInventoryService productInventoryService;
    private final CartItemRepository cartItemRepository;

    public boolean verifyHmac(String rawBody, String timestamp, String signature) {
        String secret = sepayProperties.getWebhookSecret();
        if (secret == null || secret.isBlank() || rawBody == null || timestamp == null || signature == null) {
            return false;
        }

        long ts;
        try {
            ts = Long.parseLong(timestamp.trim());
        } catch (NumberFormatException ex) {
            return false;
        }

        if (Math.abs(Instant.now().getEpochSecond() - ts) > MAX_TIMESTAMP_DRIFT_SECONDS) {
            return false;
        }

        try {
            Mac mac = Mac.getInstance("HmacSHA256");
            mac.init(new SecretKeySpec(secret.getBytes(StandardCharsets.UTF_8), "HmacSHA256"));
            byte[] hash = mac.doFinal((timestamp.trim() + "." + rawBody).getBytes(StandardCharsets.UTF_8));
            String expected = "sha256=" + HexFormat.of().formatHex(hash);

            return MessageDigest.isEqual(
                    expected.getBytes(StandardCharsets.UTF_8),
                    signature.trim().getBytes(StandardCharsets.UTF_8)
            );
        } catch (Exception ex) {
            log.error("Failed to verify SePay HMAC signature", ex);
            return false;
        }
    }

    @Transactional
    public boolean processWebhook(String rawBody) {
        SepayWebhookPayload payload = parsePayload(rawBody);
        if (payload == null || payload.getId() == null) {
            return false;
        }

        Optional<SepayWebhookEvent> existing = sepayWebhookEventRepository.findBySepayId(payload.getId());
        if (existing.isPresent()) {
            log.info("Duplicate SePay webhook id={}, returning stored verdict={}", payload.getId(), existing.get().getVerdict());
            return Boolean.TRUE.equals(existing.get().getVerdict());
        }

        BigDecimal transferAmount = payload.getTransferAmount() != null ? payload.getTransferAmount() : BigDecimal.ZERO;

        if (!"in".equalsIgnoreCase(payload.getTransferType())) {
            saveEvent(payload, null, transferAmount, false, rawBody);
            return false;
        }

        String expectedAcc = sepayProperties.getAccountNumber();
        if (expectedAcc != null && !expectedAcc.isBlank()
                && !expectedAcc.trim().equals(trimToNull(payload.getAccountNumber()))) {
            saveEvent(payload, null, transferAmount, false, rawBody);
            return false;
        }

        Long orderId = extractOrderIdFromCode(payload.getCode());
        if (orderId == null) {
            saveEvent(payload, null, transferAmount, false, rawBody);
            return false;
        }

        Order order = orderRepository.findWithDetailsById(orderId).orElse(null);
        if (order == null
                || order.getPaymentMethod() != PaymentMethod.SEPAY
                || order.getOrderStatus() != OrderStatus.PENDING_PAYMENT
                || transferAmount.compareTo(order.getTotal()) != 0) {
            saveEvent(payload, order != null ? order.getId() : orderId, transferAmount, false, rawBody);
            return false;
        }

        deductStock(order);
        clearPurchasedCartItems(order);

        order.setOrderStatus(OrderStatus.PROCESSING);
        order.setStatusUpdatedAt(LocalDateTime.now());
        orderRepository.save(order);

        paymentTransactionRepository.save(PaymentTransaction.builder()
                .order(order)
                .provider(PaymentProvider.SEPAY)
                .txnRef("SEPAY-" + payload.getId())
                .amount(transferAmount)
                .status(PaymentStatus.SUCCESS)
                .bankCode(truncate(payload.getGateway(), 20))
                .transactionNo(truncate(payload.getReferenceCode(), 20))
                .payDate(parseTransactionDate(payload.getTransactionDate()))
                .ipnProcessed(true)
                .rawResponsePayload(rawBody)
                .build());

        saveEvent(payload, order.getId(), transferAmount, true, rawBody);
        log.info("SePay payment verified sepayId={} orderId={}", payload.getId(), order.getId());
        return true;
    }

    private SepayWebhookPayload parsePayload(String rawBody) {
        try {
            return objectMapper.readValue(rawBody, SepayWebhookPayload.class);
        } catch (Exception ex) {
            log.warn("Invalid SePay webhook JSON payload");
            return null;
        }
    }

    private Long extractOrderIdFromCode(String code) {
        String cleanCode = trimToNull(code);
        String prefix = trimToNull(sepayProperties.getPaymentPrefix());
        if (cleanCode == null || prefix == null) {
            return null;
        }
        if (!cleanCode.toUpperCase().startsWith(prefix.toUpperCase())) {
            return null;
        }
        String digits = cleanCode.substring(prefix.length());
        if (digits.isEmpty() || !digits.chars().allMatch(Character::isDigit)) {
            return null;
        }
        try {
            return Long.parseLong(digits);
        } catch (NumberFormatException ex) {
            return null;
        }
    }

    private void deductStock(Order order) {
        for (OrderItem item : order.getItems()) {
            productInventoryService.deductVariantStockForOrder(
                    item.getVariantId(),
                    item.getQuantity(),
                    order.getId(),
                    order.getOrderStatus()
            );
        }
    }

    private void clearPurchasedCartItems(Order order) {
        Long userId = order.getUser().getId();
        List<Long> variantIds = order.getItems().stream()
                .map(OrderItem::getVariantId)
                .filter(Objects::nonNull)
                .distinct()
                .toList();

        if (!variantIds.isEmpty()) {
            cartItemRepository.deleteByUser_IdAndVariant_IdIn(userId, variantIds);
        }
    }

    private void saveEvent(SepayWebhookPayload payload, Long orderId, BigDecimal amount, boolean verdict, String rawBody) {
        sepayWebhookEventRepository.save(SepayWebhookEvent.builder()
                .sepayId(payload.getId())
                .orderId(orderId)
                .code(truncate(trimToNull(payload.getCode()), 50))
                .referenceCode(truncate(trimToNull(payload.getReferenceCode()), 100))
                .transferAmount(amount)
                .verdict(verdict)
                .rawPayload(rawBody)
                .createdAt(LocalDateTime.now())
                .build());
    }

    private LocalDateTime parseTransactionDate(String dateStr) {
        String clean = trimToNull(dateStr);
        if (clean == null) {
            return LocalDateTime.now();
        }
        try {
            return LocalDateTime.parse(clean, SEPAY_DATE_FORMAT);
        } catch (Exception ex) {
            return LocalDateTime.now();
        }
    }

    private String trimToNull(String value) {
        if (value == null) {
            return null;
        }
        String trimmed = value.trim();
        return trimmed.isEmpty() ? null : trimmed;
    }

    private String truncate(String value, int maxLen) {
        if (value == null) {
            return null;
        }
        return value.length() <= maxLen ? value : value.substring(0, maxLen);
    }
}
