# Product 3D and Language Switch Design

## Intent

Add optional 3D product presentation and an English/Vietnamese storefront switch. Admins paste a public GLB/GLTF URL when editing a product; shoppers see a small 3D badge on catalog cards and can open the model on the product detail page.

## Goals

- Persist an optional, validated public `model3dUrl` on each product.
- Add an accessible 3D model section to admin add/edit.
- Show a compact inline SVG `3D` badge on product cards when a model URL exists.
- Render a product detail 3D viewer with the existing vendored Three.js assets and safe URL validation.
- Add a shared English/Vietnamese switch that keeps the current URL and persists the selection through the existing locale mechanism.
- Keep existing products and flows compatible when no model URL is present.

## Non-goals

- Uploading model files from the admin UI.
- Building a new storage service or changing the deployment infrastructure.
- Translating every existing hard-coded storefront string in this change.

## Constraints

- Use the existing Spring Boot/JPA/Flyway architecture and JSP/JavaScript pages.
- Accept only public `http`/`https` model URLs ending in `.glb` or `.gltf` (allow query strings and fragments).
- Make the field optional and preserve null/blank values.
- Reuse the tracked Three.js vendor files; do not add a new frontend dependency.
- Preserve the current Vietnamese default and use `?lang=en|vi` with a persisted cookie for the switch.
- Keep the 3D viewer progressive: catalog and detail pages remain usable when the URL is absent or the model fails to load.

## Approaches

1. Persist an optional public model URL: chosen because it fits the current multipart JSON product API, requires no storage changes, and is deployable within the existing pipeline.
2. Upload model files from admin: rejected for this change because it adds storage, file validation, and deployment scope.
3. Client-only metadata: rejected because the model would not survive product edits or appear consistently across devices.

## Design

Add `model_3d_url` to `products` with a nullable length-limited column and expose it through admin form responses, catalog list items, and product detail responses. Validate the URL at the request boundary and preserve the existing builder/update path.

The admin form gets a dedicated 3D card with a URL input, validation hint, preview link, and clearable value. The catalog JSP renders an inline SVG badge only when the product has a model URL. Product detail includes a model toggle and canvas; a dedicated script dynamically imports the existing Three.js module and OrbitControls, loads GLB/GLTF through `GLTFLoader`, and falls back to the image gallery on errors.

The shared header gets an EN/VI control. A small shared locale script updates the current URL's `lang` parameter and stores the choice in a cookie; server-side locale configuration reads that parameter/cookie for subsequent requests. Existing Vietnamese markup remains the default, with English switch labels and a stable control available on all customer pages.

## Verification

Run Maven verification, targeted Java tests for URL validation and mapping, JavaScript syntax checks, and the repository's existing browser test suite when available. After commit and push, monitor GitHub Actions for the commit and verify the live domain responds successfully and serves the changed pages.
