package vn.demo.nike.features.admin.order.service;

import lombok.RequiredArgsConstructor;
import org.springframework.orm.ObjectOptimisticLockingFailureException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.demo.nike.features.admin.order.dto.request.AdminOrderUpdateStatusRequest;
import vn.demo.nike.features.admin.order.dto.response.AdminOrderDetailResponse;
import vn.demo.nike.features.admin.order.dto.response.AdminOrderItemDetailResponse;
import vn.demo.nike.features.catalog.product.entity.Product;
import vn.demo.nike.features.catalog.product.entity.ProductColor;
import vn.demo.nike.features.catalog.product.entity.ProductImage;
import vn.demo.nike.features.catalog.product.repository.ProductRepository;
import vn.demo.nike.features.order.entity.Order;
import vn.demo.nike.features.order.entity.OrderItem;
import vn.demo.nike.features.order.enums.OrderStatus;
import vn.demo.nike.features.order.exception.InvalidOrderStateException;
import vn.demo.nike.features.order.exception.OrderIdAndUserIdNotFoundException;
import vn.demo.nike.features.order.repository.OrderRepository;
import vn.demo.nike.features.user.entity.User;
import vn.demo.nike.infras.payment.vnpay.enums.PaymentMethod;
import vn.demo.nike.shared.util.ProductImageUrlResolverUtil;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

@Service
@RequiredArgsConstructor
@Transactional
public class AdminOrderService {

    private static final DateTimeFormatter DATE_FORMATTER = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");

    private final OrderRepository orderRepository;
    private final ProductRepository productRepository;

    @Transactional(readOnly = true)
    public AdminOrderDetailResponse getOrderDetail(Long orderId) {
        Order order = orderRepository.findWithDetailsById(orderId)
                .orElseThrow(() -> new OrderIdAndUserIdNotFoundException("Không tìm thấy đơn hàng #" + orderId));

        List<AdminOrderItemDetailResponse> itemResponses = new ArrayList<>();
        for (OrderItem item : order.getItems()) {
            String imageUrl = resolveItemImageUrl(item);
            itemResponses.add(new AdminOrderItemDetailResponse(
                    item.getId(),
                    item.getProductId(),
                    item.getVariantId(),
                    item.getSku(),
                    item.getProductName(),
                    item.getSize(),
                    item.getColor(),
                    item.getUnitPrice(),
                    item.getQuantity(),
                    item.getLineTotal(),
                    imageUrl
            ));
        }

        String createdAtStr = order.getCreateDate() != null ? order.getCreateDate().format(DATE_FORMATTER) : "";
        String updatedAtStr = order.getStatusUpdatedAt() != null ? order.getStatusUpdatedAt().format(DATE_FORMATTER) : "";

        String customerEmail = order.getUser() != null ? order.getUser().getEmail() : "";
        String customerUsername = order.getUser() != null ? order.getUser().getUsername() : "";

        return new AdminOrderDetailResponse(
                order.getId(),
                order.getVersion(),
                order.getOrderStatus(),
                formatStatusLabel(order.getOrderStatus()),
                order.getShippingMethod(),
                formatShippingLabel(order.getShippingMethod()),
                order.getPaymentMethod(),
                formatPaymentLabel(order.getPaymentMethod()),
                order.getShippingRecipientName(),
                order.getShippingPhone(),
                order.getShippingLine1(),
                order.getShippingLine2(),
                order.getShippingCity(),
                order.getShippingProvince(),
                order.getShippingPostalCode(),
                order.getShippingCountry(),
                order.getSubtotal(),
                order.getShippingCost(),
                order.getDiscount(),
                order.getTotal(),
                order.getCouponCode(),
                order.getTrackingNumber(),
                order.getCarrier(),
                order.getCancelReason(),
                order.getAdminNote(),
                createdAtStr,
                updatedAtStr,
                customerEmail,
                customerUsername,
                itemResponses
        );
    }

