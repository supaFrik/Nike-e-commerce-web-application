package vn.demo.nike.features.admin.notification.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "admin_notifications")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class AdminNotification {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "category", length = 32, nullable = false)
    private String category; // ORDER, STOCK, HITL, SYSTEM

    @Column(name = "severity", length = 16, nullable = false)
    @Builder.Default
    private String severity = "INFO"; // INFO, WARN, DANGER, SUCCESS

    @Column(name = "title", length = 180, nullable = false)
    private String title;

    @Column(name = "message", length = 500, nullable = false)
    private String message;

    @Column(name = "target_url", length = 255)
    private String targetUrl;

    @Column(name = "source_key", length = 120, nullable = false, unique = true)
    private String sourceKey;

    @Column(name = "is_read", nullable = false)
    @Builder.Default
    private boolean read = false;

    @Column(name = "read_at")
    private LocalDateTime readAt;

    @Column(name = "created_at", nullable = false, updatable = false)
    @Builder.Default
    private LocalDateTime createdAt = LocalDateTime.now();
}
