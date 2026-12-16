package vn.demo.nike.infras.payment.sepay.service;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import vn.demo.nike.infras.payment.sepay.config.SepayProperties;

import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;
import java.nio.charset.StandardCharsets;
import java.time.Clock;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.HexFormat;

import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

class SepaySignatureVerifierTest {

    private static final String SECRET = "test-sepay-webhook-secret";
    private static final long FIXED_EPOCH = 1_700_000_000L;

    private SepayProperties properties;
    private SepaySignatureVerifier verifier;

    @BeforeEach
    void setUp() {
        properties = new SepayProperties();
        properties.setWebhookSecret(SECRET);
        Clock fixedClock = Clock.fixed(Instant.ofEpochSecond(FIXED_EPOCH), ZoneOffset.UTC);
        verifier = new SepaySignatureVerifier(properties, fixedClock);
    }

    @Test
    void verify_returnsTrueForValidSignatureWithinWindow() throws Exception {
        String body = "{\"id\":123,\"transferAmount\":500000}";
        String ts = String.valueOf(FIXED_EPOCH - 60);
        String sig = sign(SECRET, ts, body);

        assertTrue(verifier.verify(body, ts, sig));
    }

    @Test
    void verify_returnsTrueAtExact300SecondBoundaryAndTrimsHeaders() throws Exception {
        String body = "{\"id\":123}";
        String ts = String.valueOf(FIXED_EPOCH - 300);
        String sig = sign(SECRET, ts, body);

        assertTrue(verifier.verify(body, " " + ts + " ", " " + sig + " "));
    }

    @Test
    void verify_returnsFalseWhenTimestampExpiredBeyond300Seconds() throws Exception {
        String body = "{\"id\":123}";
        String expiredTs = String.valueOf(FIXED_EPOCH - 301);
        String sig = sign(SECRET, expiredTs, body);

        assertFalse(verifier.verify(body, expiredTs, sig));
    }

    @Test
    void verify_returnsFalseWhenTimestampInFutureBeyond300Seconds() throws Exception {
        String body = "{\"id\":123}";
        String futureTs = String.valueOf(FIXED_EPOCH + 301);
        String sig = sign(SECRET, futureTs, body);

        assertFalse(verifier.verify(body, futureTs, sig));
    }

    @Test
    void verify_returnsFalseWhenBodyTamperedOrSignatureWrong() throws Exception {
        String ts = String.valueOf(FIXED_EPOCH);
        String sig = sign(SECRET, ts, "{\"id\":123,\"transferAmount\":500000}");

        assertFalse(verifier.verify("{\"id\":123,\"transferAmount\":999999}", ts, sig));
        assertFalse(verifier.verify("{\"id\":123,\"transferAmount\":500000}", ts, "sha256=deadbeef"));
    }

    @Test
    void verify_returnsFalseOnMissingOrMalformedInputs() {
        String ts = String.valueOf(FIXED_EPOCH);
        assertFalse(verifier.verify(null, ts, "sha256=abc"));
        assertFalse(verifier.verify("{}", null, "sha256=abc"));
        assertFalse(verifier.verify("{}", ts, null));
        assertFalse(verifier.verify("{}", "not-a-number", "sha256=abc"));

        properties.setWebhookSecret("   ");
        assertFalse(verifier.verify("{}", ts, "sha256=abc"));
    }

    private String sign(String secret, String timestamp, String rawBody) throws Exception {
        Mac mac = Mac.getInstance("HmacSHA256");
        mac.init(new SecretKeySpec(secret.getBytes(StandardCharsets.UTF_8), "HmacSHA256"));
        byte[] hash = mac.doFinal((timestamp + "." + rawBody).getBytes(StandardCharsets.UTF_8));
        return "sha256=" + HexFormat.of().formatHex(hash);
    }
}
