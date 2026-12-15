package vn.demo.nike.features.order.service;

import jakarta.transaction.Transactional;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import vn.demo.nike.features.catalog.product.entity.Product;
import vn.demo.nike.features.catalog.product.repository.ProductRepository;
import vn.demo.nike.features.catalog.product.service.ProductImageSelector;
import vn.demo.nike.features.order.entity.Order;
import vn.demo.nike.features.order.entity.OrderItem;
import vn.demo.nike.features.order.enums.OrderStatus;
import vn.demo.nike.features.order.dto.*;
import vn.demo.nike.features.order.exception.OrderIdAndUserIdNotFoundException;
import vn.demo.nike.features.order.repository.OrderRepository;
import vn.demo.nike.infras.payment.common.entity.PaymentTransaction;
import vn.demo.nike.infras.payment.common.enums.PaymentMethod;
import vn.demo.nike.infras.payment.common.enums.PaymentStatus;
import vn.demo.nike.infras.payment.common.repository.PaymentTransactionRepository;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.*;
import java.util.function.Function;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Transactional
public class OrderPageViewService {
    private static final DateTimeFormatter DATE_TIME_FORMATTER = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");
    private final OrderRepository orderRepository;
    private final PaymentTransactionRepository paymentTransactionRepository;
    private final ProductRepository productRepository;

    public OrderPageView getOrderPage(Long orderId, Long userId) {
        validateInput(orderId, userId);

        Order order = loadOrder(orderId, userId);
        List<PaymentTransaction> transactions = loadPaymentTransactions(order.getId());
        PaymentTransaction latestTransaction = transactions.isEmpty() ? null : transactions.get(0);
        return OrderPageView.builder()
                .orderId(order.getId())
                .orderCode(String.valueOf(order.getId()))
                .successHeadline(buildSuccessHeadline(order))
                .successDescription(buildSuccessDescription(order))
                .placedAtLabel(formatDateTime(order.getCreateDate()))
                .orderStatusLabel(OrderDisplayFormatter.formatCustomerOrderStatus(order.getOrderStatus()))
                .paymentStatusLabel(OrderDisplayFormatter.formatPaymentTransactionStatus(latestTransaction))
                .paymentMethodLabel(OrderDisplayFormatter.formatCustomerPaymentMethod(order.getPaymentMethod()))
                .paymentSummaryLabel(buildPaymentSummary(order, latestTransaction))
                .total(order.getTotal())
                .timelineSteps(buildTimeline(order))
                .items(buildItems(order))
                .shipping(buildShipping(order))
                .payment(buildPayment(order, latestTransaction))
                .pricing(buildPricing(order))
                .actions(buildActions(order))
                .paymentHistory(buildPaymentHistory(transactions))
                .build();
    }

    private void validateInput(Long orderId, Long userId) {
        if (orderId == null || userId == null) {
            throw new OrderIdAndUserIdNotFoundException();
        }
    }

    private Order loadOrder(Long orderId, Long userId) {
        return orderRepository.findByIdAndUser_Id(orderId, userId)
                .orElseThrow(OrderIdAndUserIdNotFoundException::new);
    }

    private List<PaymentTransaction> loadPaymentTransactions(Long orderId) {
        return paymentTransactionRepository.findByOrder_IdOrderByCreateDateDesc(orderId);
    }

    private String buildSuccessHeadline(Order order) {
        if (order.getOrderStatus() == OrderStatus.PENDING_PAYMENT) {
            return "Đơn hàng đang chờ thanh toán.";
        }
        if (order.getOrderStatus() == OrderStatus.PAYMENT_FAILED) {
            return "Đơn hàng đã được tạo nhưng thanh toán chưa thành công.";
        }
        if (order.getOrderStatus() == OrderStatus.CANCELLED) {
            return "Đơn hàng đã bị hủy.";
        }
        return "Đơn hàng đã được đặt thành công!";
    }

    private String buildSuccessDescription(Order order) {
        if (order.getPaymentMethod() == PaymentMethod.COD) {
            return "Đơn hàng đã được ghi nhận. Bạn sẽ thanh toán khi nhận hàng.";
        }
        String provider = resolveProviderLabel(order.getPaymentMethod());
        if (isOrderPaid(order)) {
            return "Đơn hàng đã được thanh toán thành công qua " + provider + " và đang được xử lý.";
        }
        return "Đơn hàng đã được ghi nhận và đang chờ thanh toán qua " + provider + ".";
    }

