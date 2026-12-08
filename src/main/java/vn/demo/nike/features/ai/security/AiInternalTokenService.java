package vn.demo.nike.features.ai.security;

import com.nimbusds.jose.jwk.source.ImmutableSecret;
import org.springframework.security.oauth2.core.DelegatingOAuth2TokenValidator;
import org.springframework.security.oauth2.core.OAuth2Error;
import org.springframework.security.oauth2.core.OAuth2TokenValidator;
import org.springframework.security.oauth2.core.OAuth2TokenValidatorResult;
import org.springframework.security.oauth2.jose.jws.MacAlgorithm;
import org.springframework.security.oauth2.jwt.JwsHeader;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.security.oauth2.jwt.JwtClaimsSet;
import org.springframework.security.oauth2.jwt.JwtDecoder;
import org.springframework.security.oauth2.jwt.JwtEncoder;
import org.springframework.security.oauth2.jwt.JwtEncoderParameters;
import org.springframework.security.oauth2.jwt.JwtValidators;
import org.springframework.security.oauth2.jwt.NimbusJwtDecoder;
import org.springframework.security.oauth2.jwt.NimbusJwtEncoder;
import org.springframework.stereotype.Service;
import vn.demo.nike.features.ai.config.AiProperties;

import javax.crypto.SecretKey;
import javax.crypto.spec.SecretKeySpec;
import java.nio.charset.StandardCharsets;
import java.time.Instant;
import java.util.List;
import java.util.UUID;

@Service
public class AiInternalTokenService {

    public static final String INTERNAL_ISSUER = "vietwear-app";
    public static final String INTERNAL_AUDIENCE = "vietwear-mcp-internal";

    private final AiProperties aiProperties;
    private final JwtEncoder internalEncoder;
    private final JwtDecoder internalDecoder;

    public AiInternalTokenService(AiProperties aiProperties) {
        this.aiProperties = aiProperties;
        SecretKey key = buildSecretKey(aiProperties.internalJwtSecret());
        this.internalEncoder = new NimbusJwtEncoder(new ImmutableSecret<>(key));

        NimbusJwtDecoder decoder = NimbusJwtDecoder.withSecretKey(key)
                .macAlgorithm(MacAlgorithm.HS256)
                .build();
        OAuth2TokenValidator<Jwt> withIssuer = JwtValidators.createDefaultWithIssuer(INTERNAL_ISSUER);
        OAuth2TokenValidator<Jwt> withAudience = jwt -> {
            List<String> aud = jwt.getAudience();
            if (aud != null && aud.contains(INTERNAL_AUDIENCE)) {
                return OAuth2TokenValidatorResult.success();
            }
            return OAuth2TokenValidatorResult.failure(
                    new OAuth2Error("invalid_token", "Required audience missing", null));
        };
        decoder.setJwtValidator(new DelegatingOAuth2TokenValidator<>(withIssuer, withAudience));
        this.internalDecoder = decoder;
    }

    public String mintCallerToken(Long userId, List<String> roles, String sessionId) {
        Instant now = Instant.now();
        String subject = userId != null ? String.valueOf(userId) : "guest";
        List<String> effectiveRoles = (roles == null || roles.isEmpty()) ? List.of("ROLE_GUEST") : roles;

        JwtClaimsSet claims = JwtClaimsSet.builder()
                .issuer(INTERNAL_ISSUER)
                .audience(List.of(INTERNAL_AUDIENCE))
                .id(UUID.randomUUID().toString())
                .issuedAt(now)
                .expiresAt(now.plusSeconds(aiProperties.callerTokenTtlSeconds()))
                .subject(subject)
                .claim("roles", effectiveRoles)
                .claim("session_id", sessionId != null ? sessionId : UUID.randomUUID().toString())
                .build();

        JwsHeader header = JwsHeader.with(MacAlgorithm.HS256).build();
        return internalEncoder.encode(JwtEncoderParameters.from(header, claims)).getTokenValue();
    }

    public JwtDecoder getInternalDecoder() {
        return internalDecoder;
    }

    private SecretKey buildSecretKey(String secret) {
        if (secret == null || secret.length() < 32) {
            throw new IllegalStateException("app.ai.internal-jwt-secret must be at least 32 characters");
        }
        return new SecretKeySpec(secret.getBytes(StandardCharsets.UTF_8), "HmacSHA256");
    }
}
