package vn.demo.nike.features.user.controller;

import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestParam;
import vn.demo.nike.features.order.entity.Order;
import vn.demo.nike.features.order.entity.OrderItem;
import vn.demo.nike.features.order.enums.OrderStatus;
import vn.demo.nike.features.order.repository.OrderRepository;
import vn.demo.nike.features.user.entity.Address;
import vn.demo.nike.features.user.entity.User;
import vn.demo.nike.features.user.repository.AddressRepository;
import vn.demo.nike.features.user.repository.UserRepository;
import vn.demo.nike.features.user.request.CurrentUserProvider;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.*;

@Controller
@RequiredArgsConstructor
public class ProfilePageController {

    private static final DateTimeFormatter ORDER_DATE_FMT = DateTimeFormatter.ofPattern("dd/MM/yyyy");
    private static final Set<String> VALID_TABS = Set.of("profile", "inbox", "orders", "settings");

    private final CurrentUserProvider currentUserProvider;
    private final UserRepository userRepository;
    private final AddressRepository addressRepository;
    private final OrderRepository orderRepository;

    @GetMapping("/profile")
    public String viewProfile(
            @RequestParam(name = "tab", defaultValue = "profile") String tab,
            Model model
    ) {
        Long userId = currentUserProvider.getCurrentUserId();
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new IllegalStateException("Authenticated user not found: " + userId));

        String activeTab = VALID_TABS.contains(tab) ? tab : "profile";

        Address primaryAddress = addressRepository.findByUser_IdAndPrimaryAddressTrue(userId)
                .orElseGet(() -> user.getAddress());

        List<Order> orders = orderRepository.findAllByUser_IdOrderByCreateDateDesc(userId);
        List<Map<String, Object>> orderViews = new ArrayList<>();
        List<Map<String, Object>> inboxMessages = new ArrayList<>();

        for (Order order : orders) {
            List<OrderItem> items = order.getItems() != null ? order.getItems() : List.of();
            int totalQty = items.stream().mapToInt(i -> i.getQuantity() != null ? i.getQuantity() : 0).sum();
            String firstItemName = items.isEmpty() ? "Đơn hàng Nike" : items.get(0).getProductName();
            String orderCode = String.format("NK-%06d", order.getId());
            String formattedDate = order.getCreateDate() != null ? order.getCreateDate().format(ORDER_DATE_FMT) : "—";
            String statusLabel = formatOrderStatus(order.getOrderStatus());
            String statusTone = formatStatusTone(order.getOrderStatus());

            Map<String, Object> ov = new LinkedHashMap<>();
            ov.put("id", order.getId());
            ov.put("code", orderCode);
            ov.put("date", formattedDate);
            ov.put("statusLabel", statusLabel);
            ov.put("statusTone", statusTone);
            ov.put("itemCount", totalQty);
            ov.put("firstItemName", firstItemName);
            ov.put("extraItemsCount", Math.max(0, items.size() - 1));
            ov.put("total", order.getTotal() != null ? order.getTotal() : BigDecimal.ZERO);
            orderViews.add(ov);

            if (inboxMessages.size() < 5) {
                Map<String, Object> msg = new LinkedHashMap<>();
                msg.put("id", "order-" + order.getId());
                msg.put("category", "Đơn hàng");
                msg.put("title", "Cập nhật đơn hàng #" + orderCode + ": " + statusLabel);
                msg.put("body", firstItemName + (items.size() > 1 ? " và " + (items.size() - 1) + " sản phẩm khác" : "") + " — Nhấn để theo dõi chi tiết đơn hàng của bạn.");
                msg.put("date", formattedDate);
                msg.put("ctaLabel", "Xem đơn hàng");
                msg.put("ctaUrl", "/orders/" + order.getId());
                msg.put("unread", order.getOrderStatus() == OrderStatus.PROCESSING || order.getOrderStatus() == OrderStatus.SHIPPING);
                inboxMessages.add(msg);
            }
        }

