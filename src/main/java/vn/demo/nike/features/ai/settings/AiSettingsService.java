package vn.demo.nike.features.ai.settings;

import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.demo.nike.features.ai.config.AiProperties;
import vn.demo.nike.features.ai.security.AiInternalServiceAuthFilter;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.time.Duration;
import java.time.LocalDateTime;
import java.util.Arrays;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class AiSettingsService {

    public static final String DEFAULT_ASSISTANT_NAME = "VietWear AI";
    public static final String DEFAULT_STOREFRONT_GREETING =
            "Xin chào! Tôi là VietWear AI. Tôi có thể tư vấn chọn size giày Nike, gợi ý sản phẩm hoặc kiểm tra tình trạng đơn hàng của bạn.";
    public static final String DEFAULT_ADMIN_GREETING =
            "Nike Direct AI Copilot sẵn sàng. Hãy hỏi về trạng thái đơn hàng, tồn kho SKU, Customer 360 hoặc quy trình SOP nội bộ.";
    public static final String DEFAULT_STOREFRONT_PROMPTS = String.join("\n",
            "Hướng dẫn chọn size giày Nike",
            "Gợi ý giày chạy bộ nam",
            "Kiểm tra tình trạng đơn hàng",
            "Chính sách đổi trả 30 ngày"
    );
    public static final String DEFAULT_ADMIN_PROMPTS = String.join("\n",
            "Tổng hợp đơn hàng chờ xử lý",
            "Kiểm tra SKU sắp hết hàng",
            "Tra cứu quy trình hoàn tiền SOP"
    );
    public static final String DEFAULT_LLM_PROVIDER = "openrouter";
    public static final String DEFAULT_LLM_MODEL = "meta-llama/llama-3.3-70b-instruct:free";
    public static final String DEFAULT_LLM_API_BASE = "https://openrouter.ai/api/v1";
    public static final String DEFAULT_STOREFRONT_SUBTITLE = "Trợ lý mua sắm 24/7";
    public static final String DEFAULT_STOREFRONT_PLACEHOLDER = "Hỏi về sản phẩm, chọn size, đơn hàng...";
    public static final String DEFAULT_STOREFRONT_TOOLTIP = "Chat với VietWear AI";
    public static final String DEFAULT_ADMIN_ASSISTANT_NAME = "Nike Direct AI Copilot";
    public static final String DEFAULT_ADMIN_SUBTITLE = "Internal Ops Assistant";
    public static final String DEFAULT_ADMIN_PLACEHOLDER = "Truy vấn đơn hàng, tồn kho SKU, Customer 360, SOP...";
    public static final String DEFAULT_IDLE_NUDGE_MESSAGES = String.join("\n",
            "Bạn đã ưng ý đôi giày nào chưa? Nhắn Bloub tư vấn nhanh nhé!",
            "Nay VietWear có đơn sale đấy, kiểm tra ngay đi nhé!",
            "Cần tìm giày chạy bộ nam dưới 3 triệu hay chọn size chuẩn? Hỏi mình ngay!",
            "Miễn phí giao hàng cho đơn từ 1.500.000₫ — xem mẫu nổi bật hôm nay nhé!"
    );
    public static final String DEFAULT_ACCENT_COLOR = "#111111";

    private final AiSettingsRepository repository;
    private final AiProperties aiProperties;
    private final AiSecretCipher secretCipher;
    private final ObjectMapper objectMapper;

    public record AiSettingsView(
            boolean storefrontEnabled,
            boolean adminCopilotEnabled,
            String assistantName,
            String storefrontGreeting,
            String adminGreeting,
            List<String> storefrontQuickPrompts,
            List<String> adminQuickPrompts,
            String modelTier,
            double temperature,
            int ragTopK,
            long hitlAutoRefundLimit,
            boolean enableFeedback,
            String llmProvider,
            String llmModel,
            String llmApiBase,
            boolean hasApiKey,
            String apiKeyMasked,
            String sidecarUrl,
            int proxyTimeoutMs,
            LocalDateTime updatedAt,
            String storefrontSubtitle,
            String storefrontPlaceholder,
            String storefrontTooltip,
            String adminAssistantName,
            String adminSubtitle,
            String adminPlaceholder,
            boolean idleNudgeEnabled,
            int idleNudgeDelaySec,
            List<String> idleNudgeMessages,
            boolean mascotIdleAnimation,
            String accentColor
    ) {}

    public record PublicWidgetConfig(
            boolean storefrontEnabled,
            String assistantName,
            String subtitle,
            String placeholder,
            String tooltip,
            String greeting,
            List<String> quickPrompts,
            boolean enableFeedback,
            boolean idleNudgeEnabled,
            int idleNudgeDelaySec,
            List<String> idleNudgeMessages,
            boolean mascotIdleAnimation,
            String accentColor
    ) {}

    public record AdminWidgetConfig(
            boolean adminCopilotEnabled,
            String assistantName,
            String subtitle,
            String placeholder,
            String greeting,
            List<String> quickPrompts,
            boolean enableFeedback,
            boolean mascotIdleAnimation,
            String accentColor
    ) {}

    public record RuntimeLlmConfig(
            String provider,
            String model,
            String apiBase,
            String apiKey,
            double temperature,
            int ragTopK,
            String modelTier
    ) {}

    public record UpdateAiSettingsRequest(
            boolean storefrontEnabled,
            boolean adminCopilotEnabled,
            String assistantName,
            String storefrontGreeting,
            String adminGreeting,
            List<String> storefrontQuickPrompts,
            List<String> adminQuickPrompts,
            String modelTier,
            double temperature,
            int ragTopK,
            long hitlAutoRefundLimit,
            boolean enableFeedback,
            String llmProvider,
            String llmModel,
            String llmApiBase,
            String llmApiKey,
            Boolean clearApiKey,
            String storefrontSubtitle,
            String storefrontPlaceholder,
            String storefrontTooltip,
            String adminAssistantName,
            String adminSubtitle,
            String adminPlaceholder,
            Boolean idleNudgeEnabled,
            Integer idleNudgeDelaySec,
            List<String> idleNudgeMessages,
            Boolean mascotIdleAnimation,
            String accentColor
    ) {}

    public record TestLlmRequest(
            String llmProvider,
            String llmModel,
            String llmApiBase,
            String llmApiKey
    ) {}

    public record TestLlmResult(
            boolean ok,
            String provider,
            String model,
            long latencyMs,
            String reply,
            String error
    ) {}

    @Transactional
    public AiSettingsView getSettings() {
        return toView(getOrCreateSingleton());
    }

    @Transactional
    public PublicWidgetConfig getPublicWidgetConfig() {
        AiSettings entity = getOrCreateSingleton();
        List<String> nudgeMsgs = splitPrompts(entity.getIdleNudgeMessages());
        if (nudgeMsgs.isEmpty()) {
            nudgeMsgs = splitPrompts(DEFAULT_IDLE_NUDGE_MESSAGES);
        }
        return new PublicWidgetConfig(
                entity.isStorefrontEnabled(),
                sanitize(entity.getAssistantName(), DEFAULT_ASSISTANT_NAME, 80),
                sanitize(entity.getStorefrontSubtitle(), DEFAULT_STOREFRONT_SUBTITLE, 100),
                sanitize(entity.getStorefrontPlaceholder(), DEFAULT_STOREFRONT_PLACEHOLDER, 160),
                sanitize(entity.getStorefrontTooltip(), DEFAULT_STOREFRONT_TOOLTIP, 80),
                entity.getStorefrontGreeting(),
                splitPrompts(entity.getStorefrontQuickPrompts()),
                entity.isEnableFeedback(),
                entity.isIdleNudgeEnabled(),
                Math.max(5, Math.min(120, entity.getIdleNudgeDelaySec())),
                nudgeMsgs,
                entity.isMascotIdleAnimation(),
                normalizeHexColor(entity.getAccentColor())
        );
    }

    @Transactional
    public AdminWidgetConfig getAdminWidgetConfig() {
        AiSettings entity = getOrCreateSingleton();
        return new AdminWidgetConfig(
                entity.isAdminCopilotEnabled(),
                sanitize(entity.getAdminAssistantName(), DEFAULT_ADMIN_ASSISTANT_NAME, 80),
                sanitize(entity.getAdminSubtitle(), DEFAULT_ADMIN_SUBTITLE, 100),
                sanitize(entity.getAdminPlaceholder(), DEFAULT_ADMIN_PLACEHOLDER, 160),
                entity.getAdminGreeting(),
                splitPrompts(entity.getAdminQuickPrompts()),
                entity.isEnableFeedback(),
                entity.isMascotIdleAnimation(),
                normalizeHexColor(entity.getAccentColor())
        );
    }

    @Transactional
    public RuntimeLlmConfig getRuntimeLlmConfig() {
        AiSettings entity = getOrCreateSingleton();
        String decryptedKey = secretCipher.decrypt(entity.getLlmApiKeyEncrypted());
        return new RuntimeLlmConfig(
                normalizeProvider(entity.getLlmProvider()),
                sanitize(entity.getLlmModel(), DEFAULT_LLM_MODEL, 120),
                sanitizeNullable(entity.getLlmApiBase(), 255),
                decryptedKey != null ? decryptedKey : "",
                entity.getTemperature(),
                entity.getRagTopK(),
                entity.getModelTier()
        );
    }

    @Transactional
    public AiSettingsView updateSettings(UpdateAiSettingsRequest req) {
        AiSettings entity = getOrCreateSingleton();
        entity.setStorefrontEnabled(req.storefrontEnabled());
        entity.setAdminCopilotEnabled(req.adminCopilotEnabled());
        entity.setAssistantName(sanitize(req.assistantName(), DEFAULT_ASSISTANT_NAME, 80));
        entity.setStorefrontGreeting(sanitize(req.storefrontGreeting(), DEFAULT_STOREFRONT_GREETING, 600));
        entity.setAdminGreeting(sanitize(req.adminGreeting(), DEFAULT_ADMIN_GREETING, 600));
        entity.setStorefrontQuickPrompts(joinPrompts(req.storefrontQuickPrompts(), DEFAULT_STOREFRONT_PROMPTS));
        entity.setAdminQuickPrompts(joinPrompts(req.adminQuickPrompts(), DEFAULT_ADMIN_PROMPTS));
        entity.setModelTier(normalizeTier(req.modelTier()));
        entity.setTemperature(Math.max(0.0, Math.min(1.0, Math.round(req.temperature() * 100.0) / 100.0)));
        entity.setRagTopK(Math.max(1, Math.min(15, req.ragTopK())));
        entity.setHitlAutoRefundLimit(Math.max(0L, Math.min(100_000_000L, req.hitlAutoRefundLimit())));
        entity.setEnableFeedback(req.enableFeedback());

        String provider = normalizeProvider(req.llmProvider());
        entity.setLlmProvider(provider);
        entity.setLlmModel(sanitize(req.llmModel(), defaultModelFor(provider), 120));
        String apiBase = sanitizeNullable(req.llmApiBase(), 255);
        if (apiBase == null) {
            apiBase = defaultApiBaseFor(provider);
        }
        entity.setLlmApiBase(apiBase);

        if (Boolean.TRUE.equals(req.clearApiKey())) {
            entity.setLlmApiKeyEncrypted(null);
        } else if (req.llmApiKey() != null && !req.llmApiKey().isBlank()) {
            entity.setLlmApiKeyEncrypted(secretCipher.encrypt(req.llmApiKey()));
        }

        entity.setStorefrontSubtitle(sanitize(req.storefrontSubtitle(), DEFAULT_STOREFRONT_SUBTITLE, 100));
        entity.setStorefrontPlaceholder(sanitize(req.storefrontPlaceholder(), DEFAULT_STOREFRONT_PLACEHOLDER, 160));
        entity.setStorefrontTooltip(sanitize(req.storefrontTooltip(), DEFAULT_STOREFRONT_TOOLTIP, 80));
        entity.setAdminAssistantName(sanitize(req.adminAssistantName(), DEFAULT_ADMIN_ASSISTANT_NAME, 80));
        entity.setAdminSubtitle(sanitize(req.adminSubtitle(), DEFAULT_ADMIN_SUBTITLE, 100));
        entity.setAdminPlaceholder(sanitize(req.adminPlaceholder(), DEFAULT_ADMIN_PLACEHOLDER, 160));
        entity.setIdleNudgeEnabled(req.idleNudgeEnabled() == null || req.idleNudgeEnabled());
        int delaySec = req.idleNudgeDelaySec() != null ? req.idleNudgeDelaySec() : 20;
        entity.setIdleNudgeDelaySec(Math.max(5, Math.min(120, delaySec)));
        entity.setIdleNudgeMessages(joinPrompts(req.idleNudgeMessages(), DEFAULT_IDLE_NUDGE_MESSAGES));
        entity.setMascotIdleAnimation(req.mascotIdleAnimation() == null || req.mascotIdleAnimation());
        entity.setAccentColor(normalizeHexColor(req.accentColor()));

        return toView(repository.save(entity));
    }

    @Transactional
    public AiSettingsView resetDefaults() {
        AiSettings entity = getOrCreateSingleton();
        applyDefaults(entity);
        return toView(repository.save(entity));
    }

    @Transactional(readOnly = true)
    public TestLlmResult testLlmConnection(TestLlmRequest req) {
        AiSettings entity = getOrCreateSingleton();
        String provider = normalizeProvider(req != null && req.llmProvider() != null ? req.llmProvider() : entity.getLlmProvider());
        String model = sanitize(req != null && req.llmModel() != null ? req.llmModel() : entity.getLlmModel(), defaultModelFor(provider), 120);
        String apiBase = req != null && req.llmApiBase() != null
                ? sanitizeNullable(req.llmApiBase(), 255)
                : sanitizeNullable(entity.getLlmApiBase(), 255);
        String apiKey = (req != null && req.llmApiKey() != null && !req.llmApiKey().isBlank())
                ? req.llmApiKey().trim()
                : secretCipher.decrypt(entity.getLlmApiKeyEncrypted());

        long started = System.currentTimeMillis();
        try {
            Map<String, Object> body = new LinkedHashMap<>();
            body.put("provider", provider);
            body.put("model", model);
            body.put("apiBase", apiBase != null ? apiBase : "");
            body.put("apiKey", apiKey != null ? apiKey : "");

            HttpClient client = HttpClient.newBuilder()
                    .version(HttpClient.Version.HTTP_1_1)
                    .connectTimeout(Duration.ofSeconds(4))
                    .build();
            HttpRequest httpReq = HttpRequest.newBuilder()
                    .uri(URI.create(aiProperties.sidecarUrl() + "/v1/test-llm"))
                    .timeout(Duration.ofSeconds(15))
                    .header("Content-Type", "application/json")
                    .header(AiInternalServiceAuthFilter.HEADER_INTERNAL_SERVICE_TOKEN, aiProperties.internalServiceToken())
                    .POST(HttpRequest.BodyPublishers.ofString(objectMapper.writeValueAsString(body)))
                    .build();

            HttpResponse<String> resp = client.send(httpReq, HttpResponse.BodyHandlers.ofString());
            long elapsed = System.currentTimeMillis() - started;
            if (resp.statusCode() >= 400) {
                return new TestLlmResult(false, provider, model, elapsed, "", "Sidecar HTTP " + resp.statusCode());
            }
            @SuppressWarnings("unchecked")
            Map<String, Object> parsed = objectMapper.readValue(resp.body(), Map.class);
            boolean ok = Boolean.TRUE.equals(parsed.get("ok"));
            long ms = parsed.get("latency_ms") instanceof Number n ? n.longValue() : elapsed;
            String reply = parsed.get("reply") != null ? String.valueOf(parsed.get("reply")) : "";
            String err = parsed.get("error") != null ? String.valueOf(parsed.get("error")) : "";
            return new TestLlmResult(ok, provider, model, ms, reply, err);
        } catch (Exception ex) {
            return new TestLlmResult(false, provider, model, System.currentTimeMillis() - started, "", ex.getMessage());
        }
    }

    private AiSettings getOrCreateSingleton() {
        return repository.findAll().stream().findFirst().orElseGet(() -> {
            AiSettings created = new AiSettings();
            applyDefaults(created);
            return repository.save(created);
        });
    }

    private void applyDefaults(AiSettings entity) {
        entity.setStorefrontEnabled(true);
        entity.setAdminCopilotEnabled(true);
        entity.setAssistantName(DEFAULT_ASSISTANT_NAME);
        entity.setStorefrontGreeting(DEFAULT_STOREFRONT_GREETING);
        entity.setAdminGreeting(DEFAULT_ADMIN_GREETING);
        entity.setStorefrontQuickPrompts(DEFAULT_STOREFRONT_PROMPTS);
        entity.setAdminQuickPrompts(DEFAULT_ADMIN_PROMPTS);
        entity.setModelTier("balanced");
        entity.setTemperature(0.3);
        entity.setRagTopK(5);
        entity.setHitlAutoRefundLimit(1_000_000L);
        entity.setEnableFeedback(true);
        entity.setLlmProvider(DEFAULT_LLM_PROVIDER);
        entity.setLlmModel(DEFAULT_LLM_MODEL);
        entity.setLlmApiBase(DEFAULT_LLM_API_BASE);
        entity.setLlmApiKeyEncrypted(null);
        entity.setStorefrontSubtitle(DEFAULT_STOREFRONT_SUBTITLE);
        entity.setStorefrontPlaceholder(DEFAULT_STOREFRONT_PLACEHOLDER);
        entity.setStorefrontTooltip(DEFAULT_STOREFRONT_TOOLTIP);
        entity.setAdminAssistantName(DEFAULT_ADMIN_ASSISTANT_NAME);
        entity.setAdminSubtitle(DEFAULT_ADMIN_SUBTITLE);
        entity.setAdminPlaceholder(DEFAULT_ADMIN_PLACEHOLDER);
        entity.setIdleNudgeEnabled(true);
        entity.setIdleNudgeDelaySec(20);
        entity.setIdleNudgeMessages(DEFAULT_IDLE_NUDGE_MESSAGES);
        entity.setMascotIdleAnimation(true);
        entity.setAccentColor(DEFAULT_ACCENT_COLOR);
    }

    private AiSettingsView toView(AiSettings e) {
        String plain = secretCipher.decrypt(e.getLlmApiKeyEncrypted());
        boolean hasKey = plain != null && !plain.isBlank();
        List<String> nudgeMsgs = splitPrompts(e.getIdleNudgeMessages());
        if (nudgeMsgs.isEmpty()) {
            nudgeMsgs = splitPrompts(DEFAULT_IDLE_NUDGE_MESSAGES);
        }
        return new AiSettingsView(
                e.isStorefrontEnabled(),
                e.isAdminCopilotEnabled(),
                e.getAssistantName(),
                e.getStorefrontGreeting(),
                e.getAdminGreeting(),
                splitPrompts(e.getStorefrontQuickPrompts()),
                splitPrompts(e.getAdminQuickPrompts()),
                e.getModelTier(),
                e.getTemperature(),
                e.getRagTopK(),
                e.getHitlAutoRefundLimit(),
                e.isEnableFeedback(),
                normalizeProvider(e.getLlmProvider()),
                sanitize(e.getLlmModel(), DEFAULT_LLM_MODEL, 120),
                e.getLlmApiBase() != null ? e.getLlmApiBase() : "",
                hasKey,
                hasKey ? secretCipher.mask(plain) : "",
                aiProperties.sidecarUrl(),
                aiProperties.proxyTimeoutMs(),
                e.getUpdateDate() != null ? e.getUpdateDate() : e.getCreateDate(),
                sanitize(e.getStorefrontSubtitle(), DEFAULT_STOREFRONT_SUBTITLE, 100),
                sanitize(e.getStorefrontPlaceholder(), DEFAULT_STOREFRONT_PLACEHOLDER, 160),
                sanitize(e.getStorefrontTooltip(), DEFAULT_STOREFRONT_TOOLTIP, 80),
                sanitize(e.getAdminAssistantName(), DEFAULT_ADMIN_ASSISTANT_NAME, 80),
                sanitize(e.getAdminSubtitle(), DEFAULT_ADMIN_SUBTITLE, 100),
                sanitize(e.getAdminPlaceholder(), DEFAULT_ADMIN_PLACEHOLDER, 160),
                e.isIdleNudgeEnabled(),
                Math.max(5, Math.min(120, e.getIdleNudgeDelaySec())),
                nudgeMsgs,
                e.isMascotIdleAnimation(),
                normalizeHexColor(e.getAccentColor())
        );
    }

    private static String normalizeHexColor(String raw) {
        if (raw == null) return DEFAULT_ACCENT_COLOR;
        String clean = raw.trim();
        return clean.matches("^#[0-9a-fA-F]{6}$") ? clean.toLowerCase() : DEFAULT_ACCENT_COLOR;
    }

    private static String normalizeProvider(String raw) {
        if (raw == null) return DEFAULT_LLM_PROVIDER;
        return switch (raw.trim().toLowerCase()) {
            case "openrouter", "openai", "gemini", "groq", "openai_compatible" -> raw.trim().toLowerCase();
            default -> DEFAULT_LLM_PROVIDER;
        };
    }

    private static String defaultModelFor(String provider) {
        return switch (provider) {
            case "openai" -> "gpt-4o-mini";
            case "gemini" -> "gemini-2.5-flash";
            case "groq" -> "llama-3.3-70b-versatile";
            case "openai_compatible" -> "gpt-4o-mini";
            default -> DEFAULT_LLM_MODEL;
        };
    }

    private static String defaultApiBaseFor(String provider) {
        return switch (provider) {
            case "openrouter" -> DEFAULT_LLM_API_BASE;
            case "groq" -> "https://api.groq.com/openai/v1";
            default -> null;
        };
    }

    private static String sanitize(String raw, String fallback, int maxLen) {
        if (raw == null || raw.trim().isEmpty()) {
            return fallback;
        }
        String trimmed = raw.trim();
        return trimmed.length() > maxLen ? trimmed.substring(0, maxLen) : trimmed;
    }

    private static String sanitizeNullable(String raw, int maxLen) {
        if (raw == null || raw.trim().isEmpty()) {
            return null;
        }
        String trimmed = raw.trim();
        return trimmed.length() > maxLen ? trimmed.substring(0, maxLen) : trimmed;
    }

    private static String normalizeTier(String tier) {
        if (tier == null) return "balanced";
        String lower = tier.trim().toLowerCase();
        return switch (lower) {
            case "fast", "balanced", "reasoning" -> lower;
            default -> "balanced";
        };
    }

    private static List<String> splitPrompts(String raw) {
        if (raw == null || raw.isBlank()) {
            return List.of();
        }
        return Arrays.stream(raw.split("\\r?\\n"))
                .map(String::trim)
                .filter(s -> !s.isEmpty())
                .limit(6)
                .collect(Collectors.toList());
    }

    private static String joinPrompts(List<String> list, String fallback) {
        if (list == null) {
            return fallback;
        }
        String joined = list.stream()
                .filter(s -> s != null && !s.trim().isEmpty())
                .map(s -> s.trim().length() > 140 ? s.trim().substring(0, 140) : s.trim())
                .limit(6)
                .collect(Collectors.joining("\n"));
        return joined.length() > 1000 ? joined.substring(0, 1000) : joined;
    }
}
