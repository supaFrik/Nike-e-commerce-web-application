package vn.demo.nike.features.ai.feedback;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import lombok.RequiredArgsConstructor;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.*;

@Controller
@RequiredArgsConstructor
public class AiFeedbackController {

    private final AiFeedbackAndKpiService feedbackService;

    public record FeedbackRequest(
            @NotBlank @Size(max = 100) String traceId,
            @NotBlank @Pattern(regexp = "(?i)^(UP|DOWN)$") String rating,
            @Size(max = 1000) String comment,
            @Size(max = 10) String locale
    ) {}

    @PostMapping("/api/ai/feedback")
    @ResponseBody
    public AiFeedbackAndKpiService.FeedbackView storefrontFeedback(@Valid @RequestBody FeedbackRequest req) {
        return feedbackService.submitFeedback(req.traceId(), "storefront", req.rating(), req.comment(), primaryRole(), req.locale());
    }

    @PreAuthorize("hasAnyRole('SUPPORT','MANAGER','ADMIN')")
    @PostMapping("/admin/api/ai/feedback")
    @ResponseBody
    public AiFeedbackAndKpiService.FeedbackView adminFeedback(@Valid @RequestBody FeedbackRequest req) {
        return feedbackService.submitFeedback(req.traceId(), "admin", req.rating(), req.comment(), primaryRole(), req.locale());
    }

    @PreAuthorize("hasAnyRole('GUEST','USER','SUPPORT','MANAGER','ADMIN')")
    @PostMapping("/internal/ai/feedback")
    @ResponseBody
    public AiFeedbackAndKpiService.FeedbackView internalFeedback(@Valid @RequestBody FeedbackRequest req) {
        return feedbackService.submitFeedback(req.traceId(), "storefront", req.rating(), req.comment(), primaryRole(), req.locale());
    }

    @PreAuthorize("hasAnyRole('SUPPORT','MANAGER','ADMIN')")
    @GetMapping("/admin/ai/kpis")
    public String kpiDashboardPage() {
        return "administrator/ai/kpis";
    }

    @PreAuthorize("hasAnyRole('SUPPORT','MANAGER','ADMIN')")
    @GetMapping("/admin/api/ai/kpis")
    @ResponseBody
    public AiFeedbackAndKpiService.AiBusinessKpiDto getKpis() {
        return feedbackService.getBusinessKpis();
    }

    @PreAuthorize("hasAnyRole('MANAGER','ADMIN')")
    @PostMapping("/admin/api/ai/feedback/{id}/curate")
    @ResponseBody
    public AiFeedbackAndKpiService.FeedbackView curateFeedback(@PathVariable Long id) {
        return feedbackService.markCuratedForEval(id);
    }

    private String primaryRole() {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth == null || auth.getAuthorities() == null) {
            return "ROLE_GUEST";
        }
        return auth.getAuthorities().stream()
                .map(GrantedAuthority::getAuthority)
                .filter(a -> a.startsWith("ROLE_"))
                .findFirst()
                .orElse("ROLE_GUEST");
    }
}
