package vn.demo.nike.features.ai.settings;

import lombok.RequiredArgsConstructor;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.*;

@Controller
@RequiredArgsConstructor
public class AiSettingsController {

    private final AiSettingsService settingsService;

    @PreAuthorize("hasAnyRole('SUPPORT','MANAGER','ADMIN')")
    @GetMapping("/admin/ai/settings")
    public String settingsPage() {
        return "administrator/ai/settings";
    }

    @PreAuthorize("hasAnyRole('SUPPORT','MANAGER','ADMIN')")
    @GetMapping("/admin/api/ai/settings")
    @ResponseBody
    public AiSettingsService.AiSettingsView getSettings() {
        return settingsService.getSettings();
    }

    @PreAuthorize("hasAnyRole('MANAGER','ADMIN')")
    @PutMapping("/admin/api/ai/settings")
    @ResponseBody
    public AiSettingsService.AiSettingsView updateSettings(
            @RequestBody AiSettingsService.UpdateAiSettingsRequest request
    ) {
        return settingsService.updateSettings(request);
    }

    @PreAuthorize("hasAnyRole('MANAGER','ADMIN')")
    @PostMapping("/admin/api/ai/settings/reset")
    @ResponseBody
    public AiSettingsService.AiSettingsView resetSettings() {
        return settingsService.resetDefaults();
    }

    @PreAuthorize("hasAnyRole('MANAGER','ADMIN')")
    @PostMapping("/admin/api/ai/settings/test-llm")
    @ResponseBody
    public AiSettingsService.TestLlmResult testLlmConnection(
            @RequestBody(required = false) AiSettingsService.TestLlmRequest request
    ) {
        return settingsService.testLlmConnection(request);
    }

    @PreAuthorize("hasAnyRole('SUPPORT','MANAGER','ADMIN')")
    @GetMapping("/admin/api/ai/widget-config")
    @ResponseBody
    public AiSettingsService.AdminWidgetConfig getAdminWidgetConfig() {
        return settingsService.getAdminWidgetConfig();
    }

    @GetMapping("/api/ai/widget-config")
    @ResponseBody
    public AiSettingsService.PublicWidgetConfig getPublicWidgetConfig() {
        return settingsService.getPublicWidgetConfig();
    }

    /**
     * Internal service-to-service endpoint protected by AiInternalServiceAuthFilter
     * (X-Internal-Service-Token) so ai-agent hot-reloads provider/model/key without .env edits.
     */
    @GetMapping("/internal/ai/runtime-llm-config")
    @ResponseBody
    public AiSettingsService.RuntimeLlmConfig getRuntimeLlmConfig() {
        return settingsService.getRuntimeLlmConfig();
    }
}
