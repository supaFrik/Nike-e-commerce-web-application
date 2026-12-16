package vn.demo.nike.features.ai.settings;

import org.springframework.stereotype.Component;

import java.util.Arrays;
import java.util.List;
import java.util.stream.Collectors;

@Component
public class AiSettingsValidator {

    public String normalizeHexColor(String raw) {
        if (raw == null) {
            return AiSettingsService.DEFAULT_ACCENT_COLOR;
        }
        String clean = raw.trim();
        return clean.matches("^#[0-9a-fA-F]{6}$") ? clean.toLowerCase() : AiSettingsService.DEFAULT_ACCENT_COLOR;
    }

    public String normalizeProvider(String raw) {
        if (raw == null) {
            return AiSettingsService.DEFAULT_LLM_PROVIDER;
        }
        return switch (raw.trim().toLowerCase()) {
            case "openrouter", "openai", "gemini", "groq", "openai_compatible" -> raw.trim().toLowerCase();
            default -> AiSettingsService.DEFAULT_LLM_PROVIDER;
        };
    }

    public String defaultModelFor(String provider) {
        return switch (provider) {
            case "openai" -> "gpt-4o-mini";
            case "gemini" -> "gemini-2.5-flash";
            case "groq" -> "llama-3.3-70b-versatile";
            case "openai_compatible" -> "gpt-4o-mini";
            default -> AiSettingsService.DEFAULT_LLM_MODEL;
        };
    }

    public String defaultApiBaseFor(String provider) {
        return switch (provider) {
            case "openrouter" -> AiSettingsService.DEFAULT_LLM_API_BASE;
            case "groq" -> "https://api.groq.com/openai/v1";
            default -> null;
        };
    }

    public String normalizeTier(String tier) {
        if (tier == null) {
            return "balanced";
        }
        String lower = tier.trim().toLowerCase();
        return switch (lower) {
            case "fast", "balanced", "reasoning" -> lower;
            default -> "balanced";
        };
    }

    public String sanitize(String raw, String fallback, int maxLen) {
        if (raw == null || raw.trim().isEmpty()) {
            return fallback;
        }
        String trimmed = raw.trim();
        return trimmed.length() > maxLen ? trimmed.substring(0, maxLen) : trimmed;
    }

    public String sanitizeNullable(String raw, int maxLen) {
        if (raw == null || raw.trim().isEmpty()) {
            return null;
        }
        String trimmed = raw.trim();
        return trimmed.length() > maxLen ? trimmed.substring(0, maxLen) : trimmed;
    }

    public List<String> splitPrompts(String raw) {
        if (raw == null || raw.isBlank()) {
            return List.of();
        }
        return Arrays.stream(raw.split("\\r?\\n"))
                .map(String::trim)
                .filter(s -> !s.isEmpty())
                .limit(6)
                .collect(Collectors.toList());
    }

    public List<String> splitPromptsOrDefault(String raw, String defaultRaw) {
        List<String> msgs = splitPrompts(raw);
        return msgs.isEmpty() ? splitPrompts(defaultRaw) : msgs;
    }

    public String joinPrompts(List<String> list, String fallback) {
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

    public double clampTemperature(double temperature) {
        return Math.max(0.0, Math.min(1.0, Math.round(temperature * 100.0) / 100.0));
    }

    public int clampRagTopK(int ragTopK) {
        return Math.max(1, Math.min(15, ragTopK));
    }

    public long clampHitlAutoRefundLimit(long hitlAutoRefundLimit) {
        return Math.max(0L, Math.min(100_000_000L, hitlAutoRefundLimit));
    }

    public int clampIdleNudgeDelaySec(int delaySec) {
        return Math.max(5, Math.min(120, delaySec));
    }
}
