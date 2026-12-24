# Product 3D and Language Switch Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Persist optional public GLB/GLTF model URLs, show 3D affordances in admin/catalog/detail, and add an EN/VI switch.

**Architecture:** Extend the existing JPA Product entity, Flyway schema, admin multipart JSON request/response, and catalog DTOs. Add an admin URL section, an inline SVG catalog badge, a product detail viewer using the existing Three.js files, and a shared header locale switch that preserves the current URL.

**Tech Stack:** Spring Boot 3, JPA, Flyway, JSP, vanilla JavaScript, vendored Three.js.

**Spec:** docs/superpowers/specs/2026-12-24-product-3d-language-design.md

## Global Constraints

- The model URL is optional and accepts public HTTP/HTTPS `.glb` or `.gltf` URLs, including query strings and fragments.
- No model upload or new frontend dependency.
- Products without a model URL retain current behavior.
- The locale switch supports `en` and `vi`, defaults to Vietnamese, and preserves unrelated query parameters.

## Tasks

### Task 1: Product persistence and API

Modify `Product`, add `V26__add_product_3d_model_url.sql`, extend `AdminProductCreateRequest`, `ProductBuilderService`, `AdminProductFormResponse`, `AdminProductViewMapper`, `ProductListItemView`, `ProductDetailResponse`, and `ProductQueryResponseMapper`. Validate URL syntax and extension with a reusable request constraint/helper.

### Task 2: Admin product form

Add a model URL card to administrator add/edit JSPs. Extend `product-form.js` to hydrate, serialize, clear, and preview the optional URL. Keep submission compatible with the existing multipart `productData` payload.

### Task 3: Storefront 3D UI

Add the compact inline SVG `3D` badge to product cards when `model3dUrl` is present. Add a model toggle/canvas to product detail and load the URL through a safe, progressive Three.js viewer with an image-gallery fallback on load failure.

### Task 4: Language switch

Add an EN/VI switch to the shared customer header and a locale script that preserves the current path/query, sets `lang`, and stores the selected language in a cookie. Add Spring locale configuration that resolves the request parameter/cookie and defaults to Vietnamese.

### Task 5: Verification and delivery

Run Maven verification and available focused checks, inspect the diff, commit with the required attribution, push the branch, monitor the GitHub Actions run, and verify `https://vietwear.pro.vn`.
