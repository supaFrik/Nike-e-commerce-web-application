package vn.demo.nike.features.ai.gateway;

import com.fasterxml.jackson.databind.ObjectMapper;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.servlet.mvc.method.annotation.StreamingResponseBody;
import vn.demo.nike.features.ai.config.AiProperties;
import vn.demo.nike.features.ai.security.AiInternalServiceAuthFilter;
import vn.demo.nike.features.ai.security.AiInternalTokenService;
import vn.demo.nike.features.user.request.CurrentUserProvider;

import java.io.InputStream;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.time.Instant;
import java.util.ArrayDeque;
import java.util.Deque;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;

@Slf4j
@RestController
@RequiredArgsConstructor
public class AiGatewayController {

    private static final int GUEST_RPM_LIMIT = 20;
    private static final int USER_RPM_LIMIT = 60;

    private final AiProperties aiProperties;
    private final AiInternalTokenService internalTokenService;
    private final CurrentUserProvider currentUserProvider;
    private final ObjectMapper objectMapper;

    private final ConcurrentHashMap<String, Deque<Instant>> rateLimitBuckets = new ConcurrentHashMap<>();

    @PostMapping(value = "/api/ai/chat/stream", produces = MediaType.TEXT_EVENT_STREAM_VALUE)
    public ResponseEntity<StreamingResponseBody> storefrontChatStream(
            @Valid @RequestBody AiChatRequest request,
            HttpServletRequest httpRequest
    ) {
        return proxyStream("storefront", request, httpRequest);
    }

    @PreAuthorize("hasAnyRole('SUPPORT','MANAGER','ADMIN')")
    @PostMapping(value = "/admin/api/ai/chat/stream", produces = MediaType.TEXT_EVENT_STREAM_VALUE)
    public ResponseEntity<StreamingResponseBody> adminChatStream(
            @Valid @RequestBody AiChatRequest request,
            HttpServletRequest httpRequest
    ) {
        return proxyStream("admin", request, httpRequest);
    }

    private ResponseEntity<StreamingResponseBody> proxyStream(
            String channel,
            AiChatRequest request,
            HttpServletRequest httpRequest
    ) {
        Long userId = currentUserProvider.getCurrentUserId();
        List<String> roles = resolveRoles(userId);
        String rateKey = userId != null ? "u:" + userId : "ip:" + httpRequest.getRemoteAddr();
        int limit = userId != null ? USER_RPM_LIMIT : GUEST_RPM_LIMIT;

        if (!allowRequest(rateKey, limit)) {
            StreamingResponseBody rateLimitedBody = outputStream -> {
                String payload = sseEvent("error", Map.of(
                        "code", "RATE_LIMIT_EXCEEDED",
                        "message", isVietnamese(request)
                                ? "Bạn gửi tin nhắn hơi nhanh. Vui lòng thử lại sau ít phút."
                                : "You're sending messages too quickly. Please wait a moment."
                ));
                outputStream.write(payload.getBytes(StandardCharsets.UTF_8));
                outputStream.flush();
            };
            return ResponseEntity.status(HttpStatus.TOO_MANY_REQUESTS)
                    .header("Retry-After", "60")
                    .contentType(MediaType.TEXT_EVENT_STREAM)
                    .body(rateLimitedBody);
        }

        String sessionId = httpRequest.getSession(false) != null
                ? httpRequest.getSession(false).getId()
                : UUID.randomUUID().toString();
        String callerToken = internalTokenService.mintCallerToken(userId, roles, sessionId);

        Map<String, Object> upstreamPayload = new LinkedHashMap<>();
        upstreamPayload.put("channel", channel);
        upstreamPayload.put("message", request.message());
        upstreamPayload.put("conversation_id",
                request.conversationId() != null ? request.conversationId() : UUID.randomUUID().toString());
        upstreamPayload.put("locale", request.locale());
        upstreamPayload.put("history", request.history() != null ? request.history() : List.of());

        StreamingResponseBody stream = outputStream -> {
            try {
                HttpClient client = HttpClient.newBuilder()
                        .version(HttpClient.Version.HTTP_1_1)
                        .connectTimeout(Duration.ofMillis(Math.min(aiProperties.proxyTimeoutMs(), 3000)))
                        .build();

                HttpRequest sidecarReq = HttpRequest.newBuilder()
                        .uri(URI.create(aiProperties.sidecarUrl() + "/v1/chat/stream"))
                        .timeout(Duration.ofMillis(aiProperties.proxyTimeoutMs()))
                        .header("Content-Type", "application/json")
                        .header("Accept", "text/event-stream")
                        .header(AiInternalServiceAuthFilter.HEADER_INTERNAL_SERVICE_TOKEN,
                                aiProperties.internalServiceToken())
                        .header("Authorization", "Bearer " + callerToken)
                        .POST(HttpRequest.BodyPublishers.ofString(objectMapper.writeValueAsString(upstreamPayload)))
                        .build();

                HttpResponse<InputStream> response = client.send(sidecarReq, HttpResponse.BodyHandlers.ofInputStream());
                if (response.statusCode() >= 400) {
                    log.warn("AI sidecar returned status {}", response.statusCode());
                    writeFallbackEvent(outputStream, request);
                    return;
                }

                try (InputStream bodyStream = response.body()) {
                    byte[] buffer = new byte[1024];
                    int bytesRead;
                    while ((bytesRead = bodyStream.read(buffer)) != -1) {
                        outputStream.write(buffer, 0, bytesRead);
                        outputStream.flush();
                    }
                }
            } catch (Exception ex) {
                log.warn("AI sidecar unreachable or failed: {}", ex.getMessage());
                writeFallbackEvent(outputStream, request);
            }
        };

        return ResponseEntity.ok()
                .contentType(MediaType.TEXT_EVENT_STREAM)
                .body(stream);
    }

