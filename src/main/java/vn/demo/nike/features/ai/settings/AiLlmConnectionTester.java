package vn.demo.nike.features.ai.settings;

import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Component;
import vn.demo.nike.features.ai.config.AiProperties;
import vn.demo.nike.features.ai.security.AiInternalServiceAuthFilter;
import vn.demo.nike.features.ai.settings.AiSettingsService.TestLlmRequest;
import vn.demo.nike.features.ai.settings.AiSettingsService.TestLlmResult;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.time.Duration;
import java.util.LinkedHashMap;
import java.util.Map;

@Component
@RequiredArgsConstructor
public class AiLlmConnectionTester {

    private final AiProperties aiProperties;
    private final AiSecretCipher secretCipher;
    private final ObjectMapper objectMapper;
    private final AiSettingsValidator validator;

    public TestLlmResult testConnection(AiSettings entity, TestLlmRequest req) {
        String provider = validator.normalizeProvider(
                req != null && req.llmProvider() != null ? req.llmProvider() : entity.getLlmProvider()
        );
        String model = validator.sanitize(
                req != null && req.llmModel() != null ? req.llmModel() : entity.getLlmModel(),
                validator.defaultModelFor(provider),
                120
        );
        String apiBase = req != null && req.llmApiBase() != null
                ? validator.sanitizeNullable(req.llmApiBase(), 255)
                : validator.sanitizeNullable(entity.getLlmApiBase(), 255);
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

            HttpClient client = createHttpClient();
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

    protected HttpClient createHttpClient() {
        return HttpClient.newBuilder()
                .version(HttpClient.Version.HTTP_1_1)
                .connectTimeout(Duration.ofSeconds(4))
                .build();
    }
}
