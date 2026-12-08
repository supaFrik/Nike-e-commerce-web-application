package vn.demo.nike.features.admin.notification.service;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.demo.nike.features.admin.notification.dto.AdminNotificationResponse;
import vn.demo.nike.features.admin.notification.entity.AdminNotification;
import vn.demo.nike.features.admin.notification.repository.AdminNotificationRepository;
import vn.demo.nike.features.ai.hitl.AiHitlTicket;
import vn.demo.nike.features.ai.hitl.AiHitlTicketRepository;
import vn.demo.nike.features.ai.hitl.HitlStatus;
import vn.demo.nike.features.catalog.product.entity.Product;
import vn.demo.nike.features.catalog.product.entity.ProductColor;
import vn.demo.nike.features.catalog.product.entity.ProductVariant;
import vn.demo.nike.features.catalog.product.repository.ProductRepository;
import vn.demo.nike.features.order.entity.Order;
import vn.demo.nike.features.order.enums.OrderStatus;
import vn.demo.nike.features.order.repository.OrderRepository;
import vn.demo.nike.features.order.service.OrderDisplayFormatter;

import java.math.BigDecimal;
import java.text.DecimalFormat;
import java.text.DecimalFormatSymbols;
import java.time.Duration;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.Locale;
import java.util.concurrent.atomic.AtomicLong;

@Slf4j
@Service
@RequiredArgsConstructor
public class AdminNotificationService {

    private static final DateTimeFormatter TS_FMT = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");
    private static final int LOW_STOCK_THRESHOLD = 10;
    private static final long SYNC_INTERVAL_MS = 25_000L;

    private final AdminNotificationRepository notificationRepository;
    private final OrderRepository orderRepository;
    private final ProductRepository productRepository;
    private final AiHitlTicketRepository hitlTicketRepository;

    private final AtomicLong lastSyncEpochMs = new AtomicLong(0L);

    @Transactional
    public AdminNotificationResponse.FeedPayload getFeed(String filter, int limit) {
        syncOperationalSignalsIfDue(true);
        int safeLimit = Math.max(1, Math.min(limit, 50));
        PageRequest page = PageRequest.of(0, safeLimit);

        String normalized = filter == null ? "ALL" : filter.trim().toUpperCase(Locale.ROOT);
        List<AdminNotification> rows = switch (normalized) {
            case "UNREAD" -> notificationRepository.findByReadFalseOrderByCreatedAtDesc(page);
            case "ORDER", "STOCK", "HITL", "SYSTEM" ->
                    notificationRepository.findByCategoryOrderByReadAscCreatedAtDesc(normalized, page);
            default -> notificationRepository.findAllByOrderByReadAscCreatedAtDesc(page);
        };

        long unreadCount = notificationRepository.countByReadFalse();
        List<AdminNotificationResponse> items = rows.stream().map(this::toDto).toList();
        return new AdminNotificationResponse.FeedPayload(unreadCount, items);
    }

    @Transactional
    public long getUnreadCount() {
        syncOperationalSignalsIfDue(false);
        return notificationRepository.countByReadFalse();
    }

    @Transactional
    public AdminNotificationResponse markAsRead(Long id) {
        AdminNotification notif = notificationRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy thông báo #" + id));
        if (!notif.isRead()) {
            notif.setRead(true);
            notif.setReadAt(LocalDateTime.now());
            notificationRepository.save(notif);
        }
        return toDto(notif);
    }

    @Transactional
    public long markAllAsRead() {
        notificationRepository.markAllAsRead(LocalDateTime.now());
        return 0L;
    }

    /**
     * Synchronizes operational events (Orders, Low/Out-of-Stock products, pending AI HITL tickets)
     * into admin_notifications using unique source_key deduplication so read state is preserved.
     */
    @Transactional
    public void syncOperationalSignalsIfDue(boolean force) {
        long nowMs = System.currentTimeMillis();
        long prev = lastSyncEpochMs.get();
        if (!force && (nowMs - prev) < SYNC_INTERVAL_MS) {
            return;
        }
        if (!lastSyncEpochMs.compareAndSet(prev, nowMs)) {
            return;
        }

        try {
            syncOrders();
            syncLowStockProducts();
            syncPendingHitlTickets();
        } catch (Exception ex) {
            log.warn("Operational notification sync encountered a non-fatal error: {}", ex.getMessage());
        }
    }

