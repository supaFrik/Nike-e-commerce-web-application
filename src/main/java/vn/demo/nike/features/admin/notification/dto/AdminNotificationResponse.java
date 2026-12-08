package vn.demo.nike.features.admin.notification.dto;

import java.util.List;

public record AdminNotificationResponse(
        Long id,
        String category,
        String severity,
        String title,
        String message,
        String targetUrl,
        boolean read,
        String createdAtLabel,
        String relativeTime
) {
    public record FeedPayload(
            long unreadCount,
            List<AdminNotificationResponse> items
    ) {
    }

    public record UnreadCountPayload(
            long unreadCount
    ) {
    }
}
