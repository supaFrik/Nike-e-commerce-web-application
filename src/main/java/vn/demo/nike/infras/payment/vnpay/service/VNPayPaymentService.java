package vn.demo.nike.infras.payment.vnpay.service;

import jakarta.servlet.http.HttpServletRequest;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.demo.nike.features.catalog.cart.repository.CartItemRepository;
import vn.demo.nike.features.catalog.product.service.ProductInventoryService;
import vn.demo.nike.features.order.entity.Order;
import vn.demo.nike.features.order.enums.OrderStatus;
import vn.demo.nike.features.order.exception.InvalidOrderStateException;
import vn.demo.nike.features.order.exception.OrderIdAndUserIdNotFoundException;
import vn.demo.nike.features.order.repository.OrderRepository;
import vn.demo.nike.infras.payment.common.entity.PaymentTransaction;
import vn.demo.nike.infras.payment.common.enums.PaymentMethod;
import vn.demo.nike.infras.payment.common.enums.PaymentProvider;
import vn.demo.nike.infras.payment.common.enums.PaymentStatus;
import vn.demo.nike.infras.payment.common.exception.InvalidPaymentMethodException;
import vn.demo.nike.infras.payment.common.repository.PaymentTransactionRepository;
import vn.demo.nike.infras.payment.common.service.OrderPaymentFinalizer;
import vn.demo.nike.infras.payment.vnpay.config.VNPayProperties;
import vn.demo.nike.infras.payment.vnpay.dto.VNPayCreatePaymentResponse;
import vn.demo.nike.infras.payment.vnpay.dto.VNPayIpnResponse;
import vn.demo.nike.infras.payment.vnpay.dto.VNPayReturnResponse;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.Map;
import java.util.TreeMap;

import static vn.demo.nike.infras.payment.common.enums.PaymentStatus.PENDING;

@Slf4j
@Service
public class VNPayPaymentService {

    private final PaymentTransactionRepository paymentTransactionRepository;
    private final OrderRepository orderRepository;
    private final OrderPaymentFinalizer orderPaymentFinalizer;
    private final VNPayRequestBuilder vnPayRequestBuilder;
    private final VNPayCallbackValidator vnPayCallbackValidator;

    @Autowired
    public VNPayPaymentService(PaymentTransactionRepository paymentTransactionRepository,
                               OrderRepository orderRepository,
                               OrderPaymentFinalizer orderPaymentFinalizer,
                               VNPayRequestBuilder vnPayRequestBuilder,
                               VNPayCallbackValidator vnPayCallbackValidator) {
        this.paymentTransactionRepository = paymentTransactionRepository;
        this.orderRepository = orderRepository;
        this.orderPaymentFinalizer = orderPaymentFinalizer;
        this.vnPayRequestBuilder = vnPayRequestBuilder;
        this.vnPayCallbackValidator = vnPayCallbackValidator;
    }

    public VNPayPaymentService(VNPayProperties vnPayProperties,
                               VNPaySignatureService vnPaySignatureService,
                               PaymentTransactionRepository paymentTransactionRepository,
                               OrderRepository orderRepository,
                               ProductInventoryService productInventoryService,
                               CartItemRepository cartItemRepository) {
        this(
                paymentTransactionRepository,
                orderRepository,
                new OrderPaymentFinalizer(productInventoryService, cartItemRepository),
                new VNPayRequestBuilder(vnPayProperties, vnPaySignatureService),
                new VNPayCallbackValidator(vnPayProperties, vnPaySignatureService)
        );
    }

    @Transactional
    public VNPayCreatePaymentResponse createPaymentUrl(Long orderId, HttpServletRequest request, Long currentUserId) {
        Order order = loadOrderForVNPay(orderId, currentUserId);
        vnPayRequestBuilder.validateGatewayConfiguration();

        PaymentTransaction transaction = createPendingTransaction(order, request);

        LocalDateTime now = vnPayRequestBuilder.currentVnPayTime();
        LocalDateTime expire = now.plusMinutes(15);
        Map<String, String> params = vnPayRequestBuilder.buildPaymentParams(
                order,
                transaction.getTxnRef(),
                request,
                now,
                expire
        );

        transaction.setExpireDate(expire);
        transaction.setStatus(PENDING);
        transaction.setRawRequestPayload(
                vnPayRequestBuilder.toSafeAuditText(VNPayRequestBuilder.buildEncodedQuery(params))
        );
        paymentTransactionRepository.save(transaction);

        String paymentUrl = vnPayRequestBuilder.buildSignedPaymentUrl(params);
        log.info("VNPay paymentUrl={}", paymentUrl);

        return new VNPayCreatePaymentResponse(
                order.getId(),
                transaction.getTxnRef(),
                paymentUrl
        );
    }

