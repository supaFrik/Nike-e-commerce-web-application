package vn.demo.nike.features.ai.hitl;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import vn.demo.nike.features.user.request.CurrentUserProvider;

import java.math.BigDecimal;

@RestController
@RequestMapping("/internal/ai/hitl-tickets")
@RequiredArgsConstructor
public class AiHitlInternalController {

    private final AiHitlService hitlService;
    private final CurrentUserProvider currentUserProvider;

    public record CreateHitlTicketRequest(
            @NotNull HitlActionType actionType,
            Long targetOrderId,
            Long targetVariantId,
            BigDecimal amountVnd,
            @NotBlank String conversationSummary,
            String retrievedEvidence,
            @NotBlank String proposedPayload
    ) {}

    @PreAuthorize("hasAnyRole('USER','SUPPORT','MANAGER','ADMIN')")
    @PostMapping
    @ResponseStatus(HttpStatus.ACCEPTED)
    public AiHitlService.HitlTicketView createTicket(@Valid @RequestBody CreateHitlTicketRequest req) {
        Long userId = currentUserProvider.getCurrentUserId();
        String role = resolvePrimaryRole();
        return hitlService.createEscalationTicket(
                req.actionType(),
                userId,
                role,
                req.targetOrderId(),
                req.targetVariantId(),
                req.amountVnd(),
                req.conversationSummary(),
                req.retrievedEvidence(),
                req.proposedPayload()
        );
    }

    private String resolvePrimaryRole() {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth == null || auth.getAuthorities() == null) {
            return "ROLE_USER";
        }
        return auth.getAuthorities().stream()
                .map(GrantedAuthority::getAuthority)
                .filter(a -> a.startsWith("ROLE_"))
                .findFirst()
                .orElse("ROLE_USER");
    }
}
