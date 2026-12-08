package vn.demo.nike.features.export;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static vn.demo.nike.features.export.core.SpreadsheetSanitizer.sanitize;

public class SpreadsheetSanitizer {
    @Test
    @DisplayName("Null input should return an empty string")
    void shouldReturnEmptyStringWhenInputIsNull() {
        assertEquals("", sanitize(null));
    }

    @Test
    @DisplayName("Normal text should remain unchanged")
    void shouldPreserveNormalText() {
        assertEquals("Nguyễn Văn A", sanitize("Nguyễn Văn A"));
    }

    @Test
    @DisplayName("Formula-leading characters should be escaped")
    void shouldEscapeFormulaLeadingCharacter() {
        assertEquals("'=1+1", sanitize("=1+1"));
        assertEquals("'+1+1", sanitize("+1+1"));
        assertEquals("'-1+1", sanitize("-1+1"));
        assertEquals("'@SUM(A1:A2)", sanitize("@SUM(A1:A2)"));
    }

    @Test
    @DisplayName("Leading tab, carriage return and newline should be escaped")
    void shouldEscapeLeadingControlCharacters() {
        assertEquals("'\t=1+1", sanitize("\t=1+1"));
        assertEquals("'\r=1+1", sanitize("\r=1+1"));
        assertEquals("'\n=1+1", sanitize("\n=1+1"));
    }

    @Test
    @DisplayName("Leading whitespace before formula should not bypass sanitization")
    void shouldEscapeFormulaAfterLeadingWhitespace() {
        assertEquals("' =1+1", sanitize(" =1+1"));
    }
}
