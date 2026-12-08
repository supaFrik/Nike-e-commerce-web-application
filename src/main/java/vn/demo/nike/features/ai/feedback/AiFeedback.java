package vn.demo.nike.features.ai.feedback;

import jakarta.persistence.*;
import lombok.*;
import vn.demo.nike.shared.entity.BaseEntity;

@Getter
@Setter
@Builder
@NoArgsConstructor
@AllArgsConstructor
@Entity
@Table(name = "ai_feedback")
public class AiFeedback extends BaseEntity {

    @Column(name = "trace_id", length = 100, nullable = false)
    private String traceId;

    @Column(name = "channel", length = 30, nullable = false)
    private String channel;

    @Column(name = "rating", length = 10, nullable = false)
    private String rating; // UP | DOWN

    @Column(name = "comment", length = 1000)
    private String comment;

    @Column(name = "user_role", length = 30, nullable = false)
    private String userRole;

    @Column(name = "locale", length = 10)
    private String locale;

    @Builder.Default
    @Column(name = "curated_for_eval", nullable = false)
    private boolean curatedForEval = false;
}
