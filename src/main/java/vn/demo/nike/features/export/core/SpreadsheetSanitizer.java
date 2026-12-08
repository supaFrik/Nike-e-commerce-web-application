package vn.demo.nike.features.export.core;

/**
 * Neutralizes spreadsheet formula injection (CSV/XLSX Injection) on untrusted text
 * before writing string cells into Excel workbooks or CSV files.
 */
public final class SpreadsheetSanitizer {

    private SpreadsheetSanitizer() {
    }

    public static String sanitize(String value) {
        if (value == null) {
            return "";
        }
        // Strip NUL bytes and normalize line endings
        String cleaned = value.replace("\0", "");
        if (cleaned.isEmpty()) {
            return cleaned;
        }
        char rawFirst = cleaned.charAt(0);
        if (rawFirst == '\t' || rawFirst == '\r' || rawFirst == '\n') {
            return "'" + cleaned;
        }
        String trimmed = cleaned.stripLeading();
        if (trimmed.isEmpty()) {
            return cleaned;
        }
        char first = trimmed.charAt(0);
        if (first == '=' || first == '+' || first == '-' || first == '@') {
            return "'" + cleaned;
        }
        return cleaned;
    }
}
