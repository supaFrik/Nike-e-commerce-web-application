package vn.demo.nike.infras.payment.sepay.service;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import vn.demo.nike.infras.payment.sepay.config.SepayProperties;

import static org.junit.jupiter.api.Assertions.*;

class SepayPaymentCodeCodecTest {

    private SepayProperties properties;
    private SepayPaymentCodeCodec codec;

    @BeforeEach
    void setUp() {
        properties = new SepayProperties();
        properties.setPaymentPrefix("dh");
        codec = new SepayPaymentCodeCodec(properties);
    }

    @Test
    void encode_formatsUppercasePrefixAndSixDigitZeroPaddedOrderId() {
        assertEquals("DH000042", codec.encode(42L));
        assertEquals("DH1234567", codec.encode(1234567L));
    }

    @Test
    void encode_rejectsInvalidOrderIdOrMissingPrefix() {
        assertThrows(IllegalArgumentException.class, () -> codec.encode(null));
        assertThrows(IllegalArgumentException.class, () -> codec.encode(-1L));

        properties.setPaymentPrefix("   ");
        assertThrows(IllegalStateException.class, () -> codec.encode(10L));
    }

    @Test
    void decodeOrderId_extractsOrderIdCaseInsensitivelyAndTrimsWhitespace() {
        assertEquals(42L, codec.decodeOrderId("DH000042"));
        assertEquals(42L, codec.decodeOrderId("  dh000042  "));
        assertEquals(9876543L, codec.decodeOrderId(codec.encode(9876543L)));
    }

    @Test
    void decodeOrderId_returnsNullForInvalidOrNonMatchingCodes() {
        assertNull(codec.decodeOrderId(null));
        assertNull(codec.decodeOrderId("   "));
        assertNull(codec.decodeOrderId("ORD000042"));
        assertNull(codec.decodeOrderId("DH"));
        assertNull(codec.decodeOrderId("DH00042A"));
        assertNull(codec.decodeOrderId("DH999999999999999999999999"));

        properties.setPaymentPrefix(" ");
        assertNull(codec.decodeOrderId("DH000042"));
    }
}
