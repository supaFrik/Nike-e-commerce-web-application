package vn.demo.nike.shared.validation;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertTrue;

class Model3dUrlValidatorTest {

    @Test
    void acceptsNullAndBlankAsOptional() {
        assertTrue(Model3dUrlValidator.isValidUrl(null));
        assertTrue(Model3dUrlValidator.isValidUrl(""));
        assertTrue(Model3dUrlValidator.isValidUrl("   "));
        assertNull(Model3dUrlValidator.normalize("   "));
    }

    @Test
    void acceptsPublicHttpAndHttpsGlbAndGltfUrlsIncludingQueryAndFragment() {
        assertTrue(Model3dUrlValidator.isValidUrl("https://cdn.example.com/models/shoe.glb"));
        assertTrue(Model3dUrlValidator.isValidUrl("http://cdn.example.com/models/shoe.gltf"));
        assertTrue(Model3dUrlValidator.isValidUrl("https://cdn.example.com/models/shoe.GLB?v=123#mesh"));
        assertTrue(Model3dUrlValidator.isValidUrl("  https://cdn.example.com/a/b/c.gltf?token=abc  "));
        assertEquals(
                "https://cdn.example.com/a/b/c.gltf?token=abc",
                Model3dUrlValidator.normalize("  https://cdn.example.com/a/b/c.gltf?token=abc  ")
        );
    }

    @Test
    void rejectsUnsafeSchemesMissingHostWrongExtensionsAndOversizedUrls() {
        assertFalse(Model3dUrlValidator.isValidUrl("javascript:alert(1).glb"));
        assertFalse(Model3dUrlValidator.isValidUrl("file:///C:/models/shoe.glb"));
        assertFalse(Model3dUrlValidator.isValidUrl("data:model/gltf-binary;base64,AAAA.glb"));
        assertFalse(Model3dUrlValidator.isValidUrl("ftp://cdn.example.com/shoe.glb"));
        assertFalse(Model3dUrlValidator.isValidUrl("https:///shoe.glb"));
        assertFalse(Model3dUrlValidator.isValidUrl("https://cdn.example.com/models/shoe.png"));
        assertFalse(Model3dUrlValidator.isValidUrl("https://cdn.example.com/models/shoe.obj"));
        assertFalse(Model3dUrlValidator.isValidUrl("not a url .glb"));

        String oversized = "https://cdn.example.com/" + "a".repeat(1010) + ".glb";
        assertFalse(Model3dUrlValidator.isValidUrl(oversized));
    }
}
