package vn.demo.nike.features.ai.hitl;

import lombok.RequiredArgsConstructor;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.*;
import vn.demo.nike.features.user.request.CurrentUserProvider;

import java.util.List;

@Controller
@RequiredArgsConstructor
public class AdminAiHitlController {

    private final AiHitlService hitlService;
    private final CurrentUserProvider currentUserProvider;

    public record HitlDecisionRequest(String rationale) {}

    @PreAuthorize("hasAnyRole('SUPPORT','MANAGER','ADMIN')")
    @GetMapping("/admin/ai/hitl")
    public String hitlQueuePage() {
        return "administrator/ai/hitl-queue";
    }

    @PreAuthorize("hasAnyRole('SUPPORT','MANAGER','ADMIN')")
    @GetMapping("/admin/api/ai/hitl-tickets")
    @ResponseBody
    public List<AiHitlService.HitlTicketView> listTickets(
            @RequestParam(required = false) HitlStatus status
    ) {
        return hitlService.listTickets(status);
    }

    @PreAuthorize("hasAnyRole('MANAGER','ADMIN')")
    @PostMapping("/admin/api/ai/hitl-tickets/{id}/approve")
    @ResponseBody
    public AiHitlService.HitlTicketView approveTicket(
            @PathVariable Long id,
            @RequestBody(required = false) HitlDecisionRequest req
    ) {
        return hitlService.approveTicket(
                id,
                currentUserProvider.getCurrentUserId(),
                primaryRole(),
                req != null ? req.rationale() : null
        );
    }

    @PreAuthorize("hasAnyRole('MANAGER','ADMIN')")
    @PostMapping("/admin/api/ai/hitl-tickets/{id}/reject")
    @ResponseBody
    public AiHitlService.HitlTicketView rejectTicket(
            @PathVariable Long id,
            @RequestBody(required = false) HitlDecisionRequest req
    ) {
        return hitlService.rejectTicket(
                id,
                currentUserProvider.getCurrentUserId(),
                primaryRole(),
                req != null ? req.rationale() : null
        );
    }

    private String primaryRole() {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth == null || auth.getAuthorities() == null) {
            return "ROLE_ADMIN";
        }
        return auth.getAuthorities().stream()
                .map(GrantedAuthority::getAuthority)
                .filter(a -> a.startsWith("ROLE_"))
                .findFirst()
                .orElse("ROLE_ADMIN");
    }
}
