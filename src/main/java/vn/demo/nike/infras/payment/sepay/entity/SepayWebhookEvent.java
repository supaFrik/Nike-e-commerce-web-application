package vn.demo.nike.infras.payment.sepay.entity;

import jakarta.persistence.*;
import lombok.*;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "sepay_webhook_event")
@Getter
@Setter
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class SepayWebhookEvent {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "sepay_id", unique = true, nullable = false)
    private Long sepayId;

    @Column(name = "order_id")
    private Long orderId;

    @Column(name = "code", length = 50)
    private String code;

    @Column(name = "reference_code", length = 100)
    private String referenceCode;

    @Column(name = "transfer_amount", precision = 15, scale = 2, nullable = false)
    private BigDecimal transferAmount;

    @Column(nullable = false)
    private Boolean verdict;

    @Lob
    @Column(name = "raw_payload", columnDefinition = "LONGTEXT")
    private String rawPayload;

    @Column(name = "created_at", nullable = false)
    private LocalDateTime createdAt;
}
