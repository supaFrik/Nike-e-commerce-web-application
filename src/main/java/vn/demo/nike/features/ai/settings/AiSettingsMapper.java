package vn.demo.nike.features.ai.settings;

import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Component;
import vn.demo.nike.features.ai.config.AiProperties;
import vn.demo.nike.features.ai.settings.AiSettingsService.AdminWidgetConfig;
import vn.demo.nike.features.ai.settings.AiSettingsService.AiSettingsView;
import vn.demo.nike.features.ai.settings.AiSettingsService.PublicWidgetConfig;
import vn.demo.nike.features.ai.settings.AiSettingsService.RuntimeLlmConfig;
import vn.demo.nike.features.ai.settings.AiSettingsService.UpdateAiSettingsRequest;

import java.util.List;

@Component
@RequiredArgsConstructor
public class AiSettingsMapper {

    private final AiProperties aiProperties;
    private final AiSecretCipher secretCipher;
    private final AiSettingsValidator validator;

    public void applyDefaults(AiSettings entity) {
        entity.setStorefrontEnabled(true);
        entity.setAdminCopilotEnabled(true);
        entity.setAssistantName(AiSettingsService.DEFAULT_ASSISTANT_NAME);
        entity.setStorefrontGreeting(AiSettingsService.DEFAULT_STOREFRONT_GREETING);
        entity.setAdminGreeting(AiSettingsService.DEFAULT_ADMIN_GREETING);
        entity.setStorefrontQuickPrompts(AiSettingsService.DEFAULT_STOREFRONT_PROMPTS);
        entity.setAdminQuickPrompts(AiSettingsService.DEFAULT_ADMIN_PROMPTS);
        entity.setModelTier("balanced");
        entity.setTemperature(0.3);
        entity.setRagTopK(5);
        entity.setHitlAutoRefundLimit(1_000_000L);
        entity.setEnableFeedback(true);
        entity.setLlmProvider(AiSettingsService.DEFAULT_LLM_PROVIDER);
        entity.setLlmModel(AiSettingsService.DEFAULT_LLM_MODEL);
        entity.setLlmApiBase(AiSettingsService.DEFAULT_LLM_API_BASE);
        entity.setLlmApiKeyEncrypted(null);
        entity.setStorefrontSubtitle(AiSettingsService.DEFAULT_STOREFRONT_SUBTITLE);
        entity.setStorefrontPlaceholder(AiSettingsService.DEFAULT_STOREFRONT_PLACEHOLDER);
        entity.setStorefrontTooltip(AiSettingsService.DEFAULT_STOREFRONT_TOOLTIP);
        entity.setAdminAssistantName(AiSettingsService.DEFAULT_ADMIN_ASSISTANT_NAME);
        entity.setAdminSubtitle(AiSettingsService.DEFAULT_ADMIN_SUBTITLE);
        entity.setAdminPlaceholder(AiSettingsService.DEFAULT_ADMIN_PLACEHOLDER);
        entity.setIdleNudgeEnabled(true);
        entity.setIdleNudgeDelaySec(20);
        entity.setIdleNudgeMessages(AiSettingsService.DEFAULT_IDLE_NUDGE_MESSAGES);
        entity.setMascotIdleAnimation(true);
        entity.setAccentColor(AiSettingsService.DEFAULT_ACCENT_COLOR);
    }

    public void applyUpdate(AiSettings entity, UpdateAiSettingsRequest req) {
        entity.setStorefrontEnabled(req.storefrontEnabled());
        entity.setAdminCopilotEnabled(req.adminCopilotEnabled());
        entity.setAssistantName(validator.sanitize(req.assistantName(), AiSettingsService.DEFAULT_ASSISTANT_NAME, 80));
        entity.setStorefrontGreeting(validator.sanitize(req.storefrontGreeting(), AiSettingsService.DEFAULT_STOREFRONT_GREETING, 600));
        entity.setAdminGreeting(validator.sanitize(req.adminGreeting(), AiSettingsService.DEFAULT_ADMIN_GREETING, 600));
        entity.setStorefrontQuickPrompts(validator.joinPrompts(req.storefrontQuickPrompts(), AiSettingsService.DEFAULT_STOREFRONT_PROMPTS));
        entity.setAdminQuickPrompts(validator.joinPrompts(req.adminQuickPrompts(), AiSettingsService.DEFAULT_ADMIN_PROMPTS));
        entity.setModelTier(validator.normalizeTier(req.modelTier()));
        entity.setTemperature(validator.clampTemperature(req.temperature()));
        entity.setRagTopK(validator.clampRagTopK(req.ragTopK()));
        entity.setHitlAutoRefundLimit(validator.clampHitlAutoRefundLimit(req.hitlAutoRefundLimit()));
        entity.setEnableFeedback(req.enableFeedback());

        applyLlmProviderUpdate(entity, req);
        applyWidgetCustomizationUpdate(entity, req);
    }

