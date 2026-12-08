package vn.demo.nike.features.ai.gateway;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

import java.util.List;
import java.util.Map;

public record AiChatRequest(
        @NotBlank(message = "Message must not be blank")
        @Size(max = 2000, message = "Message exceeds the 2,000-character limit")
        String message,
        String conversationId,
        String locale,
        List<Map<String, String>> history
) {}
