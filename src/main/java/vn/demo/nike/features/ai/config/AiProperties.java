package vn.demo.nike.features.ai.config;

import org.springframework.boot.context.properties.ConfigurationProperties;

@ConfigurationProperties(prefix = "app.ai")
public record AiProperties(
        String sidecarUrl,
        String internalServiceToken,
        String internalJwtSecret,
        long callerTokenTtlSeconds,
        int proxyTimeoutMs
) {
    public AiProperties {
        if (sidecarUrl == null || sidecarUrl.isBlank()) {
            sidecarUrl = "http://localhost:8090";
        }
        if (callerTokenTtlSeconds <= 0 || callerTokenTtlSeconds > 60) {
            callerTokenTtlSeconds = 60;
        }
        if (proxyTimeoutMs <= 0) {
            proxyTimeoutMs = 15000;
        }
    }
}