    public AiSettingsView toView(AiSettings e) {
        String plain = secretCipher.decrypt(e.getLlmApiKeyEncrypted());
        boolean hasKey = plain != null && !plain.isBlank();
        List<String> nudgeMsgs = validator.splitPromptsOrDefault(
                e.getIdleNudgeMessages(), AiSettingsService.DEFAULT_IDLE_NUDGE_MESSAGES
        );
        return new AiSettingsView(
                e.isStorefrontEnabled(),
                e.isAdminCopilotEnabled(),
                e.getAssistantName(),
                e.getStorefrontGreeting(),
                e.getAdminGreeting(),
                validator.splitPrompts(e.getStorefrontQuickPrompts()),
                validator.splitPrompts(e.getAdminQuickPrompts()),
                e.getModelTier(),
                e.getTemperature(),
                e.getRagTopK(),
                e.getHitlAutoRefundLimit(),
                e.isEnableFeedback(),
                validator.normalizeProvider(e.getLlmProvider()),
                validator.sanitize(e.getLlmModel(), AiSettingsService.DEFAULT_LLM_MODEL, 120),
                e.getLlmApiBase() != null ? e.getLlmApiBase() : "",
                hasKey,
                hasKey ? secretCipher.mask(plain) : "",
                aiProperties.sidecarUrl(),
                aiProperties.proxyTimeoutMs(),
                e.getUpdateDate() != null ? e.getUpdateDate() : e.getCreateDate(),
                validator.sanitize(e.getStorefrontSubtitle(), AiSettingsService.DEFAULT_STOREFRONT_SUBTITLE, 100),
                validator.sanitize(e.getStorefrontPlaceholder(), AiSettingsService.DEFAULT_STOREFRONT_PLACEHOLDER, 160),
                validator.sanitize(e.getStorefrontTooltip(), AiSettingsService.DEFAULT_STOREFRONT_TOOLTIP, 80),
                validator.sanitize(e.getAdminAssistantName(), AiSettingsService.DEFAULT_ADMIN_ASSISTANT_NAME, 80),
                validator.sanitize(e.getAdminSubtitle(), AiSettingsService.DEFAULT_ADMIN_SUBTITLE, 100),
                validator.sanitize(e.getAdminPlaceholder(), AiSettingsService.DEFAULT_ADMIN_PLACEHOLDER, 160),
                e.isIdleNudgeEnabled(),
                validator.clampIdleNudgeDelaySec(e.getIdleNudgeDelaySec()),
                nudgeMsgs,
                e.isMascotIdleAnimation(),
                validator.normalizeHexColor(e.getAccentColor())
        );
    }

    public PublicWidgetConfig toPublicWidgetConfig(AiSettings entity) {
        List<String> nudgeMsgs = validator.splitPromptsOrDefault(
                entity.getIdleNudgeMessages(), AiSettingsService.DEFAULT_IDLE_NUDGE_MESSAGES
        );
        return new PublicWidgetConfig(
                entity.isStorefrontEnabled(),
                validator.sanitize(entity.getAssistantName(), AiSettingsService.DEFAULT_ASSISTANT_NAME, 80),
                validator.sanitize(entity.getStorefrontSubtitle(), AiSettingsService.DEFAULT_STOREFRONT_SUBTITLE, 100),
                validator.sanitize(entity.getStorefrontPlaceholder(), AiSettingsService.DEFAULT_STOREFRONT_PLACEHOLDER, 160),
                validator.sanitize(entity.getStorefrontTooltip(), AiSettingsService.DEFAULT_STOREFRONT_TOOLTIP, 80),
                entity.getStorefrontGreeting(),
                validator.splitPrompts(entity.getStorefrontQuickPrompts()),
                entity.isEnableFeedback(),
                entity.isIdleNudgeEnabled(),
                validator.clampIdleNudgeDelaySec(entity.getIdleNudgeDelaySec()),
                nudgeMsgs,
                entity.isMascotIdleAnimation(),
                validator.normalizeHexColor(entity.getAccentColor())
        );
    }

