package vn.demo.nike.features.user.entity;

import jakarta.persistence.*;
import lombok.*;
import vn.demo.nike.shared.entity.BaseEntity;

import java.time.LocalDateTime;

@Getter
@Setter
@Builder
@NoArgsConstructor
@AllArgsConstructor
@Entity
@Table(name = "contact_messages")
public class Contact extends BaseEntity {
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id")
    private User user;

    @Column(name = "name", length = 80)
    private String name;

    @Column(name = "email", length = 100, nullable = true)
    private String email;

    @Builder.Default
    @Column(name = "topic", length = 60, nullable = false)
    private String topic = "GENERAL";

    @Column(name = "order_code", length = 40)
    private String orderCode;

    @Column(name = "message", length = 500, nullable = false)
    private String message;

    @Builder.Default
    @Column(name = "status", length = 20, nullable = false)
    private String status = "NEW";

    @Column(name = "admin_note", length = 500)
    private String adminNote;

    @Column(name = "resolved_at")
    private LocalDateTime resolvedAt;
}
