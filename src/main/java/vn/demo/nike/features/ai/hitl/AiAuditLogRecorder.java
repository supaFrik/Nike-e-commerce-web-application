package vn.demo.nike.features.ai.hitl;

import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Component;

@Component
@RequiredArgsConstructor
public class AiAuditLogRecorder {

    private static final int MAX_DETAILS_LENGTH = 1000;

    private final AiAuditLogRepository auditLogRepository;

    public void record(
            Long actorUserId,
            String actorRole,
            String toolName,
            String outcome,
            String targetResource,
            String details
    ) {
        String truncated = details != null && details.length() > MAX_DETAILS_LENGTH
                ? details.substring(0, MAX_DETAILS_LENGTH)
                : details;
        auditLogRepository.save(AiAuditLog.builder()
                .actorUserId(actorUserId)
                .actorRole(actorRole)
                .toolName(toolName)
                .outcome(outcome)
                .targetResource(targetResource)
                .details(truncated)
                .build());
    }
}