        // Member welcome & perks messages in Inbox
        Map<String, Object> welcomeMsg = new LinkedHashMap<>();
        welcomeMsg.put("id", "nike-welcome");
        welcomeMsg.put("category", "Thành viên Nike");
        welcomeMsg.put("title", "Chào mừng " + user.getDisplayName() + " đến với Nike Membership");
        welcomeMsg.put("body", "Tận hưởng quyền truy cập sớm các phiên bản giới hạn, giao hàng tiêu chuẩn miễn phí cho hội viên và ưu đãi sinh nhật độc quyền.");
        welcomeMsg.put("date", formatMemberSince(user.getCreateDate()));
        welcomeMsg.put("ctaLabel", "Khám phá sản phẩm");
        welcomeMsg.put("ctaUrl", "/products/list");
        welcomeMsg.put("unread", orderViews.isEmpty());
        inboxMessages.add(welcomeMsg);

        Map<String, Object> perksMsg = new LinkedHashMap<>();
        perksMsg.put("id", "nike-perks");
        perksMsg.put("category", "Ưu đãi");
        perksMsg.put("title", "Cá nhân hóa trải nghiệm Nike theo sở thích của bạn");
        perksMsg.put("body", "Cập nhật môn thể thao và dòng giày yêu thích trong mục Sở thích để nhận gợi ý phù hợp nhất.");
        perksMsg.put("date", "Nike Official");
        perksMsg.put("ctaLabel", "Cập nhật sở thích");
        perksMsg.put("ctaUrl", "/profile?tab=profile");
        perksMsg.put("unread", false);
        inboxMessages.add(perksMsg);

        Map<String, Object> profileData = new LinkedHashMap<>();
        profileData.put("id", user.getId());
        profileData.put("name", user.getDisplayName());
        profileData.put("initials", extractInitials(user.getDisplayName()));
        profileData.put("email", user.getEmail());
        profileData.put("firstName", user.getFirstName() != null ? user.getFirstName() : "");
        profileData.put("lastName", user.getLastName() != null ? user.getLastName() : "");
        profileData.put("dateOfBirth", user.getDateOfBirth() != null ? user.getDateOfBirth().toString() : "");
        profileData.put("memberSince", formatMemberSince(user.getCreateDate()));

        model.addAttribute("currentUser", user);
        model.addAttribute("profile", profileData);
        model.addAttribute("primaryAddress", primaryAddress);
        model.addAttribute("orders", orderViews);
        model.addAttribute("orderCount", orderViews.size());
        model.addAttribute("inboxMessages", inboxMessages);
        model.addAttribute("activeTab", activeTab);

        return "user/profile";
    }

    private String formatMemberSince(LocalDateTime createDate) {
        LocalDateTime date = createDate != null ? createDate : LocalDateTime.now();
        return "Tháng " + date.getMonthValue() + " năm " + date.getYear();
    }

    private String extractInitials(String name) {
        if (name == null || name.isBlank()) return "NK";
        String[] parts = name.trim().split("\\s+");
        if (parts.length == 1) {
            return parts[0].substring(0, Math.min(2, parts[0].length())).toUpperCase(Locale.ROOT);
        }
        return (parts[0].substring(0, 1) + parts[parts.length - 1].substring(0, 1)).toUpperCase(Locale.ROOT);
    }

    private String formatOrderStatus(OrderStatus status) {
        if (status == null) return "Đang xử lý";
        return switch (status) {
            case PENDING_PAYMENT -> "Chờ thanh toán";
            case PAID -> "Đã thanh toán";
            case PROCESSING -> "Đang chuẩn bị";
            case SHIPPING -> "Đang giao hàng";
            case DELIVERED -> "Đã giao hàng";
            case CANCELLED -> "Đã hủy";
            case PAYMENT_FAILED -> "Thanh toán thất bại";
        };
    }

    private String formatStatusTone(OrderStatus status) {
        if (status == null) return "neutral";
        return switch (status) {
            case DELIVERED, PAID -> "success";
            case PROCESSING, SHIPPING -> "info";
            case CANCELLED, PAYMENT_FAILED -> "danger";
            default -> "warning";
        };
    }
}
