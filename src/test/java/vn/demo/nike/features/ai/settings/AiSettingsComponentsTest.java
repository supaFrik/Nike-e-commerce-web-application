package vn.demo.nike.features.ai.settings;

import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.Test;
import vn.demo.nike.features.ai.config.AiProperties;
import vn.demo.nike.features.ai.settings.AiSettingsService.AiSettingsView;
import vn.demo.nike.features.ai.settings.AiSettingsService.PublicWidgetConfig;
import vn.demo.nike.features.ai.settings.AiSettingsService.RuntimeLlmConfig;
import vn.demo.nike.features.ai.settings.AiSettingsService.TestLlmRequest;
import vn.demo.nike.features.ai.settings.AiSettingsService.TestLlmResult;
import vn.demo.nike.features.ai.settings.AiSettingsService.UpdateAiSettingsRequest;

import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;

class AiSettingsComponentsTest {

    private final AiProperties props = new AiProperties(
            "http://localhost:8090",
            "test-internal-service-token-12345",
            "test-ai-internal-jwt-secret-at-least-32-chars-long",
            60,
            5000
    );

    @Test
    void validatorNormalizesProvidersColorsTiersClampsAndPrompts() {
        AiSettingsValidator validator = new AiSettingsValidator();

        assertEquals("#ff00aa", validator.normalizeHexColor(" #FF00AA "));
        assertEquals(AiSettingsService.DEFAULT_ACCENT_COLOR, validator.normalizeHexColor("red"));
        assertEquals(AiSettingsService.DEFAULT_ACCENT_COLOR, validator.normalizeHexColor(null));

        assertEquals("groq", validator.normalizeProvider(" GROQ "));
        assertEquals(AiSettingsService.DEFAULT_LLM_PROVIDER, validator.normalizeProvider("unknown-provider"));
        assertEquals("llama-3.3-70b-versatile", validator.defaultModelFor("groq"));
        assertEquals("https://api.groq.com/openai/v1", validator.defaultApiBaseFor("groq"));
        assertNull(validator.defaultApiBaseFor("openai"));

        assertEquals("reasoning", validator.normalizeTier("REASONING"));
        assertEquals("balanced", validator.normalizeTier("turbo"));

        assertEquals(0.35, validator.clampTemperature(0.346));
        assertEquals(0.0, validator.clampTemperature(-2.0));
        assertEquals(1.0, validator.clampTemperature(5.0));
        assertEquals(1, validator.clampRagTopK(0));
        assertEquals(15, validator.clampRagTopK(99));
        assertEquals(0L, validator.clampHitlAutoRefundLimit(-5L));
        assertEquals(100_000_000L, validator.clampHitlAutoRefundLimit(999_999_999L));
        assertEquals(5, validator.clampIdleNudgeDelaySec(1));
        assertEquals(120, validator.clampIdleNudgeDelaySec(500));

        List<String> prompts = validator.splitPrompts("a\n \nb\nc\nd\ne\nf\ng");
        assertEquals(List.of("a", "b", "c", "d", "e", "f"), prompts);
        assertEquals("fallback", validator.joinPrompts(null, "fallback"));
    }

    @Test
    void mapperAppliesDefaultsUpdatesEncryptsMasksAndBuildsConfigs() {
        AiSecretCipher cipher = new AiSecretCipher(props);
        AiSettingsValidator validator = new AiSettingsValidator();
        AiSettingsMapper mapper = new AiSettingsMapper(props, cipher, validator);

        AiSettings entity = new AiSettings();
        mapper.applyDefaults(entity);
        assertEquals(AiSettingsService.DEFAULT_ASSISTANT_NAME, entity.getAssistantName());
        assertEquals(AiSettingsService.DEFAULT_LLM_PROVIDER, entity.getLlmProvider());

        UpdateAiSettingsRequest updateReq = new UpdateAiSettingsRequest(
                true,
                false,
                "  Nike Helper  ",
                "Hi!",
                "Ops Hi!",
                List.of("Prompt 1", "Prompt 2"),
                List.of("Admin 1"),
                "fast",
                0.75,
                8,
                2_000_000L,
                true,
                "groq",
                "",
                "",
                "sk-groq-secret-key-9999",
                false,
                "Sub",
                "Place",
                "Tip",
                "Copilot",
                "Admin Sub",
                "Admin Place",
                true,
                30,
                List.of(),
                false,
                "#ABCDEF"
        );

        mapper.applyUpdate(entity, updateReq);
        assertEquals("groq", entity.getLlmProvider());
        assertEquals("llama-3.3-70b-versatile", entity.getLlmModel());
        assertEquals("https://api.groq.com/openai/v1", entity.getLlmApiBase());
        assertNotNull(entity.getLlmApiKeyEncrypted());

        AiSettingsView view = mapper.toView(entity);
        assertTrue(view.hasApiKey());
        assertTrue(view.apiKeyMasked().startsWith("sk-g"));
        assertTrue(view.apiKeyMasked().endsWith("9999"));
        assertEquals("#abcdef", view.accentColor());
        assertFalse(view.idleNudgeMessages().isEmpty()); // falls back to defaults

        RuntimeLlmConfig runtime = mapper.toRuntimeLlmConfig(entity);
        assertEquals("sk-groq-secret-key-9999", runtime.apiKey());
        assertEquals("groq", runtime.provider());

        PublicWidgetConfig publicCfg = mapper.toPublicWidgetConfig(entity);
        assertEquals("Nike Helper", publicCfg.assistantName());
        assertEquals(30, publicCfg.idleNudgeDelaySec());
        assertFalse(publicCfg.mascotIdleAnimation());
    }

    @Test
    @SuppressWarnings("unchecked")
    void llmConnectionTesterParsesSuccessAndHandlesHttpError() throws Exception {
        AiSecretCipher cipher = new AiSecretCipher(props);
        AiSettingsValidator validator = new AiSettingsValidator();
        HttpClient mockClient = mock(HttpClient.class);
        HttpResponse<String> okResp = mock(HttpResponse.class);
        when(okResp.statusCode()).thenReturn(200);
        when(okResp.body()).thenReturn("{\"ok\":true,\"latency_ms\":42,\"reply\":\"pong\",\"error\":\"\"}");
        when(mockClient.send(any(HttpRequest.class), any(HttpResponse.BodyHandler.class))).thenReturn(okResp);

        AiLlmConnectionTester tester = new AiLlmConnectionTester(props, cipher, new ObjectMapper(), validator) {
            @Override
            protected HttpClient createHttpClient() {
                return mockClient;
            }
        };

        AiSettings entity = new AiSettings();
        new AiSettingsMapper(props, cipher, validator).applyDefaults(entity);

        TestLlmResult okResult = tester.testConnection(entity, new TestLlmRequest("openai", "gpt-4o-mini", "", "sk-test"));
        assertTrue(okResult.ok());
        assertEquals("openai", okResult.provider());
        assertEquals(42L, okResult.latencyMs());
        assertEquals("pong", okResult.reply());

        HttpResponse<String> errResp = mock(HttpResponse.class);
        when(errResp.statusCode()).thenReturn(502);
        when(mockClient.send(any(HttpRequest.class), any(HttpResponse.BodyHandler.class))).thenReturn(errResp);

        TestLlmResult errResult = tester.testConnection(entity, null);
        assertFalse(errResult.ok());
        assertEquals("Sidecar HTTP 502", errResult.error());
    }
}