    @Transactional
    public VNPayReturnResponse handleReturn(Map<String, String> params) {
        boolean signatureValid = vnPayCallbackValidator.isSignatureValid(params);

        String txnRef = params.get("vnp_TxnRef");
        String responseCode = params.get("vnp_ResponseCode");
        String transactionStatus = params.get("vnp_TransactionStatus");

        PaymentTransaction txn = paymentTransactionRepository
                .findByTxnRefForUpdate(txnRef)
                .orElse(null);

        Long orderId = (txn != null) ? txn.getOrder().getId() : null;

        boolean amountValid = txn != null && vnPayCallbackValidator.isGatewayAmountValid(txn, params.get("vnp_Amount"));
        boolean paymentSuccess = signatureValid
                && amountValid
                && vnPayCallbackValidator.isGatewaySuccess(responseCode, transactionStatus);

        PaymentStatus suggestedStatus = paymentSuccess
                ? PaymentStatus.SUCCESS
                : PaymentStatus.FAILED;

        if (txn != null && signatureValid && txn.getOrder().getOrderStatus() == OrderStatus.PENDING_PAYMENT) {
            applyGatewayResult(txn, params, paymentSuccess, responseCode, transactionStatus);
        }

        log.info("VNPay return txnRef={}, responseCode={}, transactionStatus={}, valid={}",
                txnRef, responseCode, transactionStatus, signatureValid);

        return new VNPayReturnResponse(
                orderId,
                txnRef,
                signatureValid,
                responseCode,
                transactionStatus,
                suggestedStatus
        );
    }

    @Transactional
    public VNPayIpnResponse handleIpn(Map<String, String> params) {
        String txnRef = params.get("vnp_TxnRef");
        String amountRaw = params.get("vnp_Amount");
        String responseCode = params.get("vnp_ResponseCode");
        String transactionStatus = params.get("vnp_TransactionStatus");

        if (!vnPayCallbackValidator.isSignatureValid(params)) {
            log.warn("VNPay IPN checksum invalid, txnRef={}", txnRef);
            return ipnResponse("97", "Invalid checksum");
        }

        PaymentTransaction transaction = paymentTransactionRepository
                .findByTxnRefForUpdate(txnRef)
                .orElse(null);

        if (transaction == null) {
            log.warn("VNPay IPN transaction not found, txnRef={}", txnRef);
            return ipnResponse("01", "Order not found");
        }

        if (transaction.isIpnProcessed()) {
            log.info("VNPay IPN already processed, txnRef={}", txnRef);
            return ipnResponse("02", "Order already confirmed");
        }

        if (!vnPayCallbackValidator.isGatewayAmountValid(transaction, amountRaw)) {
            log.warn(
                    "VNPay IPN amount invalid, txnRef={}, expected={}, actual={}",
                    txnRef,
                    transaction.getAmount() != null ? transaction.getAmount().multiply(BigDecimal.valueOf(100)) : null,
                    amountRaw
            );
            return ipnResponse("04", "Invalid amount");
        }

        Order order = transaction.getOrder();
        if (order.getPaymentMethod() != PaymentMethod.VNPAY) {
            log.warn("VNPay IPN received for non-VNPay order, txnRef={}, orderId={}", txnRef, order.getId());
            return ipnResponse("01", "Order not found");
        }

        if (order.getOrderStatus() != OrderStatus.PENDING_PAYMENT) {
            log.info(
                    "VNPay IPN order already moved out of pending state, txnRef={}, orderId={}, currentStatus={}",
                    txnRef,
                    order.getId(),
                    order.getOrderStatus()
            );
            return ipnResponse("02", "Order already confirmed");
        }

        boolean paymentSuccess = vnPayCallbackValidator.isGatewaySuccess(responseCode, transactionStatus);
        PaymentStatus paymentStatus = paymentSuccess ? PaymentStatus.SUCCESS : PaymentStatus.FAILED;
        applyGatewayResult(transaction, params, paymentSuccess, responseCode, transactionStatus);
        transaction.setIpnProcessed(true);

        paymentTransactionRepository.save(transaction);
        orderRepository.save(order);

        log.info(
                "VNPay IPN processed successfully, txnRef={}, paymentStatus={}, orderStatus={}",
                txnRef,
                paymentStatus,
                order.getOrderStatus()
        );
        return ipnResponse("00", "Confirm success");
    }

