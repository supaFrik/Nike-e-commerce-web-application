package vn.demo.nike.features.admin.order.controller;

import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;
import vn.demo.nike.features.admin.order.dto.request.AdminOrderUpdateStatusRequest;
import vn.demo.nike.features.admin.order.dto.response.AdminOrderDetailResponse;
import vn.demo.nike.features.admin.order.service.AdminOrderService;
import vn.demo.nike.features.user.entity.User;
import vn.demo.nike.features.user.repository.UserRepository;
import vn.demo.nike.features.user.request.CurrentUserProvider;

@RestController
@RequestMapping("/admin/api/orders")
@RequiredArgsConstructor
@PreAuthorize("hasRole('ADMIN')")
public class AdminOrderController {

    private final AdminOrderService adminOrderService;
    private final CurrentUserProvider currentUserProvider;
    private final UserRepository userRepository;

    @GetMapping("/{orderId}")
    public ResponseEntity<AdminOrderDetailResponse> getOrderDetail(@PathVariable Long orderId) {
        return ResponseEntity.ok(adminOrderService.getOrderDetail(orderId));
    }

    @PutMapping("/{orderId}/status")
    public ResponseEntity<AdminOrderDetailResponse> updateOrderStatus(
            @PathVariable Long orderId,
            @Valid @RequestBody AdminOrderUpdateStatusRequest request
    ) {
        User adminUser = null;
        try {
            Long currentUserId = currentUserProvider.getCurrentUserId();
            if (currentUserId != null) {
                adminUser = userRepository.findById(currentUserId).orElse(null);
            }
        } catch (Exception ignored) {
        }

        return ResponseEntity.ok(adminOrderService.updateOrderStatus(orderId, request, adminUser));
    }
}