    public AdminOrderDetailResponse updateOrderStatus(Long orderId, AdminOrderUpdateStatusRequest request, User adminUser) {
        Order order = orderRepository.findWithDetailsById(orderId)
                .orElseThrow(() -> new OrderIdAndUserIdNotFoundException("Không tìm thấy đơn hàng #" + orderId));

        if (request.expectedVersion() != null && !request.expectedVersion().equals(order.getVersion())) {
            throw new ObjectOptimisticLockingFailureException(Order.class, orderId);
        }

        OrderStatus currentStatus = order.getOrderStatus();
        OrderStatus targetStatus = request.status();

        if (currentStatus == OrderStatus.CANCELLED && targetStatus != OrderStatus.CANCELLED) {
            throw new InvalidOrderStateException("Đơn hàng #" + orderId + " đã bị hủy, không thể chuyển sang trạng thái khác.");
        }

        if (currentStatus == OrderStatus.DELIVERED && targetStatus != OrderStatus.DELIVERED) {
            throw new InvalidOrderStateException("Đơn hàng #" + orderId + " đã hoàn tất giao hàng, không thể thay đổi trạng thái.");
        }

        if (currentStatus == OrderStatus.PENDING_PAYMENT
                && order.getPaymentMethod() == PaymentMethod.VNPAY
                && targetStatus != OrderStatus.CANCELLED
                && targetStatus != OrderStatus.PENDING_PAYMENT) {
            throw new InvalidOrderStateException("Đơn hàng thanh toán qua VNPay chưa hoàn tất thanh toán. Chỉ có thể Hủy đơn hoặc chờ cổng thanh toán xác nhận.");
        }

        order.setOrderStatus(targetStatus);
        if (request.trackingNumber() != null) {
            order.setTrackingNumber(request.trackingNumber().trim());
        }
        if (request.carrier() != null) {
            order.setCarrier(request.carrier().trim());
        }
        if (request.adminNote() != null) {
            order.setAdminNote(request.adminNote().trim());
        }
        if (request.cancelReason() != null) {
            order.setCancelReason(request.cancelReason().trim());
        }
        order.setStatusUpdatedAt(LocalDateTime.now());
        if (adminUser != null) {
            order.setStatusUpdatedBy(adminUser);
        }

        orderRepository.save(order);
        return getOrderDetail(orderId);
    }

    private String resolveItemImageUrl(OrderItem item) {
        if (item.getProductId() == null) return null;
        Optional<Product> productOpt = productRepository.findById(item.getProductId());
        if (productOpt.isEmpty()) return null;

        Product product = productOpt.get();
        if (product.getColors() == null || product.getColors().isEmpty()) return null;

        for (ProductColor color : product.getColors()) {
            if (color.getColorName() != null && color.getColorName().equalsIgnoreCase(item.getColor())) {
                if (color.getImages() != null && !color.getImages().isEmpty()) {
                    for (ProductImage img : color.getImages()) {
                        if (Boolean.TRUE.equals(img.getIsMainForColor())) {
                            return ProductImageUrlResolverUtil.toPublicUrl(img.getUrl());
                        }
                    }
                    return ProductImageUrlResolverUtil.toPublicUrl(color.getImages().get(0).getUrl());
                }
            }
        }

        ProductColor firstColor = product.getColors().get(0);
        if (firstColor.getImages() != null && !firstColor.getImages().isEmpty()) {
            return ProductImageUrlResolverUtil.toPublicUrl(firstColor.getImages().get(0).getUrl());
        }

        return null;
    }

    private String formatStatusLabel(OrderStatus status) {
        if (status == null) return "Chưa xác định";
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

    private String formatShippingLabel(vn.demo.nike.features.order.enums.ShippingMethod method) {
        if (method == null) return "Tiêu chuẩn";
        return switch (method) {
            case STANDARD -> "Giao tiêu chuẩn";
            case EXPRESS -> "Giao hỏa tốc";
            case PICKUP -> "Nhận tại cửa hàng";
        };
    }

    private String formatPaymentLabel(PaymentMethod method) {
        if (method == null) return "COD";
        return switch (method) {
            case COD -> "Thanh toán khi nhận hàng (COD)";
            case VNPAY -> "Cổng thanh toán VNPay";
            case CARD -> "Thẻ tín dụng / Ghi nợ";
            case PAYPAL -> "PayPal";
            default -> method.name();
        };
    }
}
