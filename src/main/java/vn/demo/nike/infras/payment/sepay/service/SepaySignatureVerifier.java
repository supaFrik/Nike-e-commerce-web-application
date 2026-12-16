package vn.demo.nike.infras.payment.sepay.service;

import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;
import vn.demo.nike.infras.payment.sepay.config.SepayProperties;

import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.time.Clock;
import java.util.HexFormat;

/**
 * Verifies incoming SePay webhook HMAC-SHA256 signatures with timestamp drift protection
 * and constant-time digest comparison.
 */
@Slf4j
@Component
public class SepaySignatureVerifier {

    static final long MAX_TIMESTAMP_DRIFT_SECONDS = 300L;
    private static final String HMAC_ALGORITHM = "HmacSHA256";
    private static final String SIGNATURE_PREFIX = "sha256=";

    private final SepayProperties sepayProperties;
    private final Clock clock;

    @Autowired
    public SepaySignatureVerifier(SepayProperties sepayProperties) {
        this(sepayProperties, Clock.systemUTC());
    }

    SepaySignatureVerifier(SepayProperties sepayProperties, Clock clock) {
        this.sepayProperties = sepayProperties;
        this.clock = clock;
    }

    public boolean verify(String rawBody, String timestamp, String signature) {
        String secret = sepayProperties.getWebhookSecret();
        if (secret == null || secret.isBlank() || rawBody == null || timestamp == null || signature == null) {
            return false;
        }

        String trimmedTimestamp = timestamp.trim();
        long ts;
        try {
            ts = Long.parseLong(trimmedTimestamp);
        } catch (NumberFormatException ex) {
            return false;
        }

        long nowEpochSeconds = clock.instant().getEpochSecond();
        if (Math.abs(nowEpochSeconds - ts) > MAX_TIMESTAMP_DRIFT_SECONDS) {
            return false;
        }

        try {
            String expected = computeSignature(secret, trimmedTimestamp, rawBody);
            return MessageDigest.isEqual(
                    expected.getBytes(StandardCharsets.UTF_8),
                    signature.trim().getBytes(StandardCharsets.UTF_8)
            );
        } catch (Exception ex) {
            log.error("Failed to verify SePay HMAC signature", ex);
            return false;
        }
    }

    String computeSignature(String secret, String trimmedTimestamp, String rawBody) throws Exception {
        Mac mac = Mac.getInstance(HMAC_ALGORITHM);
        mac.init(new SecretKeySpec(secret.getBytes(StandardCharsets.UTF_8), HMAC_ALGORITHM));
        byte[] hash = mac.doFinal((trimmedTimestamp + "." + rawBody).getBytes(StandardCharsets.UTF_8));
        return SIGNATURE_PREFIX + HexFormat.of().formatHex(hash);
    }
}
