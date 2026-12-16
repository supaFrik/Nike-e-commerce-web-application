package vn.demo.nike.infras.payment.sepay.service;

import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.demo.nike.features.order.entity.Order;
import vn.demo.nike.features.order.enums.OrderStatus;
import vn.demo.nike.features.order.repository.OrderRepository;
import vn.demo.nike.infras.payment.common.entity.PaymentTransaction;
import vn.demo.nike.infras.payment.common.enums.PaymentMethod;
import vn.demo.nike.infras.payment.common.enums.PaymentProvider;
import vn.demo.nike.infras.payment.common.enums.PaymentStatus;
import vn.demo.nike.infras.payment.common.repository.PaymentTransactionRepository;
import vn.demo.nike.infras.payment.common.service.OrderPaymentFinalizer;
import vn.demo.nike.infras.payment.sepay.config.SepayProperties;
import vn.demo.nike.infras.payment.sepay.dto.SepayWebhookPayload;
import vn.demo.nike.infras.payment.sepay.entity.SepayWebhookEvent;
import vn.demo.nike.infras.payment.sepay.repository.SepayWebhookEventRepository;
import vn.demo.nike.shared.util.StringUtil;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.Optional;

@Slf4j
@Service
@RequiredArgsConstructor
public class SepayWebhookService {

    private static final DateTimeFormatter SEPAY_DATE_FORMAT = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss");

    private final SepayProperties sepayProperties;
    private final ObjectMapper objectMapper;
    private final SepayWebhookEventRepository sepayWebhookEventRepository;
    private final OrderRepository orderRepository;
    private final PaymentTransactionRepository paymentTransactionRepository;
    private final OrderPaymentFinalizer orderPaymentFinalizer;
    private final SepaySignatureVerifier sepaySignatureVerifier;
    private final SepayPaymentCodeCodec sepayPaymentCodeCodec;

    public boolean verifyHmac(String rawBody, String timestamp, String signature) {
        return sepaySignatureVerifier.verify(rawBody, timestamp, signature);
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
                && !expectedAcc.trim().equals(StringUtil.trimToNull(payload.getAccountNumber()))) {
            saveEvent(payload, null, transferAmount, false, rawBody);
            return false;
        }

        Long orderId = sepayPaymentCodeCodec.decodeOrderId(payload.getCode());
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

        orderPaymentFinalizer.finalizePaidOrder(order);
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

    private void saveEvent(SepayWebhookPayload payload, Long orderId, BigDecimal amount, boolean verdict, String rawBody) {
        sepayWebhookEventRepository.save(SepayWebhookEvent.builder()
                .sepayId(payload.getId())
                .orderId(orderId)
                .code(truncate(StringUtil.trimToNull(payload.getCode()), 50))
                .referenceCode(truncate(StringUtil.trimToNull(payload.getReferenceCode()), 100))
                .transferAmount(amount)
                .verdict(verdict)
                .rawPayload(rawBody)
                .createdAt(LocalDateTime.now())
                .build());
    }

    private LocalDateTime parseTransactionDate(String dateStr) {
        String clean = StringUtil.trimToNull(dateStr);
        if (clean == null) {
            return LocalDateTime.now();
        }
        try {
            return LocalDateTime.parse(clean, SEPAY_DATE_FORMAT);
        } catch (Exception ex) {
            return LocalDateTime.now();
        }
    }

    private String truncate(String value, int maxLen) {
        if (value == null) {
            return null;
        }
        return value.length() <= maxLen ? value : value.substring(0, maxLen);
    }
}