    private void writeFallbackEvent(java.io.OutputStream outputStream, AiChatRequest request) {
        try {
            String msg = isVietnamese(request)
                    ? "Trợ lý VietWear đang bận tạm thời. Bạn có thể tiếp tục mua sắm hoặc liên hệ hỗ trợ tại /contact."
                    : "Our VietWear assistant is temporarily busy. Please try again or contact support at /contact.";
            String payload = sseEvent("fallback", Map.of(
                    "code", "LLM_PROVIDER_TIMEOUT",
                    "message", msg,
                    "contactUrl", "/contact"
            ));
            outputStream.write(payload.getBytes(StandardCharsets.UTF_8));
            outputStream.flush();
        } catch (Exception ignored) {
            // Client disconnected
        }
    }

    private String sseEvent(String eventName, Map<String, Object> data) {
        try {
            return "event: " + eventName + "\ndata: " + objectMapper.writeValueAsString(data) + "\n\n";
        } catch (Exception e) {
            return "event: error\ndata: {\"message\":\"Unexpected error\"}\n\n";
        }
    }

    private List<String> resolveRoles(Long userId) {
        if (userId == null) {
            return List.of("ROLE_GUEST");
        }
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth == null || auth.getAuthorities() == null) {
            return List.of("ROLE_USER");
        }
        List<String> roles = auth.getAuthorities().stream()
                .map(GrantedAuthority::getAuthority)
                .filter(a -> a.startsWith("ROLE_"))
                .toList();
        return roles.isEmpty() ? List.of("ROLE_USER") : roles;
    }

    private boolean allowRequest(String key, int maxPerMinute) {
        Instant now = Instant.now();
        Instant cutoff = now.minusSeconds(60);
        Deque<Instant> timestamps = rateLimitBuckets.computeIfAbsent(key, k -> new ArrayDeque<>());
        synchronized (timestamps) {
            while (!timestamps.isEmpty() && timestamps.peekFirst().isBefore(cutoff)) {
                timestamps.pollFirst();
            }
            if (timestamps.size() >= maxPerMinute) {
                return false;
            }
            timestamps.addLast(now);
            return true;
        }
    }

    private boolean isVietnamese(AiChatRequest request) {
        if (request.locale() != null && request.locale().toLowerCase().startsWith("vi")) {
            return true;
        }
        String text = request.message() != null ? request.message() : "";
        return text.matches(".*[àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđĐ].*");
    }
}