    private String buildPaymentSummary(Order order, PaymentTransaction paymentTransaction) {
        if (order.getPaymentMethod() == PaymentMethod.COD) {
            return "Thanh toán khi nhận hàng (COD)";
        }
        String provider = resolveProviderLabel(order.getPaymentMethod());
        boolean paid = isOrderPaid(order)
                || (paymentTransaction != null && paymentTransaction.getStatus() == PaymentStatus.SUCCESS);
        return paid
                ? "Đã thanh toán thành công qua " + provider
                : "Đang chờ thanh toán qua " + provider;
    }

    private boolean isOrderPaid(Order order) {
        OrderStatus status = order.getOrderStatus();
        return status == OrderStatus.PAID
                || status == OrderStatus.PROCESSING
                || status == OrderStatus.SHIPPING
                || status == OrderStatus.DELIVERED;
    }

    private String resolveProviderLabel(PaymentMethod method) {
        if (method == PaymentMethod.SEPAY) {
            return "SePay VietQR";
        }
        if (method == PaymentMethod.VNPAY) {
            return "VNPay";
        }
        return OrderDisplayFormatter.formatCustomerPaymentMethod(method);
    }

    private List<OrderTimelineStepView> buildTimeline(Order order) {
        OrderStatus status = order.getOrderStatus();
        return List.of(
                timeLineStep("Đang chờ thanh toán", "Đơn đã được ghi nhận và chờ xác nhận thanh toán.", true, status == OrderStatus.PENDING_PAYMENT),
                timeLineStep("Đã thanh toán thành công", "Đơn đã được thanh toán hoặc đã ghi nhận COD.", isOrderPaid(order), status == OrderStatus.PAID),
                timeLineStep("Đang chuẩn bị hàng", "Đơn hàng đang được xác nhận và đóng gói.", isAtLeast(status, OrderStatus.PROCESSING), status == OrderStatus.PROCESSING),
                timeLineStep("Đang được vận chuyển", "Đơn đang được giao tới bạn.", isAtLeast(status, OrderStatus.SHIPPING), status == OrderStatus.SHIPPING),
                timeLineStep("Đã được giao thành công", "Đơn hàng đã được giao thành công.", status == OrderStatus.DELIVERED, status == OrderStatus.DELIVERED)
        );
    }

    private OrderTimelineStepView timeLineStep(String label, String description, boolean completed, boolean current) {
        return OrderTimelineStepView.builder()
                .label(label)
                .description(description)
                .completed(completed)
                .current(current)
                .build();
    }

    private boolean isAtLeast(OrderStatus actual, OrderStatus expected) {
        if (actual == null || actual == OrderStatus.CANCELLED || actual == OrderStatus.PAYMENT_FAILED) {
            return false;
        }
        return actual.ordinal() >= expected.ordinal();
    }

    private List<OrderItemView> buildItems(Order order) {
        List<Long> productIds = order.getItems().stream()
                .map(OrderItem::getProductId)
                .filter(Objects::nonNull)
                .distinct().toList();

        Map<Long, Product> productsById = productRepository.findWithColorsAndImagesByIdIn(productIds).stream()
                .collect(Collectors.toMap(Product::getId, Function.identity()));

        return order.getItems().stream()
                .map(orderItem -> toOrderItemView(orderItem, productsById))
                .toList();
    }

    private OrderItemView toOrderItemView(OrderItem orderItem, Map<Long, Product> productsById) {
        Product product = orderItem.getProductId() == null ? null : productsById.get(orderItem.getProductId());
        return OrderItemView.builder()
                .imageUrl(ProductImageSelector.resolveProductImageForColorName(product, orderItem.getColor()))
                .productName(orderItem.getProductName())
                .productUrl(null)
                .sku(orderItem.getSku())
                .size(orderItem.getSize())
                .color(orderItem.getColor())
                .unitPrice(orderItem.getUnitPrice())
                .quantity(orderItem.getQuantity())
                .lineTotal(orderItem.getLineTotal())
                .build();
    }

    private OrderShippingView buildShipping(Order order) {
        return OrderShippingView.builder()
                .recipientName(order.getShippingRecipientName())
                .phone(order.getShippingPhone())
                .fullAddress(buildFullAddress(order))
                .shippingMethodLabel(order.getShippingMethod() == null ? "Standard Shipping" : order.getShippingMethod().label())
                .build();
    }

    private String buildFullAddress(Order order) {
        return joinNonBlank(
             order.getShippingLine1(),
             order.getShippingLine2(),
             order.getShippingCity(),
             order.getShippingProvince(),
             order.getShippingPostalCode(),
             order.getShippingCountry()
        );
    }