    public AdminWidgetConfig toAdminWidgetConfig(AiSettings entity) {
        return new AdminWidgetConfig(
                entity.isAdminCopilotEnabled(),
                validator.sanitize(entity.getAdminAssistantName(), AiSettingsService.DEFAULT_ADMIN_ASSISTANT_NAME, 80),
                validator.sanitize(entity.getAdminSubtitle(), AiSettingsService.DEFAULT_ADMIN_SUBTITLE, 100),
                validator.sanitize(entity.getAdminPlaceholder(), AiSettingsService.DEFAULT_ADMIN_PLACEHOLDER, 160),
                entity.getAdminGreeting(),
                validator.splitPrompts(entity.getAdminQuickPrompts()),
                entity.isEnableFeedback(),
                entity.isMascotIdleAnimation(),
                validator.normalizeHexColor(entity.getAccentColor())
        );
    }

    public RuntimeLlmConfig toRuntimeLlmConfig(AiSettings entity) {
        String decryptedKey = secretCipher.decrypt(entity.getLlmApiKeyEncrypted());
        return new RuntimeLlmConfig(
                validator.normalizeProvider(entity.getLlmProvider()),
                validator.sanitize(entity.getLlmModel(), AiSettingsService.DEFAULT_LLM_MODEL, 120),
                validator.sanitizeNullable(entity.getLlmApiBase(), 255),
                decryptedKey != null ? decryptedKey : "",
                entity.getTemperature(),
                entity.getRagTopK(),
                entity.getModelTier()
        );
    }

    private void applyLlmProviderUpdate(AiSettings entity, UpdateAiSettingsRequest req) {
        String provider = validator.normalizeProvider(req.llmProvider());
        entity.setLlmProvider(provider);
        entity.setLlmModel(validator.sanitize(req.llmModel(), validator.defaultModelFor(provider), 120));
        String apiBase = validator.sanitizeNullable(req.llmApiBase(), 255);
        if (apiBase == null) {
            apiBase = validator.defaultApiBaseFor(provider);
        }
        entity.setLlmApiBase(apiBase);

        if (Boolean.TRUE.equals(req.clearApiKey())) {
            entity.setLlmApiKeyEncrypted(null);
        } else if (req.llmApiKey() != null && !req.llmApiKey().isBlank()) {
            entity.setLlmApiKeyEncrypted(secretCipher.encrypt(req.llmApiKey()));
        }
    }

    private void applyWidgetCustomizationUpdate(AiSettings entity, UpdateAiSettingsRequest req) {
        entity.setStorefrontSubtitle(validator.sanitize(req.storefrontSubtitle(), AiSettingsService.DEFAULT_STOREFRONT_SUBTITLE, 100));
        entity.setStorefrontPlaceholder(validator.sanitize(req.storefrontPlaceholder(), AiSettingsService.DEFAULT_STOREFRONT_PLACEHOLDER, 160));
        entity.setStorefrontTooltip(validator.sanitize(req.storefrontTooltip(), AiSettingsService.DEFAULT_STOREFRONT_TOOLTIP, 80));
        entity.setAdminAssistantName(validator.sanitize(req.adminAssistantName(), AiSettingsService.DEFAULT_ADMIN_ASSISTANT_NAME, 80));
        entity.setAdminSubtitle(validator.sanitize(req.adminSubtitle(), AiSettingsService.DEFAULT_ADMIN_SUBTITLE, 100));
        entity.setAdminPlaceholder(validator.sanitize(req.adminPlaceholder(), AiSettingsService.DEFAULT_ADMIN_PLACEHOLDER, 160));
        entity.setIdleNudgeEnabled(req.idleNudgeEnabled() == null || req.idleNudgeEnabled());
        int delaySec = req.idleNudgeDelaySec() != null ? req.idleNudgeDelaySec() : 20;
        entity.setIdleNudgeDelaySec(validator.clampIdleNudgeDelaySec(delaySec));
        entity.setIdleNudgeMessages(validator.joinPrompts(req.idleNudgeMessages(), AiSettingsService.DEFAULT_IDLE_NUDGE_MESSAGES));
        entity.setMascotIdleAnimation(req.mascotIdleAnimation() == null || req.mascotIdleAnimation());
        entity.setAccentColor(validator.normalizeHexColor(req.accentColor()));
    }
}
