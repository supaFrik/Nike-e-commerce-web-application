package vn.demo.nike.features.ai.settings;

import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.demo.nike.features.ai.config.AiProperties;

import java.time.LocalDateTime;
import java.util.List;

@Service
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
    private final AiSettingsMapper settingsMapper;
    private final AiLlmConnectionTester llmConnectionTester;

    @Autowired
    public AiSettingsService(
            AiSettingsRepository repository,
            AiSettingsMapper settingsMapper,
            AiLlmConnectionTester llmConnectionTester
    ) {
        this.repository = repository;
        this.settingsMapper = settingsMapper;
        this.llmConnectionTester = llmConnectionTester;
    }

    public AiSettingsService(
            AiSettingsRepository repository,
            AiProperties aiProperties,
            AiSecretCipher secretCipher,
            ObjectMapper objectMapper
    ) {
        AiSettingsValidator validator = new AiSettingsValidator();
        this.repository = repository;
        this.settingsMapper = new AiSettingsMapper(aiProperties, secretCipher, validator);
        this.llmConnectionTester = new AiLlmConnectionTester(aiProperties, secretCipher, objectMapper, validator);
    }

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
        return settingsMapper.toView(getOrCreateSingleton());
    }

    @Transactional
    public PublicWidgetConfig getPublicWidgetConfig() {
        return settingsMapper.toPublicWidgetConfig(getOrCreateSingleton());
    }

    @Transactional
    public AdminWidgetConfig getAdminWidgetConfig() {
        return settingsMapper.toAdminWidgetConfig(getOrCreateSingleton());
    }

    @Transactional
    public RuntimeLlmConfig getRuntimeLlmConfig() {
        return settingsMapper.toRuntimeLlmConfig(getOrCreateSingleton());
    }

    @Transactional
    public AiSettingsView updateSettings(UpdateAiSettingsRequest req) {
        AiSettings entity = getOrCreateSingleton();
        settingsMapper.applyUpdate(entity, req);
        return settingsMapper.toView(repository.save(entity));
    }

    @Transactional
    public AiSettingsView resetDefaults() {
        AiSettings entity = getOrCreateSingleton();
        settingsMapper.applyDefaults(entity);
        return settingsMapper.toView(repository.save(entity));
    }

    @Transactional(readOnly = true)
    public TestLlmResult testLlmConnection(TestLlmRequest req) {
        return llmConnectionTester.testConnection(getOrCreateSingleton(), req);
    }

    private AiSettings getOrCreateSingleton() {
        return repository.findAll().stream().findFirst().orElseGet(() -> {
            AiSettings created = new AiSettings();
            settingsMapper.applyDefaults(created);
            return repository.save(created);
        });
    }
}
