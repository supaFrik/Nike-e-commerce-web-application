package vn.demo.nike.features.ai.hitl;

import jakarta.persistence.*;
import lombok.*;
import vn.demo.nike.shared.entity.BaseEntity;

@Getter
@Setter
@Builder
@NoArgsConstructor
@AllArgsConstructor
@Entity
@Table(name = "ai_audit_logs")
public class AiAuditLog extends BaseEntity {

    @Column(name = "actor_user_id")
    private Long actorUserId;

    @Column(name = "actor_role", length = 30, nullable = false)
    private String actorRole;

    @Column(name = "tool_name", length = 80, nullable = false)
    private String toolName;

    @Column(name = "outcome", length = 40, nullable = false)
    private String outcome;

    @Column(name = "target_resource", length = 120)
    private String targetResource;

    @Column(name = "details", length = 1000)
    private String details;
}
