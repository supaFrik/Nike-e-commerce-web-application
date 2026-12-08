package vn.demo.nike.features.ai.hitl;

import jakarta.persistence.*;
import lombok.*;
import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.type.SqlTypes;
import vn.demo.nike.shared.entity.BaseEntity;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Getter
@Setter
@Builder
@NoArgsConstructor
@AllArgsConstructor
@Entity
@Table(name = "ai_hitl_tickets")
public class AiHitlTicket extends BaseEntity {

    @Version
    @Builder.Default
    @Column(name = "version", nullable = false)
    private Long version = 0L;

    @Enumerated(EnumType.STRING)
    @JdbcTypeCode(SqlTypes.VARCHAR)
    @Column(name = "action_type", length = 40, nullable = false)
    private HitlActionType actionType;

    @Enumerated(EnumType.STRING)
    @JdbcTypeCode(SqlTypes.VARCHAR)
    @Builder.Default
    @Column(name = "status", length = 30, nullable = false)
    private HitlStatus status = HitlStatus.PENDING_APPROVAL;

    @Column(name = "requester_user_id")
    private Long requesterUserId;

    @Column(name = "requester_role", length = 30, nullable = false)
    private String requesterRole;

    @Column(name = "target_order_id")
    private Long targetOrderId;

    @Column(name = "target_variant_id")
    private Long targetVariantId;

    @Column(name = "amount_vnd", precision = 15, scale = 2)
    private BigDecimal amountVnd;

    @Column(name = "conversation_summary", columnDefinition = "LONGTEXT", nullable = false)
    private String conversationSummary;

    @Column(name = "retrieved_evidence", columnDefinition = "LONGTEXT")
    private String retrievedEvidence;

    @Column(name = "proposed_payload", columnDefinition = "LONGTEXT", nullable = false)
    private String proposedPayload;

    @Column(name = "reviewer_user_id")
    private Long reviewerUserId;

    @Column(name = "decision_rationale", length = 1000)
    private String decisionRationale;

    @Column(name = "reviewed_at")
    private LocalDateTime reviewedAt;
}
