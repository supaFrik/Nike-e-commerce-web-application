package vn.demo.nike.shared.validation;

import jakarta.validation.ConstraintValidator;
import jakarta.validation.ConstraintValidatorContext;

import java.net.URI;
import java.util.Locale;

public class Model3dUrlValidator implements ConstraintValidator<ValidModel3dUrl, String> {

    public static final int MAX_LENGTH = 1024;

    public static String normalize(String rawUrl) {
        if (rawUrl == null) {
            return null;
        }
        String trimmed = rawUrl.trim();
        return trimmed.isEmpty() ? null : trimmed;
    }

    public static boolean isValidUrl(String rawUrl) {
        String normalized = normalize(rawUrl);
        if (normalized == null) {
            return true;
        }
        if (normalized.length() > MAX_LENGTH) {
            return false;
        }

        final URI uri;
        try {
            uri = URI.create(normalized);
        } catch (IllegalArgumentException ex) {
            return false;
        }

        String scheme = uri.getScheme();
        if (scheme == null) {
            return false;
        }
        String lowerScheme = scheme.toLowerCase(Locale.ROOT);
        if (!"http".equals(lowerScheme) && !"https".equals(lowerScheme)) {
            return false;
        }

        String host = uri.getHost();
        if (host == null || host.isBlank()) {
            return false;
        }

        String path = uri.getPath();
        if (path == null || path.isBlank()) {
            return false;
        }

        String lowerPath = path.toLowerCase(Locale.ROOT);
        return lowerPath.endsWith(".glb") || lowerPath.endsWith(".gltf");
    }

    @Override
    public boolean isValid(String value, ConstraintValidatorContext context) {
        return isValidUrl(value);
    }
}
