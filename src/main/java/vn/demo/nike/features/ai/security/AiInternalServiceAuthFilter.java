package vn.demo.nike.features.ai.security;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.web.filter.OncePerRequestFilter;
import vn.demo.nike.features.ai.config.AiProperties;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;

public class AiInternalServiceAuthFilter extends OncePerRequestFilter {

    public static final String HEADER_INTERNAL_SERVICE_TOKEN = "X-Internal-Service-Token";

    private final byte[] expectedTokenBytes;

    public AiInternalServiceAuthFilter(AiProperties aiProperties) {
        String token = aiProperties.internalServiceToken();
        if (token == null || token.isBlank()) {
            throw new IllegalStateException("app.ai.internal-service-token must be configured");
        }
        this.expectedTokenBytes = token.getBytes(StandardCharsets.UTF_8);
    }

    @Override
    protected void doFilterInternal(
            HttpServletRequest request,
            HttpServletResponse response,
            FilterChain filterChain
    ) throws ServletException, IOException {
        String provided = request.getHeader(HEADER_INTERNAL_SERVICE_TOKEN);
        if (provided == null || !MessageDigest.isEqual(expectedTokenBytes, provided.getBytes(StandardCharsets.UTF_8))) {
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            response.setContentType("application/json;charset=UTF-8");
            response.getWriter().write("{\"status\":401,\"code\":\"INVALID_INTERNAL_SERVICE_TOKEN\",\"message\":\"Unauthorized internal call\"}");
            return;
        }
        filterChain.doFilter(request, response);
    }
}