    private String joinNonBlank(String... parts) {
        return Arrays.stream(parts)
                .filter(value -> value != null && !value.isBlank())
                .reduce((left, right) -> left + ", " + right)
                .orElse("");
    }

    private OrderPaymentView buildPayment(Order order, PaymentTransaction paymentTransaction) {
        boolean online = order.getPaymentMethod() == PaymentMethod.VNPAY
                || order.getPaymentMethod() == PaymentMethod.SEPAY;
        return OrderPaymentView.builder()
                .online(online)
                .providerLabel(online ? resolveProviderLabel(order.getPaymentMethod()) : null)
                .transactionNo(paymentTransaction != null ? paymentTransaction.getTransactionNo() : null)
                .paymentTimeLabel(formatDateTime(resolvePaymentTime(paymentTransaction)))
                .txnRef(paymentTransaction != null ? paymentTransaction.getTxnRef() : null)
                .description(buildPaymentSummary(order, paymentTransaction))
                .build();
    }

    private LocalDateTime resolvePaymentTime(PaymentTransaction paymentTransaction) {
        if (paymentTransaction == null) {
            return null;
        }
        return paymentTransaction.getPayDate() != null
                ? paymentTransaction.getPayDate()
                : paymentTransaction.getCreateDate();
    }

    private OrderPricingView buildPricing(Order order) {
        return OrderPricingView.builder()
                .subtotal(order.getSubtotal())
                .shippingFee(order.getShippingCost())
                .discount(order.getDiscount())
                .total(order.getTotal())
                .build();
    }

    private List<OrderActionView> buildActions(Order order) {
        boolean unpaidOnline = (order.getPaymentMethod() == PaymentMethod.SEPAY || order.getPaymentMethod() == PaymentMethod.VNPAY)
                && (order.getOrderStatus() == OrderStatus.PENDING_PAYMENT || order.getOrderStatus() == OrderStatus.PAYMENT_FAILED);
        return List.of(
                OrderActionView.builder()
                        .label(unpaidOnline ? "Tiếp tục thanh toán" : "Theo dõi đơn hàng")
                        .href(unpaidOnline ? "/checkout?orderId=" + order.getId() : "#")
                        .kind("primary")
                        .available(true)
                        .hint(unpaidOnline
                                ? "Hoàn tất thanh toán để đơn hàng được xử lý."
                                : "Xem trạng thái giao hàng mới nhất.")
                        .build(),
                OrderActionView.builder()
                        .label("Mua lại")
                        .href("/products/list")
                        .kind("secondary")
                        .available(true)
                        .hint("Thêm lại các sản phẩm này vào giỏ hàng.")
                        .build()
        );
    }

    private List<PaymentHistoryView> buildPaymentHistory(List<PaymentTransaction> transactions) {
        if(transactions.isEmpty()) {
            return List.of(
                    PaymentHistoryView.builder()
                            .title("Hiện tại chưa có giao dịch nào")
                            .description("Chưa có thanh toán nào cho đơn này.")
                            .timestampLabel("Đang chờ")
                            .success(false)
                            .build()
            );
        }
        return transactions.stream()
                .map(this::toPaymentHistoryView)
                .toList();
    }

    private PaymentHistoryView toPaymentHistoryView(PaymentTransaction transaction) {
        return PaymentHistoryView.builder()
                .title(titleCase(transaction.getStatus().name()))
                .description(buildTransactionDescription(transaction))
                .timestampLabel(formatDateTime(transaction.getPayDate() != null ? transaction.getPayDate() : transaction.getCreateDate()))
                .success(transaction.getStatus() == PaymentStatus.SUCCESS)
                .build();
    }

    private String buildTransactionDescription(PaymentTransaction transaction) {
        String txnRef = transaction.getTxnRef() == null ? "N/A" : transaction.getTxnRef();
        String responseCode = transaction.getResponseCode() == null ? "N/A" : transaction.getResponseCode();
        return "TxnRef: " + txnRef + ", responseCode: " + responseCode;
    }

    private String titleCase(String raw) {
        String normalized = raw.toLowerCase(Locale.ROOT).replace('_', ' ');
        return Character.toUpperCase(normalized.charAt(0)) + normalized.substring(1);
    }

    private String formatDateTime(LocalDateTime localDateTime) {
        return localDateTime == null ? null : localDateTime.format(DATE_TIME_FORMATTER);
    }
}