    private void syncOrders() {
        List<Order> recentOrders = orderRepository
                .findAll(PageRequest.of(0, 12, Sort.by(Sort.Direction.DESC, "createDate")))
                .getContent();

        for (Order order : recentOrders) {
            if (order.getId() == null || order.getOrderStatus() == null) continue;
            OrderStatus st = order.getOrderStatus();
            if (st != OrderStatus.PENDING_PAYMENT && st != OrderStatus.PROCESSING && st != OrderStatus.CANCELLED) {
                continue;
            }

            String sourceKey = "ORDER:" + order.getId() + ":" + st.name();
            if (notificationRepository.existsBySourceKey(sourceKey)) continue;

            String orderCode = String.format("#NK-%06d", order.getId());
            String recipient = order.getShippingRecipientName() != null ? order.getShippingRecipientName() : "Khách hàng";
            String statusVi = OrderDisplayFormatter.formatAdminOrderStatus(st);
            String severity = st == OrderStatus.CANCELLED ? "DANGER"
                    : (st == OrderStatus.PENDING_PAYMENT ? "WARN" : "INFO");
            String title = st == OrderStatus.CANCELLED
                    ? "Đơn hàng " + orderCode + " đã hủy"
                    : "Đơn hàng " + orderCode + " · " + statusVi;
            String message = recipient + " · Tổng " + formatVnd(order.getTotal());

            insertIfAbsent(AdminNotification.builder()
                    .category("ORDER")
                    .severity(severity)
                    .title(title)
                    .message(message)
                    .targetUrl("/admin/order/" + order.getId())
                    .sourceKey(sourceKey)
                    .createdAt(order.getCreateDate() != null ? order.getCreateDate() : LocalDateTime.now())
                    .build());
        }
    }

    private void syncLowStockProducts() {
        List<Product> products = productRepository
                .findAll(PageRequest.of(0, 100, Sort.by(Sort.Direction.DESC, "createDate")))
                .getContent();

        int added = 0;
        for (Product p : products) {
            if (added >= 8) break;
            int totalStock = 0;
            if (p.getColors() != null) {
                for (ProductColor c : p.getColors()) {
                    if (c.getVariants() != null) {
                        for (ProductVariant v : c.getVariants()) {
                            if (v.getStock() != null) totalStock += v.getStock();
                        }
                    }
                }
            }
            if (totalStock > LOW_STOCK_THRESHOLD) continue;

            String bucket = totalStock == 0 ? "OOS" : "LOW";
            String sourceKey = "STOCK:" + p.getId() + ":" + bucket;
            if (notificationRepository.existsBySourceKey(sourceKey)) continue;

            String title = totalStock == 0
                    ? "Hết hàng: " + p.getName()
                    : "Sắp hết hàng: " + p.getName();
            String message = totalStock == 0
                    ? "Sản phẩm #" + p.getId() + " đã về 0 đôi — cần nhập bổ sung."
                    : "Sản phẩm #" + p.getId() + " chỉ còn " + totalStock + " đôi trong kho.";

            insertIfAbsent(AdminNotification.builder()
                    .category("STOCK")
                    .severity(totalStock == 0 ? "DANGER" : "WARN")
                    .title(title)
                    .message(message)
                    .targetUrl("/admin/product/edit/" + p.getId())
                    .sourceKey(sourceKey)
                    .createdAt(LocalDateTime.now())
                    .build());
            added++;
        }
    }

    private void syncPendingHitlTickets() {
        List<AiHitlTicket> pending = hitlTicketRepository.findByStatusOrderByCreateDateDesc(HitlStatus.PENDING_APPROVAL);
        for (AiHitlTicket ticket : pending) {
            String sourceKey = "HITL:" + ticket.getId();
            if (notificationRepository.existsBySourceKey(sourceKey)) continue;

            String action = ticket.getActionType() != null ? ticket.getActionType().name() : "ACTION";
            insertIfAbsent(AdminNotification.builder()
                    .category("HITL")
                    .severity("WARN")
                    .title("AI HITL chờ duyệt #" + ticket.getId() + " (" + action + ")")
                    .message(truncate(ticket.getConversationSummary(), 180))
                    .targetUrl("/admin/ai/hitl")
                    .sourceKey(sourceKey)
                    .createdAt(ticket.getCreateDate() != null ? ticket.getCreateDate() : LocalDateTime.now())
                    .build());
        }
    }

    private void insertIfAbsent(AdminNotification notification) {
        try {
            notificationRepository.save(notification);
        } catch (DataIntegrityViolationException ignored) {
            // Concurrent request inserted the same sourceKey first.
        }
    }

    private AdminNotificationResponse toDto(AdminNotification n) {
        LocalDateTime created = n.getCreatedAt() != null ? n.getCreatedAt() : LocalDateTime.now();
        return new AdminNotificationResponse(
                n.getId(),
                n.getCategory(),
                n.getSeverity(),
                n.getTitle(),
                n.getMessage(),
                n.getTargetUrl(),
                n.isRead(),
                created.format(TS_FMT),
                formatRelativeTime(created)
        );
    }

    private String formatRelativeTime(LocalDateTime time) {
        Duration d = Duration.between(time, LocalDateTime.now());
        long mins = Math.max(0, d.toMinutes());
        if (mins < 1) return "Vừa xong";
        if (mins < 60) return mins + " phút trước";
        long hours = d.toHours();
        if (hours < 24) return hours + " giờ trước";
        long days = d.toDays();
        return days + " ngày trước";
    }

    private String formatVnd(BigDecimal amount) {
        BigDecimal safe = amount != null ? amount : BigDecimal.ZERO;
        DecimalFormatSymbols symbols = new DecimalFormatSymbols(Locale.forLanguageTag("vi-VN"));
        symbols.setGroupingSeparator('.');
        return new DecimalFormat("#,##0", symbols).format(safe) + " ₫";
    }

    private String truncate(String s, int max) {
        if (s == null) return "";
        return s.length() <= max ? s : s.substring(0, max - 1) + "…";
    }
}
