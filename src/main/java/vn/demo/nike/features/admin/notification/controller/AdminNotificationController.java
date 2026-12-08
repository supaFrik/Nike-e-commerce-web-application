package vn.demo.nike.features.admin.notification.controller;

import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;
import vn.demo.nike.features.admin.notification.dto.AdminNotificationResponse;
import vn.demo.nike.features.admin.notification.service.AdminNotificationService;

@RestController
@RequiredArgsConstructor
@RequestMapping("/admin/api/notifications")
@PreAuthorize("hasAnyRole('ADMIN', 'MANAGER', 'SUPPORT')")
public class AdminNotificationController {

    private final AdminNotificationService notificationService;

    @GetMapping
    public ResponseEntity<AdminNotificationResponse.FeedPayload> listNotifications(
            @RequestParam(defaultValue = "ALL") String filter,
            @RequestParam(defaultValue = "30") int limit
    ) {
        return ResponseEntity.ok(notificationService.getFeed(filter, limit));
    }

    @GetMapping("/unread-count")
    public ResponseEntity<AdminNotificationResponse.UnreadCountPayload> getUnreadCount() {
        return ResponseEntity.ok(new AdminNotificationResponse.UnreadCountPayload(
                notificationService.getUnreadCount()
        ));
    }

    @PatchMapping("/{id}/read")
    public ResponseEntity<AdminNotificationResponse> markRead(@PathVariable Long id) {
        return ResponseEntity.ok(notificationService.markAsRead(id));
    }

    @PostMapping("/mark-all-read")
    public ResponseEntity<AdminNotificationResponse.UnreadCountPayload> markAllRead() {
        return ResponseEntity.ok(new AdminNotificationResponse.UnreadCountPayload(
                notificationService.markAllAsRead()
        ));
    }
}
