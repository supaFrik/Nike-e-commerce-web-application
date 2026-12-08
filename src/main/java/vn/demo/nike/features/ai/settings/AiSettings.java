package vn.demo.nike.features.ai.settings;

import jakarta.persistence.*;
import lombok.*;
import vn.demo.nike.shared.entity.BaseEntity;

@Getter
@Setter
@Builder
@NoArgsConstructor
@AllArgsConstructor
@Entity
@Table(name = "ai_settings")
public class AiSettings extends BaseEntity {

    @Builder.Default
    @Column(name = "storefront_enabled", nullable = false)
    private boolean storefrontEnabled = true;

    @Builder.Default
    @Column(name = "admin_copilot_enabled", nullable = false)
    private boolean adminCopilotEnabled = true;

    @Builder.Default
    @Column(name = "assistant_name", length = 80, nullable = false)
    private String assistantName = "VietWear AI";

    @Column(name = "storefront_greeting", length = 600, nullable = false)
    private String storefrontGreeting;

    @Column(name = "admin_greeting", length = 600, nullable = false)
    private String adminGreeting;

    @Column(name = "storefront_quick_prompts", length = 1000)
    private String storefrontQuickPrompts;

    @Column(name = "admin_quick_prompts", length = 1000)
    private String adminQuickPrompts;

    @Builder.Default
    @Column(name = "model_tier", length = 40, nullable = false)
    private String modelTier = "balanced";

    @Builder.Default
    @Column(name = "temperature", nullable = false)
    private double temperature = 0.3;

    @Builder.Default
    @Column(name = "rag_top_k", nullable = false)
    private int ragTopK = 5;

    @Builder.Default
    @Column(name = "hitl_auto_refund_limit", nullable = false)
    private long hitlAutoRefundLimit = 1_000_000L;

    @Builder.Default
    @Column(name = "enable_feedback", nullable = false)
    private boolean enableFeedback = true;

    @Builder.Default
    @Column(name = "llm_provider", length = 30, nullable = false)
    private String llmProvider = "openrouter";

    @Builder.Default
    @Column(name = "llm_model", length = 120, nullable = false)
    private String llmModel = "meta-llama/llama-3.3-70b-instruct:free";

    @Builder.Default
    @Column(name = "llm_api_base", length = 255)
    private String llmApiBase = "https://openrouter.ai/api/v1";

    @Column(name = "llm_api_key_encrypted", columnDefinition = "TEXT")
    private String llmApiKeyEncrypted;
}