    public String formatVnPayDate(LocalDateTime dateTime) {
        return vnPayRequestBuilder.formatVnPayDate(dateTime);
    }

    public LocalDateTime parseVnPayDate(String raw) {
        return vnPayRequestBuilder.parseVnPayDate(raw);
    }

    public Map<String, String> copyAndStripSignatureFields(Map<String, String> params) {
        return vnPayCallbackValidator.copyAndStripSignatureFields(params);
    }

    private void applyGatewayResult(PaymentTransaction transaction,
                                    Map<String, String> params,
                                    boolean paymentSuccess,
                                    String responseCode,
                                    String transactionStatus) {
        transaction.setStatus(paymentSuccess ? PaymentStatus.SUCCESS : PaymentStatus.FAILED);
        transaction.setResponseCode(responseCode);
        transaction.setTransactionNo(params.get("vnp_TransactionNo"));
        transaction.setBankCode(params.get("vnp_BankCode"));
        transaction.setTransactionStatus(transactionStatus);
        transaction.setPayDate(vnPayRequestBuilder.parseVnPayDate(params.get("vnp_PayDate")));
        transaction.setRawResponsePayload(vnPayRequestBuilder.toSafeAuditText(new TreeMap<>(params).toString()));

        if (paymentSuccess) {
            transaction.setFailureReason(null);
            orderPaymentFinalizer.finalizePaidOrder(transaction.getOrder());
            return;
        }

        transaction.setFailureReason(
                vnPayRequestBuilder.toSafeAuditText("VNPay payment failed: responseCode=" + responseCode
                        + ", txnRef=" + transaction.getTxnRef()
                        + ", transactionStatus=" + transactionStatus)
        );
        transaction.getOrder().setOrderStatus(OrderStatus.PAYMENT_FAILED);
    }

    private Order loadOrderForVNPay(Long orderId, Long currentUserId) {
        Order order = orderRepository.findByIdAndUser_Id(orderId, currentUserId)
                .orElseThrow(OrderIdAndUserIdNotFoundException::new);

        if (order.getPaymentMethod() != PaymentMethod.VNPAY) {
            throw new InvalidPaymentMethodException(PaymentMethod.VNPAY);
        }

        if (order.getOrderStatus() != OrderStatus.PENDING_PAYMENT) {
            throw new InvalidOrderStateException(orderId, order.getOrderStatus(), OrderStatus.PENDING_PAYMENT);
        }
        return order;
    }

    private PaymentTransaction createPendingTransaction(Order order, HttpServletRequest request) {
        PaymentTransaction transaction = PaymentTransaction.builder()
                .order(order)
                .provider(PaymentProvider.VNPAY)
                .txnRef(vnPayRequestBuilder.generateTxnRef(order.getId()))
                .amount(order.getTotal())
                .status(PaymentStatus.INIT)
                .ipAddress(vnPayRequestBuilder.resolveClientIpAddress(request))
                .rawRequestPayload(null)
                .rawResponsePayload(null)
                .failureReason(null)
                .ipnProcessed(false)
                .build();

        return paymentTransactionRepository.save(transaction);
    }

    private VNPayIpnResponse ipnResponse(String rspCode, String message) {
        return VNPayIpnResponse.builder()
                .RspCode(rspCode)
                .Message(message)
                .build();
    }
}
