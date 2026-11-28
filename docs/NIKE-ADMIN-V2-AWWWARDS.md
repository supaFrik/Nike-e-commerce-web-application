# NIKE-ADMIN-V2-AWWWARDS — Architectural Specification & `/grill-me` Critical Review

## 1. Document Control, Executive Summary & Repository Baseline

### 1.1 Document Control
| Attribute | Value |
|---|---|
| **Document ID** | `NIKE-ADMIN-V2-AWWWARDS` |
| **Target Deliverable Path** | `docs/NIKE-ADMIN-V2-AWWWARDS.md` |
| **Repository Root** | `C:\Users\aDMIN\Documents\02_DuAn\Nike Ecommerce Web Application` |
| **Target Runtime Stack** | `Spring Boot 3.2.12` (`WAR`), `Java 17`, `JSP / JSTL` (`WEB-INF/views/administrator/**`), `Spring Security 6`, `MySQL 8` + `Flyway` (`V1`–`V10`, `ddl-auto=validate`), `Vanilla JS + Modular CSS` |
| **Aesthetic Direction** | **Soft Structuralism × Ethereal Monochromatic** (Double-Bezel / *Doppelrand* hardware shells, Button-in-Button nested CTA islands, `cubic-bezier(0.32, 0.72, 0, 1)` spring physics, GPU-safe compositing) |
| **Specification Scope** | Complete UI/UX Design Language + Cross-Cutting Security & Flyway Schema Hardening + Functional Modules 1–6 + `/grill-me` Risk & Decision-Tree Interrogation |
| **Status Markers Used** | Existing repo symbols carry verified `file:line` citations; all unimplemented endpoints, migrations, DTOs, JSPs, CSS, and JS modules are explicitly tagged **`[ABSENT / PLANNED]`**. |

---

### 1.2 Executive Summary

The existing Nike Ecommerce Admin portal (`WEB-INF/views/administrator/**`) is a functional v1 operations shell backed by `AdminPageController`, `AdminPageDataController`, `AdminProductController`, and `AdminCategoryController`. While the core relational database schema (`V1`–`V10`), checkout/VNPay payment pipelines, and session-backed `ROLE_ADMIN` routing exist, a full-stack audit across all 204 Java source files, 10 Flyway migrations, 11 admin JSPs, 10 admin CSS files, and 12 admin JS files (+ 1 shared `js/common/runtime.js`) reveals four structural blockers preventing v2 production readiness:

1. **Visual & Interaction Debt**: `css/admin/admin.css` (1,836 lines) lacks the official Nike storefront typography pairing (`"Helvetica Now Display"` / `"Helvetica Now Text"` + `"Helvetica Neue"` + `"Inter"` Vietnamese-safe webfont from `user/layout/css.jsp:16` + `"Futura Condensed Extra Bold"` display with `tabular-nums`), relies on flat single-layer `1px solid #e5e5e5` cards, harsh blue `rgba(39, 93, 197, 1)` focus rings, zero slide-over drawers, zero floating toast notifications (relying on blocking `window.alert()` / `window.confirm()`), zero skeleton shimmers, zero print stylesheets, and unescaped `innerHTML` templates vulnerable to stored XSS. Furthermore, 9 unlinked legacy CSS files (including Tailwind v4 `theme.css` and `list-product.css` where `.pagination` styles are stranded) and 6 dead JS files clutter `static/{css,js}/admin/`.
2. **Security & Error-Contract Gaps**: `POST /api/coupons/admin/create` (`CouponController.java:30`) sits outside `/admin/**` and `/api/v1/admin/**`, allowing **any authenticated `ROLE_USER` customer** to create coupons; `@EnableMethodSecurity` / `@PreAuthorize` is absent across all 204 Java files; `SecurityConfig` (`@Order(3)`) returns `302 Found` HTML redirects to `/login?expired=true` on `CsrfException` or unauthenticated `/admin/api/**` calls instead of `401`/`403` JSON; and `GlobalExceptionHandler` lacks handlers for `MethodArgumentNotValidException` and `HttpMessageNotReadableException`, turning client validation errors into HTTP `500`.
3. **Data Integrity & Concurrency Gaps**: `OrderRepository.sumTotalRevenue()` sums `CANCELLED`, `PAYMENT_FAILED`, and `PENDING_PAYMENT` orders; `AdminPageDataService` silently truncates product/order lists at 200 rows (`ADMIN_LIST_LIMIT = 200`) with N+1 lazy loads; neither `Order` nor `ProductVariant` has `@Version` optimistic locking; `CheckoutService` hardcodes `discount = BigDecimal.ZERO` and never redeems coupons; `CouponService` crashes with `NullPointerException` on nullable DB columns (`usage_count`, `minimum_order_amount`, `active`); and `order_items.size` (`VARCHAR(20)`) / `order_items.color` (`VARCHAR(50)`) are narrower than `product_variants.size` (`VARCHAR(50)`) / `product_colors.color_name` (`VARCHAR(100)`).
4. **Incomplete Functional Coverage (Modules 1–6)**: Order detail & status state-machine APIs, matrix Size × Color stock `PATCH`, category `GET`/`PUT`/`DELETE`, the entire Promotions & Voucher Engine UI/CRUD (`/admin/coupons`), and the entire Membership & Customer 360 UI/APIs (`/admin/users`) are `[ABSENT / PLANNED]`.

---

### 1.3 Repository Baseline & `feat/product-review` Dirty Working-Tree Notice

Under Requirement **R3**, this specification deliverable creates **only** `docs/NIKE-ADMIN-V2-AWWWARDS.md` and leaves every existing repository file untouched. Note that the working tree on branch `feat/product-review` already contains pre-existing staged/modified/untracked feature work unrelated to this specification:

| Git State | Pre-Existing Path(s) on `feat/product-review` | Notes for R3 Verification |
|---|---|---|
| `AM` | `src/main/java/vn/demo/nike/features/catalog/review/{dto/StylePostResponse,entity/ProductStylePost,enums/StylePostStatus,exception/ProductStylePostNotFoundException,repository/ProductStylePostRepository,service/ProductStylePostService}.java` | Pre-existing review feature; note `ProductStylePostRepository:14` bug & `V10` `RESTRICT` FK impacting Module 3 `deleteProduct()`. |
| `AM` | `src/main/resources/db/migration/V10__create_product_style_posts_table.sql` | Pre-existing V10 migration (`product_style_posts`). |
| `M` | `src/main/java/vn/demo/nike/shared/config/SecurityConfig.java` | Pre-existing modifications on `feat/product-review`. |
| `M` | `static/css/common/{base,header,nike-design-system}.css`, `static/css/customer/**`, `static/js/customer/**`, `WEB-INF/views/user/{cart,checkout,product-detail,layout/{css,header,js}}.jsp` | Pre-existing customer storefront changes. |
| `??` | `src/main/java/vn/demo/nike/features/catalog/favourite/`, `static/css/customer/components/`, `static/js/customer/components/wishlist.js`, `WEB-INF/views/user/favourites.jsp` | Pre-existing untracked wishlist/favourites feature. |

---

### 1.4 Complete As-Is vs. Target Admin Inventory

#### 1.4.1 Admin JSP Views (`src/main/webapp/WEB-INF/views/administrator/**`)
| Route (`AdminPageController`) | View Path | Current State (As-Is) | Target v2 State |
|---|---|---|---|
| Layout partial | `administrator/layout/css.jsp` | Loads only `css/admin/admin.css` + favicon | Loads modular `admin-v2` stylesheets (`tokens.css`, `shell.css`, `components.css`, `drawer.css`, `skeleton.css`, `toast.css`, `print.css`) + self-hosted `@font-face` (`fonts.css`); zero storefront/Tailwind imports |
| Layout partial | `administrator/layout/js.jsp` | Exposes `#appRuntime` CSRF/ctx + loads `runtime.js`, `admin/shell.js` | Keeps `#appRuntime` (adds optional `data-current-user-id="${currentUserId}"`) + `runtime.js`; loads `admin-api.js`, `admin-toast.js`, `admin-drawer.js`, and refactored `shell.js` (`IntersectionObserver`, removes `.promo-strip` injection) |
| Layout partial | `administrator/layout/sidebar.jsp` | 5 `Main` links (`01`–`05`) + `UI` storefront link | Adds `06` Promotions (`/admin/coupons`) and `07` Membership (`/admin/users`) + responsive mobile drawer toggle |
| `GET /admin` | `administrator/dashboard.jsp` | Hero + `priorityActions` + 4 basic scalar KPIs | 4 Double-Bezel KPI cards with deltas, Chart.js revenue area chart (`7d`/`30d`/`90d`/`12m`), live fulfillment pipeline, Top 5 products, low-stock alert panel |
| `GET /admin/order/list` | `administrator/order/list.jsp` | Sticky right column `.order-detail`; static English `"Operator notes"` | Faceted filter deck, clean hairline order table, 540px Slide-over Sheet Drawer (`GET /admin/api/orders/{id}`, `PUT .../status`), `@media print` A4 invoice sheet |
| `GET /admin/product/list` | `administrator/product/list.jsp` | Hardcoded `"124 SKUs"` / `"12 low stock"` pills; unstyled `.pagination`; sticky `.quick-view` | Live KPI pills, server-side search/category/status/stock filters, bulk selection bar, quick Size × Color stock matrix drawer (`PATCH .../variants/stock`) |
| `GET /admin/product/add` | `administrator/product/add.jsp` | Working form shell with dead JS refs (`#launchChecklist`, `#stepMeter`) | Clean v2 Double-Bezel sections, live validation feedback, Sonner toast error/success handling |
| `GET /admin/product/edit/{productId}` | `administrator/product/edit.jsp` | Working edit shell (`data-product-id="${productId}"`) | Preserves `variantId` in `AdminProductFormResponse`, matrix stock shortcut, safe image/color reconciliation |
| `GET /admin/category/list` | `administrator/category/list.jsp` | Read-only table without Edit/Delete actions | Action column with Edit link (`/admin/category/edit/{id}`) and guarded Delete drawer/confirmation (`409` reassignment flow) |
| `GET /admin/category/add` | `administrator/category/add.jsp` | Contains non-persisted fields (`#catSlug`, `#catDesc`, `#catStatus`, `#catBadge`) | Aligned to persisted schema (`name`, optional `slug`/`description` if added in V11, or clean persisted-only fields) |
| `GET /admin/category/edit` (missing `{categoryId}`) | `administrator/category/edit.jsp` | Static hardcoded `"Running"` HTML; unwired `"Update category"` button | **`[ABSENT / PLANNED]`** `GET /admin/category/edit/{categoryId}` wired to `GET/PUT/DELETE /admin/api/categories/{id}` |
| **`[ABSENT / PLANNED]`** `GET /admin/coupons` | **`[ABSENT / PLANNED]`** `administrator/coupon/list.jsp` | Completely absent | Double-Bezel summary strip, voucher table, 540px Create/Edit Slide-over Drawer, active toggle, soft-deactivate guard |
| **`[ABSENT / PLANNED]`** `GET /admin/users` | **`[ABSENT / PLANNED]`** `administrator/user/list.jsp` | Completely absent | Membership KPIs, faceted user table (role/lock/search/LTV), 540px Customer 360 Drawer (profile, addresses, LTV, paginated orders, lock toggle) |

#### 1.4.2 Admin Static Assets (`src/main/resources/static/{css,js}/admin/**`)
| Asset Group | Existing Verified Files | Target v2 Disposition |
|---|---|---|
| **Active CSS** | `css/admin/admin.css` (1,836 lines) | Replaced by modular `css/admin/v2/{fonts,tokens,shell,components,drawer,toast,skeleton,print}.css` **`[ABSENT / PLANNED]`** |
| **Unlinked Legacy CSS (9 files)** | `admin-shell.css`, `index.css`, `common/variables.css`, `common/theme.css` (3,286 lines Tailwind v4), `common/components.css`, `order/order-management.css`, `product-list/list-product.css` (contains stranded `.pagination`), `add-product/add-product.css`, `edit-product/edit-product.css` | Retire/remove once v2 migration executes; rescue `.pagination` rules into `components.css`; **never** load `theme.css` or `css/common/*` in admin |
| **Active JS** | `js/common/runtime.js`, `js/admin/shell.js`, `js/admin/pages/{dashboard,orders,product-list,product-form,categories}.js` | Keep `runtime.js` (`window.APP_CTX`, `window.APP_CSRF`); add shared `js/admin/core/{admin-api,admin-drawer,admin-toast}.js` **`[ABSENT / PLANNED]`** + vendored `js/vendor/chart.umd.min.js` **`[ABSENT / PLANNED]`**; add `pages/{coupons,users}.js` **`[ABSENT / PLANNED]`**; refactor existing 5 page scripts + `shell.js` |
| **Unlinked Legacy JS (6 files)** | `components/sidebarmenu.js`, `components/update-button.js` (misplaced customer cart script), `pages/{admin-product-list,edit-product,order-management,product-add}.js` | Retire/remove in implementation PR (move or delete `update-button.js` only after verifying customer JSPs do not reference it) |

#### 1.4.3 Admin Backend Controllers & Services (`src/main/java/vn/demo/nike/features/**`)
| Component | Status | Notes |
|---|---|---|
| `AdminPageController` (`features/admin/controller/`) | Partial | Has 8 JSP routes; missing `/admin/category/edit/{categoryId}`, `/admin/coupons`, `/admin/users` **`[ABSENT / PLANNED]`** |
| `AdminPageDataController` / `Service` (`features/admin/page/`) | Partial | Capped at 200 items, N+1 queries, `sumTotalRevenue()` includes cancelled/failed orders; needs Module 1 `AdminDashboardController` **`[ABSENT / PLANNED]`** or upgraded `/admin/api/dashboard` |
| `AdminOrderController` / `Service` (`features/admin/order/`) | **`[ABSENT / PLANNED]`** | Completely absent; needed for `GET /admin/api/orders`, `GET /admin/api/orders/{id}`, `PUT /admin/api/orders/{id}/status` |
| `AdminProductController` / `Service` (`features/admin/product/`) | Partial | Has `GET /form-options`, `GET /{id}`, `POST`, `PUT /{id}`, `DELETE /{id}`; missing `variantId` + `version` in `AdminVariantFormItem`, `GET /admin/api/products` filtered pagination, `PATCH /admin/api/products/{id}/variants/stock`, `PATCH /admin/api/products/bulk-status` (including `DISCONTINUED` bulk archival) + `DELETE /admin/api/products/{productId}?archive=true` **`[ABSENT / PLANNED]`** |
| `AdminCategoryController` / `Service` (`features/admin/category/`) | Partial | Only `POST /admin/api/categories`; missing `GET /{id}`, `PUT /{id}`, `DELETE /{id}` **`[ABSENT / PLANNED]`** |
| `AdminCouponController` / `Service` (`features/admin/coupon/`) | **`[ABSENT / PLANNED]`** | Completely absent; `CouponController` currently exposes unguarded `POST /api/coupons/admin/create` |
| `AdminUserController` / `Service` (`features/admin/user/`) | **`[ABSENT / PLANNED]`** | Completely absent; `features/user/` has only entities, `UserRepository`, `AddressRepository`, `SecurityCurrentUserProvider` |

---

## 2. Part I — Design Tokens & Visual Language (`Soft Structuralism × Ethereal Monochromatic`)

### 2.1 Explicit Anti-Slop Exclusion List ("Absolute Zero" Directive)

Any CSS, JSP, or JavaScript implementation under `administrator/` containing **any** pattern in this table fails v2 visual and engineering review:

| Category | Strictly Banned Pattern (Verified in Current Repo) | Required v2 Replacement |
|---|---|---|
| **Banned / Off-Brand Fonts** | Unbranded generic defaults (`Roboto`, `Open Sans`, `Segoe UI` alone, `Arial` alone, `Times New Roman`) and off-brand third-party SaaS fonts (`Clash Display`, `Geist`, `Plus Jakarta Sans`) that break brand parity with the Nike storefront (`base.css:257-263`, `product-detail-layout.css:68`, `user/layout/css.jsp:16`) | **Official Nike Typography Stack**: `"Helvetica Now Text"` / `"Helvetica Neue"` + self-hosted `"Inter"` (Vietnamese-safe body/UI), `"Helvetica Now Display"` / `"Helvetica Neue"` + `"Inter"` (headings), `"Futura Condensed Extra Bold"` / `"Nike Futura"` / `"Barlow Condensed"` (condensed athletic KPI & hero display), `"JetBrains Mono"` / `ui-monospace` (SKUs, order IDs, hex codes, timestamps) |
| **Banned Icons** | Thick-stroked FontAwesome (`6.0.0` CDN used in storefront), standard Lucide/Material solid icons | Ultra-light `1.25px`–`1.5px` stroke Phosphor Light / Remix Line inline SVG sprites (`stroke-linecap="round"`, `stroke-linejoin="round"`) |
| **Banned Borders & Cards** | Flat single-layer `.panel`, `.stat`, `.card` with `border: 1px solid #e5e5e5; box-shadow: none` (`admin.css:523-540`) | **Double-Bezel (`Doppelrand`)** hardware enclosures for KPIs, Hero, Drawers, Chart shell, and Priority panels; hairline-only (`1px solid var(--av2-hairline)`) reserved strictly for dense 8+ column data tables |
| **Banned Focus Rings & Shadows** | Blue focus ring `box-shadow: 0 0 0 2px rgba(39, 93, 197, 1)` (`admin.css:821, 1150`); dark blob shadows (`shadow-md`, `rgba(0,0,0,0.3)`) | Monochromatic obsidian focus ring `0 0 0 2px var(--av2-canvas), 0 0 0 4px var(--av2-ink-950)`; ultra-diffused ambient shadow tokens (`rgba(15, 17, 21, 0.04)`) |
| **Banned Layouts & Chrome** | Edge-to-edge glued top navbars; symmetrical Bootstrap 3-column grids without macro-whitespace; hardcoded `"124 SKUs"` / `"12 low stock"` pills (`product/list.jsp:45-46`) | Floating glass sticky header with sentinel condensation, asymmetrical 12-column bento (`span-8 / span-4`), generous macro-padding (`32px`–`48px` desktop) |
| **Banned Motion & Scroll** | Default `ease` / `ease-in-out` / `linear` transitions (`admin.css`); `window.addEventListener("scroll", syncTopbarState)` (`shell.js:20`); animating `top`/`left`/`width`/`height` | `cubic-bezier(0.32, 0.72, 0, 1)`; `IntersectionObserver` top sentinel; strictly GPU-composited `transform` and `opacity`; `prefers-reduced-motion: reduce` |
| **Banned UX & Security Patterns** | Blocking `window.alert()` / `window.confirm()` (`product-list.js:78,176,280`, `product-form.js:566,579,823,1056`); raw `innerHTML` interpolation without escaping | Non-blocking Sonner stacked toasts (`admin-toast.js`) + 540px confirmation/action Sheet Drawers (`admin-drawer.js`); mandatory `escapeHtml()` on every dynamic DOM value |

---

### 2.2 Typography, Nike Brand Parity & Vietnamese Diacritic Strategy

Nike's official digital typography system (and this repository's storefront in `css/common/base.css:257-263`, `css/customer/pages/product-detail-layout.css:68`, and `user/layout/css.jsp:13-16`) pairs **Helvetica Now / Helvetica Neue** for crisp Swiss-grotesque UI & product metadata with **Nike Futura / Futura Condensed Extra Bold** for high-impact athletic headlines and KPI figures, backed by **Inter** for full Vietnamese Latin Extended Additional (`U+1EA0–U+1EF9`) diacritic coverage.

Current admin JSPs mix English titles with Vietnamese operational copy (`"Đang tải..."`, `"Bộ lọc kho hàng"`, `"Đang xử lý"`, `"Thanh toán khi nhận hàng"`). `static/fonts/` currently contains only `hildera-webfont.woff/.woff2` (storefront hero), while commercial `Helvetica Now` and `Nike Futura` `.woff2` files are not bundled in the repository. If a condensed display font or partial Latin font lacks `U+1EA0–U+1EF9` glyphs, Vietnamese strings like `"Quản lý đơn hàng"` fall back mid-word, creating jarring glyph weight mismatches.

**Mandatory Nike Font & Diacritic Governance Rules:**
1. **Self-Hosted `.woff2` Pipeline (`[ABSENT / PLANNED]` `static/fonts/admin/**` + `css/admin/v2/fonts.css`)**:
   - Store open-source / licensed `.woff2` subsets locally under `src/main/resources/static/fonts/admin/` so internal corporate networks, Docker offline builds, and strict CSP `font-src 'self'` policies never break typography (eliminating the external Google Fonts dependency used in `user/layout/css.jsp:16`).
   - Required open-source `.woff2` files:
     * `Inter-Variable.woff2` (full Latin + Vietnamese subsets, weights `300–800`) — exact webfont twin used by the storefront (`user/layout/css.jsp:16`), guaranteeing zero mid-word Vietnamese fallback.
     * `BarlowCondensed-ExtraBold.woff2` (weights `700–800`) — open-source condensed athletic display fallback for `"Futura Condensed Extra Bold"` / `"Nike Futura"`.
     * `JetBrainsMono-Variable.woff2` (weights `400–600`) — tabular monospace for SKUs, `#ORD-1024`, hex codes, and timestamps.
   - **Commercial Nike License Slot**: Keep `"Helvetica Now Text"`, `"Helvetica Now Display"`, `"Helvetica Neue"`, and `"Futura Condensed Extra Bold"` / `"Nike Futura"` ahead of `"Inter"` and `"Barlow Condensed"` in the `--av2-font-*` stacks (matching `product-detail-layout.css:68` & `base.css:257-259`). If licensed Nike `.woff2` assets are later added to `static/fonts/admin/`, they activate automatically with zero CSS token changes.
2. **Scoped Condensed Display & Vietnamese Isolation**:
   - Apply `--av2-font-display` (`"Futura Condensed Extra Bold", "Nike Futura", "Barlow Condensed", "Inter", sans-serif`) **exclusively** to numeric KPI values (`.kpi-figure`), ASCII/English eyebrows (`.eyebrow`), brand titles, and monetary totals, paired with `unicode-range: U+0020-007E, U+20AB;` (printable Basic Latin plus Vietnamese đồng `₫` `U+20AB`) on `@font-face` for `"Barlow Condensed"`.
   - Use `--av2-font-ui` (`"Helvetica Now Text", "Helvetica Neue", "Inter", -apple-system, BlinkMacSystemFont, sans-serif`) for all Vietnamese operational copy (`h1.page-title`, table cells, toast alerts, status badges, drawer forms). Because `Inter` covers the full Latin + Vietnamese glyph set cleanly, Vietnamese copy renders uniformly without mid-word glyph fallback.
3. **Tabular Numeric Alignment**:
   - All KPI counters, currency figures (`₫`), order IDs, timestamps, stock counts, and percentages MUST declare `font-variant-numeric: tabular-nums lining-nums;` (`--av2-font-mono` for SKUs, hex codes, `#ORD-1024`, and timestamps).

```css
/* [ABSENT / PLANNED] src/main/resources/static/css/admin/v2/fonts.css */
@font-face {
  font-family: "Barlow Condensed";
  src: url("../../../fonts/admin/BarlowCondensed-ExtraBold.woff2") format("woff2");
  font-weight: 700 800;
  font-style: normal;
  font-display: swap;
  /* Restrict condensed athletic display to Basic Latin + Numerals + ₫ so Vietnamese diacritics stay in Helvetica/Inter */
  unicode-range: U+0020-007E, U+20AB;
}

@font-face {
  font-family: "Inter";
  src: url("../../../fonts/admin/Inter-Variable.woff2") format("woff2");
  font-weight: 300 800;
  font-style: normal;
  font-display: swap;
}

@font-face {
  font-family: "JetBrains Mono";
  src: url("../../../fonts/admin/JetBrainsMono-Variable.woff2") format("woff2");
  font-weight: 400 600;
  font-style: normal;
  font-display: swap;
}
```

---

### 2.3 Ethereal Monochromatic Color & Surface Token Table (`--av2-*`) + Storefront CSS Isolation

#### 2.3.1 Complete `--av2-*` Design Token System (`[ABSENT / PLANNED]` `css/admin/v2/tokens.css`)
```css
/* [ABSENT / PLANNED] src/main/resources/static/css/admin/v2/tokens.css */
:root {
  /* === Canvas & Surface Hierarchy (Ethereal Monochromatic / Soft Structuralism) === */
  --av2-canvas: #f7f7f8;               /* Architectural cool alabaster backdrop */
  --av2-surface-bezel: rgba(15, 17, 21, 0.035); /* Outer Double-Bezel machined tray */
  --av2-surface-core: #ffffff;         /* Inner elevated glass/ceramic core */
  --av2-surface-subtle: #f1f2f4;       /* Nested input wells & subtle hover fill */
  --av2-surface-obsidian: #0f1012;     /* Command Hero & primary dark CTA island */
  --av2-surface-obsidian-soft: #1a1c20;/* Inner core inside dark Double-Bezel */
  --av2-surface-glass: rgba(247, 247, 248, 0.82); /* Sticky topbar backdrop */
  --av2-backdrop-scrim: rgba(15, 16, 18, 0.36);   /* Sheet drawer backdrop */

  /* === Ink & Typography === */
  --av2-ink-950: #0f1012;              /* Primary high-contrast ink */
  --av2-ink-700: #383b42;              /* Secondary body / table text */
  --av2-ink-500: #6b707b;              /* Muted metadata & captions */
  --av2-ink-400: #9398a3;              /* Placeholders & disabled labels */
  --av2-ink-inverse: #fafafa;          /* Ink on obsidian surfaces */
  --av2-ink-inverse-muted: rgba(250, 250, 250, 0.64);

  /* === Hairlines & Specular Rings (Zero harsh 1px #e5e5e5 borders) === */
  --av2-hairline: rgba(15, 17, 21, 0.08);
  --av2-hairline-strong: rgba(15, 17, 21, 0.16);
  --av2-hairline-inverse: rgba(255, 255, 255, 0.12);
  --av2-specular-top: inset 0 1px 0 rgba(255, 255, 255, 0.9);
  --av2-specular-dark: inset 0 1px 1px rgba(255, 255, 255, 0.14);

  /* === Ambient Diffused Elevation (Never harsh black drop-shadows) === */
  --av2-shadow-ambient:
    0 1px 2px rgba(15, 17, 21, 0.03),
    0 8px 24px -4px rgba(15, 17, 21, 0.05);
  --av2-shadow-drawer:
    -12px 0 48px -8px rgba(15, 17, 21, 0.14),
    -1px 0 0 rgba(15, 17, 21, 0.06);
  --av2-shadow-toast:
    0 4px 12px rgba(15, 17, 21, 0.06),
    0 16px 36px -8px rgba(15, 17, 21, 0.12);

  /* === Brand & Semantic Status Accents === */
  --av2-accent-volt: #0f1012;          /* Primary monochromatic action */
  --av2-accent-crimson: #c8102e;       /* Nike heritage crimson (strictly alerts/destructive/badges) */
  --av2-accent-crimson-bg: rgba(200, 16, 46, 0.08);
  --av2-status-success: #0d7a4a;
  --av2-status-success-bg: rgba(13, 122, 74, 0.09);
  --av2-status-warn: #b4690e;
  --av2-status-warn-bg: rgba(180, 105, 14, 0.10);
  --av2-status-danger: #c8102e;
  --av2-status-danger-bg: rgba(200, 16, 46, 0.09);
  --av2-status-info: #2d4a77;
  --av2-status-info-bg: rgba(45, 74, 119, 0.09);

  /* === Concentric Geometry & Layout Metrics === */
  --av2-radius-shell: 2rem;            /* 32px Outer Double-Bezel */
  --av2-bezel-pad: 6px;                /* 0.375rem machined gap */
  --av2-radius-core: calc(var(--av2-radius-shell) - var(--av2-bezel-pad)); /* 26px Inner Core */
  --av2-radius-md: 18px;
  --av2-radius-sm: 12px;
  --av2-radius-pill: 9999px;
  --av2-sidebar-w: 276px;
  --av2-drawer-w: 540px;
  --av2-content-max: 1440px;

  /* === Typography Scale (Official Nike Brand Stack + Vietnamese-Safe Inter) === */
  --av2-font-ui: "Helvetica Now Text", "Helvetica Neue", "Inter", -apple-system, BlinkMacSystemFont, sans-serif;
  --av2-font-heading: "Helvetica Now Display", "Helvetica Neue", "Inter", -apple-system, BlinkMacSystemFont, sans-serif;
  --av2-font-display: "Futura Condensed Extra Bold", "Nike Futura", "Barlow Condensed", "Inter", sans-serif;
  --av2-font-mono: "JetBrains Mono", ui-monospace, SFMono-Regular, Menlo, Consolas, monospace;

  /* === Fluid Spring Motion & Z-Index Discipline === */
  --av2-ease-fluid: cubic-bezier(0.32, 0.72, 0, 1);
  --av2-dur-fast: 220ms;
  --av2-dur-base: 420ms;
  --av2-dur-slow: 680ms;
  --av2-z-sticky: 20;
  --av2-z-sidebar-mobile: 30;
  --av2-z-drawer-backdrop: 40;
  --av2-z-drawer: 45;
  --av2-z-toast: 60;
}
```

#### 2.3.2 Storefront CSS Isolation & Legacy Cleanup Policy
1. **`administrator/layout/css.jsp` Isolation**: Must **only** include `css/admin/v2/*.css` (never `css/common/base.css`, `css/common/nike-design-system.css`, `css/customer/**`, or `css/admin/common/theme.css`). Tailwind v4 Preflight inside `theme.css` (3,286 lines) resets `h1..h6`, `button`, and `img` globally and collides with custom JSP styles.
2. **Selector Prefixing**: All v2 shell, Double-Bezel, drawer, toast, skeleton, and print styles live under `.av2-*` or `[data-admin-v2]` scoping inside `css/admin/v2/`, guaranteeing zero bleed even if shared JSP fragments are ever embedded.
3. **Retiring Legacy Admin Assets**: Once v2 CSS/JS is implemented, delete the 9 unlinked CSS files (`admin-shell.css`, `index.css`, `common/{variables,theme,components}.css`, `order/order-management.css`, `product-list/list-product.css`, `add-product/add-product.css`, `edit-product/edit-product.css`) and rescue the orphaned `.pagination` / `.pg-nav` / `.pg-num` rules from `list-product.css:222-281` into `css/admin/v2/components.css`. Similarly retire the 6 dead JS files after confirming `update-button.js` is not referenced by any `user/*.jsp`.

---

### 2.4 Double-Bezel (`Doppelrand`) Hardware Architecture & Button-in-Button Nested CTA Islands

#### 2.4.1 Double-Bezel (`Doppelrand`) Structural Rule & Density Boundary
- **Where Double-Bezel Applies**: Command Hero banner, the 4 Dashboard KPI cards, Chart.js Revenue Shell, Priority Action cards, Low-Stock Alert panel, Product Quick-Create/Edit Form Sections, and Slide-over Drawer header summary cards.
- **Where Double-Bezel MUST NOT Apply (Density Boundary)**: Dense multi-column data tables (8+ columns in Module 2 Orders, Module 3 Inventory Table, Module 5 Coupons, Module 6 Customers). Wrapping an 8-column table in a `32px` outer radius + `6px` bezel + inner `24px` padding sacrifices `60px+` of horizontal viewport width and triggers horizontal scrollbars on `1280px` laptops. Dense data tables instead use a **clean single-layer hairline container** (`.av2-table-surface`: `border-radius: 20px`, `border: 1px solid var(--av2-hairline)`, `background: var(--av2-surface-core)`, `box-shadow: var(--av2-shadow-ambient)`).

```html
<!-- Double-Bezel KPI Card Pattern -->
<article class="av2-bezel" data-reveal>
  <div class="av2-bezel-core av2-kpi">
    <div class="av2-kpi-head">
      <span class="av2-eyebrow">Recognized GMV</span>
      <span class="av2-delta av2-delta--up">+14.2%</span>
    </div>
    <div class="av2-kpi-figure">482,900,000₫</div>
    <p class="av2-kpi-meta">Paid, Processing, Shipping & Delivered (30d)</p>
  </div>
</article>
```

```css
/* [ABSENT / PLANNED] Double-Bezel & Hairline Table Surface (css/admin/v2/components.css) */
.av2-bezel {
  background: var(--av2-surface-bezel);
  border: 1px solid var(--av2-hairline);
  border-radius: var(--av2-radius-shell); /* 2rem / 32px */
  padding: var(--av2-bezel-pad);          /* 6px */
  transition: transform var(--av2-dur-base) var(--av2-ease-fluid),
              border-color var(--av2-dur-fast) var(--av2-ease-fluid);
}

.av2-bezel-core {
  background: var(--av2-surface-core);
  border: 1px solid var(--av2-hairline);
  border-radius: var(--av2-radius-core);  /* calc(2rem - 6px) = 26px */
  box-shadow: var(--av2-specular-top), var(--av2-shadow-ambient);
  padding: 24px;
  height: 100%;
}

.av2-bezel--dark {
  background: rgba(15, 16, 18, 0.92);
  border-color: var(--av2-hairline-inverse);
}

.av2-bezel--dark .av2-bezel-core {
  background: var(--av2-surface-obsidian-soft);
  border-color: var(--av2-hairline-inverse);
  box-shadow: var(--av2-specular-dark);
  color: var(--av2-ink-inverse);
}

/* Dense Data Table Exception: clean single-layer hairline surface */
.av2-table-surface {
  background: var(--av2-surface-core);
  border: 1px solid var(--av2-hairline);
  border-radius: var(--av2-radius-md);
  box-shadow: var(--av2-shadow-ambient);
  overflow: hidden;
}

/* Monochromatic accessible focus ring (replaces banned blue rgba(39,93,197,1)) */
.av2-input:focus-visible,
.av2-select:focus-visible,
.av2-textarea:focus-visible,
.av2-btn:focus-visible {
  outline: none;
  box-shadow: 0 0 0 2px var(--av2-canvas), 0 0 0 4px var(--av2-ink-950);
}
```

#### 2.4.2 Button-in-Button Nested CTA Islands
Primary CTAs (`Add product`, `Create voucher`, `Save stock matrix`, `Update status`) never place a naked arrow or icon next to label text. Instead, they use a `48px`-tall full-pill container with a nested `36px` circular icon capsule flush against the right edge (`6px` inset) and magnetic hover/active physics:

```html
<button type="button" class="av2-btn av2-btn--primary" id="btnNewVoucher">
  <span class="av2-btn-label">Create voucher</span>
  <span class="av2-btn-capsule" aria-hidden="true">
    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round">
      <path d="M7 17L17 7M9 7h8v8"/>
    </svg>
  </span>
</button>
```

```css
.av2-btn {
  display: inline-flex;
  align-items: center;
  justify-content: space-between;
  gap: 14px;
  min-height: 48px;
  padding: 6px 6px 6px 22px;
  border-radius: var(--av2-radius-pill);
  border: 1px solid transparent;
  font-family: var(--av2-font-ui);
  font-size: 0.875rem;
  font-weight: 500;
  letter-spacing: -0.01em;
  transition: transform var(--av2-dur-fast) var(--av2-ease-fluid),
              background-color var(--av2-dur-fast) var(--av2-ease-fluid),
              border-color var(--av2-dur-fast) var(--av2-ease-fluid);
}

.av2-btn--primary {
  background: var(--av2-surface-obsidian);
  color: var(--av2-ink-inverse);
}

.av2-btn--secondary {
  background: var(--av2-surface-core);
  color: var(--av2-ink-950);
  border-color: var(--av2-hairline-strong);
}

.av2-btn--danger {
  background: var(--av2-accent-crimson);
  color: #ffffff;
}

.av2-btn-capsule {
  width: 36px;
  height: 36px;
  border-radius: var(--av2-radius-pill);
  display: inline-flex;
  align-items: center;
  justify-content: center;
  background: rgba(255, 255, 255, 0.14);
  transition: transform var(--av2-dur-base) var(--av2-ease-fluid),
              background-color var(--av2-dur-fast) var(--av2-ease-fluid);
}

.av2-btn--secondary .av2-btn-capsule {
  background: rgba(15, 17, 21, 0.06);
}

.av2-btn:hover .av2-btn-capsule {
  transform: translate3d(2px, -1px, 0) scale(1.06);
}

.av2-btn:active {
  transform: scale(0.98);
}

/* Compact icon-free ghost button for dense table rows */
.av2-btn--compact {
  min-height: 34px;
  padding: 0 14px;
  font-size: 0.8125rem;
}
```

---

### 2.5 Motion Physics, `IntersectionObserver` & GPU-Safe Performance Guardrails

1. **Zero Layout-Thrashing Animations**: Never transition or animate `top`, `left`, `right`, `bottom`, `width`, `height`, or `margin`. All drawer slides (`translate3d`), toast stacks (`translate3d` + `opacity`), and viewport entry reveals (`translate3d(0, 18px, 0)` -> `translate3d(0, 0, 0)`) use strictly GPU-composited properties.
2. **Replacing `window.addEventListener("scroll")` & Removing `.promo-strip` in `shell.js:5-20`**:
   - Current `shell.js:5-10` injects a customer-facing `.promo-strip` banner (`"Members: Free shipping..."`) above `.topbar`, and `shell.js:12-20` runs `syncTopbarState` on every scroll event.
   - **Disposition**: Refactored v2 `shell.js` **removes** `.promo-strip` injection entirely from the Admin shell (eliminating customer marketing chrome from operator queues) and replaces the scroll listener with a `1px` `<div class="av2-scroll-sentinel" aria-hidden="true"></div>` placed immediately above `.topbar` inside `.admin-main`, observed by `IntersectionObserver` (`threshold: 0`). When the sentinel leaves the viewport, `document.body.classList.add("topbar-condensed")`. (`print.css` still defensively hides `.promo-strip` in case any cached/legacy template emits it.)
3. **Restricted `backdrop-filter`**: Apply `backdrop-filter: blur(18px) saturate(160%)` **only** to the sticky `.topbar` and the `.av2-drawer-backdrop` scrim. Never attach `backdrop-filter` to `.av2-bezel`, `.av2-table-surface`, or scrollable lists.
4. **Reduced-Motion Accessibility**:
```css
@media (prefers-reduced-motion: reduce) {
  *, *::before, *::after {
    animation-duration: 0.01ms !important;
    animation-iteration-count: 1 !important;
    transition-duration: 0.01ms !important;
    scroll-behavior: auto !important;
  }
  [data-reveal] {
    opacity: 1 !important;
    transform: none !important;
  }
}
```

---

### 2.6 Core Vanilla JS & CSS Primitives (`[ABSENT / PLANNED]`)

#### 2.6.1 `admin-api.js` — CSRF-Safe Fetch Client, Session-Expiry Detector & `escapeHtml()` XSS Guard
Resolves three systemic flaws verified in Survey 1 and Survey 3:
- Eliminates duplicated `ctx()` and `buildCsrfHeaders()` across `product-list.js:16-24`, `categories.js:11-21`, and `product-form.js:58-99`.
- Intercepts Spring Security's `302 -> /login` HTML redirect (`redirect: 'follow'` returning `200 OK` with `text/html` when session/CSRF expires per `SecurityConfig.java:111-126`).
- Provides `escapeHtml()` and `safeUrl()` so **zero** dynamic values ever enter `innerHTML` unescaped—`safeUrl()` strictly permits `http:`, `https:`, single-leading-slash relative paths (`/path`, blocking protocol-relative `//evil.com`), `blob:`, and raster `data:image/(png|jpe?g|webp|avif|gif);base64,` URLs (blocking `data:image/svg+xml`), and returns HTML-escaped output safe for `href="..."` / `src="..."` template interpolation.

```javascript
/* [ABSENT / PLANNED] src/main/resources/static/js/admin/core/admin-api.js */
(function (global) {
  "use strict";

  const HTML_ESCAPE_MAP = {
    "&": "&amp;",
    "<": "&lt;",
    ">": "&gt;",
    '"': "&quot;",
    "'": "&#39;",
    "`": "&#96;"
  };

  function escapeHtml(value) {
    if (value === null || value === undefined) {
      return "";
    }
    return String(value).replace(/[&<>"'`]/g, (ch) => HTML_ESCAPE_MAP[ch]);
  }

  function safeUrl(raw) {
    const str = String(raw || "").trim();
    if (!str) return "";
    if (/^(https?:\/\/|\/(?!\/)|blob:|data:image\/(?:png|jpe?g|webp|avif|gif);base64,)/i.test(str)) {
      return escapeHtml(str);
    }
    return "";
  }

  function route(path) {
    const base = (global.APP_CTX || "").replace(/\/+$/, "");
    const clean = String(path || "").replace(/^\/+/, "");
    return `${base}/${clean}`;
  }

  class AdminApiError extends Error {
    constructor(message, { status = 0, code = "API_ERROR", errors = [], redirected = false } = {}) {
      super(message);
      this.name = "AdminApiError";
      this.status = status;
      this.code = code;
      this.errors = errors;
      this.redirected = redirected;
    }
  }

  async function request(path, options = {}) {
    const method = (options.method || "GET").toUpperCase();
    const isFormData = options.body instanceof FormData;
    const headers = new Headers(options.headers || {});
    headers.set("Accept", "application/json");
    headers.set("X-Requested-With", "XMLHttpRequest");

    if (!isFormData && options.body !== undefined && !headers.has("Content-Type")) {
      headers.set("Content-Type", "application/json");
    }

    if (!["GET", "HEAD", "OPTIONS", "TRACE"].includes(method)) {
      const csrf = global.APP_CSRF || {};
      if (csrf.token && csrf.headerName) {
        headers.set(csrf.headerName, csrf.token);
      }
    }

    const fetchOptions = {
      method,
      headers,
      credentials: "same-origin",
      signal: options.signal
    };

    if (options.body !== undefined) {
      fetchOptions.body = isFormData || typeof options.body === "string"
        ? options.body
        : JSON.stringify(options.body);
    }

    const res = await fetch(route(path), fetchOptions);
    const contentType = (res.headers.get("content-type") || "").toLowerCase();

    // Trap Spring Security 302 -> /login HTML redirect when session or CSRF expires
    if (res.redirected && res.url.includes("/login")) {
      throw new AdminApiError("Phiên đăng nhập hoặc CSRF đã hết hạn. Vui lòng đăng nhập lại.", {
        status: 401,
        code: "SESSION_EXPIRED",
        redirected: true
      });
    }
    if (contentType.includes("text/html") && !options.allowHtml) {
      throw new AdminApiError("Máy chủ trả về HTML thay vì JSON (phiên làm việc có thể đã hết hạn).", {
        status: res.status || 401,
        code: "UNEXPECTED_HTML"
      });
    }

    if (res.status === 204) {
      return null;
    }

    const payload = contentType.includes("application/json")
      ? await res.json().catch(() => null)
      : await res.text().catch(() => null);

    if (!res.ok) {
      const msg = (payload && (payload.message || payload.detail)) || `Request failed (${res.status})`;
      const code = (payload && payload.code) || (res.status === 403 ? "FORBIDDEN" : "HTTP_ERROR");
      const errors = (payload && Array.isArray(payload.errors)) ? payload.errors : [];
      throw new AdminApiError(msg, { status: res.status, code, errors });
    }

    return payload;
  }

  global.AdminApi = {
    get: (path, opts) => request(path, { ...opts, method: "GET" }),
    post: (path, body, opts) => request(path, { ...opts, method: "POST", body }),
    put: (path, body, opts) => request(path, { ...opts, method: "PUT", body }),
    patch: (path, body, opts) => request(path, { ...opts, method: "PATCH", body }),
    del: (path, opts) => request(path, { ...opts, method: "DELETE" }),
    route,
    escapeHtml,
    safeUrl,
    AdminApiError
  };
})(window);
```

#### 2.6.2 `admin-drawer.js` & `drawer.css` — 540px Slide-Over Sheet Drawer
```css
/* [ABSENT / PLANNED] src/main/resources/static/css/admin/v2/drawer.css */
.av2-drawer-backdrop {
  position: fixed;
  inset: 0;
  z-index: var(--av2-z-drawer-backdrop);
  background: var(--av2-backdrop-scrim);
  backdrop-filter: blur(8px);
  opacity: 0;
  pointer-events: none;
  transition: opacity var(--av2-dur-base) var(--av2-ease-fluid);
}

.av2-drawer-backdrop.is-open {
  opacity: 1;
  pointer-events: auto;
}

.av2-drawer {
  position: fixed;
  top: 12px;
  right: 12px;
  bottom: 12px;
  width: min(var(--av2-drawer-w), calc(100vw - 24px));
  z-index: var(--av2-z-drawer);
  background: var(--av2-surface-bezel);
  border: 1px solid var(--av2-hairline);
  border-radius: var(--av2-radius-shell);
  padding: var(--av2-bezel-pad);
  box-shadow: var(--av2-shadow-drawer);
  transform: translate3d(calc(100% + 24px), 0, 0);
  visibility: hidden;
  transition:
    transform var(--av2-dur-base) var(--av2-ease-fluid),
    visibility 0s linear var(--av2-dur-base);
}

.av2-drawer.is-open {
  transform: translate3d(0, 0, 0);
  visibility: visible;
  transition:
    transform var(--av2-dur-base) var(--av2-ease-fluid),
    visibility 0s linear 0s;
}

.av2-drawer-inner {
  display: flex;
  flex-direction: column;
  height: 100%;
  background: var(--av2-surface-core);
  border: 1px solid var(--av2-hairline);
  border-radius: var(--av2-radius-core);
  overflow: hidden;
}

.av2-drawer-header {
  display: flex;
  align-items: flex-start;
  justify-content: space-between;
  gap: 16px;
  padding: 22px 24px 18px;
  border-bottom: 1px solid var(--av2-hairline);
}

.av2-drawer-body {
  flex: 1 1 auto;
  overflow-y: auto;
  padding: 22px 24px;
}

.av2-drawer-footer {
  display: flex;
  align-items: center;
  justify-content: flex-end;
  gap: 12px;
  padding: 16px 24px;
  border-top: 1px solid var(--av2-hairline);
  background: var(--av2-surface-subtle);
}

@media (max-width: 760px) {
  .av2-drawer {
    top: 0;
    right: 0;
    bottom: 0;
    width: 100vw;
    border-radius: 0;
    padding: 0;
  }
  .av2-drawer-inner {
    border-radius: 0;
  }
}
```

```javascript
/* [ABSENT / PLANNED] src/main/resources/static/js/admin/core/admin-drawer.js */
(function (global) {
  "use strict";

  const FOCUSABLE = 'a[href], button:not([disabled]):not([hidden]), textarea:not([disabled]):not([hidden]), input:not([disabled]):not([hidden]):not([type="hidden"]), select:not([disabled]):not([hidden]), [tabindex]:not([tabindex="-1"]):not([hidden])';
  let backdropEl = null;
  let drawerEl = null;
  let titleEl = null;
  let eyebrowEl = null;
  let bodyEl = null;
  let footerEl = null;
  let lastTrigger = null;
  let onCloseCallback = null;

  function getVisibleFocusables() {
    if (!drawerEl) return [];
    return Array.from(drawerEl.querySelectorAll(FOCUSABLE)).filter((el) => {
      if (el.closest("[hidden]")) return false;
      return !(el.offsetParent === null && el.getClientRects().length === 0);
    });
  }

  function ensureMount() {
    if (drawerEl) return;
    backdropEl = document.createElement("div");
    backdropEl.className = "av2-drawer-backdrop";
    backdropEl.addEventListener("click", close);

    drawerEl = document.createElement("aside");
    drawerEl.className = "av2-drawer";
    drawerEl.setAttribute("role", "dialog");
    drawerEl.setAttribute("aria-modal", "true");
    drawerEl.setAttribute("aria-labelledby", "av2DrawerTitle");
    drawerEl.innerHTML = `
      <div class="av2-drawer-inner">
        <header class="av2-drawer-header">
          <div>
            <div class="av2-eyebrow" id="av2DrawerEyebrow"></div>
            <h2 class="av2-drawer-title" id="av2DrawerTitle"></h2>
          </div>
          <button type="button" class="av2-btn av2-btn--secondary av2-btn--compact" data-drawer-close aria-label="Close drawer">ESC</button>
        </header>
        <div class="av2-drawer-body" id="av2DrawerBody"></div>
        <footer class="av2-drawer-footer" id="av2DrawerFooter" hidden></footer>
      </div>
    `;

    document.body.appendChild(backdropEl);
    document.body.appendChild(drawerEl);

    titleEl = drawerEl.querySelector("#av2DrawerTitle");
    eyebrowEl = drawerEl.querySelector("#av2DrawerEyebrow");
    bodyEl = drawerEl.querySelector("#av2DrawerBody");
    footerEl = drawerEl.querySelector("#av2DrawerFooter");
    drawerEl.querySelector("[data-drawer-close]").addEventListener("click", close);

    document.addEventListener("keydown", (e) => {
      if (!drawerEl.classList.contains("is-open")) return;
      if (e.key === "Escape") {
        e.preventDefault();
        close();
        return;
      }
      if (e.key === "Tab") {
        const focusables = getVisibleFocusables();
        if (!focusables.length) return;
        const first = focusables[0];
        const last = focusables[focusables.length - 1];
        if (e.shiftKey && document.activeElement === first) {
          e.preventDefault();
          last.focus();
        } else if (!e.shiftKey && document.activeElement === last) {
          e.preventDefault();
          first.focus();
        }
      }
    });
  }

  function open({ eyebrow = "", title = "", bodyHtml = "", footerHtml = "", onClose = null } = {}) {
    ensureMount();
    const wasOpen = drawerEl.classList.contains("is-open");
    if (!wasOpen) {
      lastTrigger = document.activeElement;
    } else if (onCloseCallback) {
      const prevCb = onCloseCallback;
      onCloseCallback = null;
      prevCb();
    }
    onCloseCallback = typeof onClose === "function" ? onClose : null;
    eyebrowEl.textContent = eyebrow;
    titleEl.textContent = title;
    bodyEl.innerHTML = bodyHtml;

    if (footerHtml) {
      footerEl.innerHTML = footerHtml;
      footerEl.hidden = false;
    } else {
      footerEl.innerHTML = "";
      footerEl.hidden = true;
    }

    document.body.style.overflow = "hidden";
    backdropEl.classList.add("is-open");
    drawerEl.classList.add("is-open");

    requestAnimationFrame(() => {
      const focusables = getVisibleFocusables();
      if (focusables.length) focusables[0].focus();
    });

    return { bodyEl, footerEl, drawerEl };
  }

  function close() {
    if (!drawerEl || !drawerEl.classList.contains("is-open")) return;
    backdropEl.classList.remove("is-open");
    drawerEl.classList.remove("is-open");
    document.body.style.overflow = "";
    if (onCloseCallback) {
      const cb = onCloseCallback;
      onCloseCallback = null;
      cb();
    }
    if (lastTrigger && typeof lastTrigger.focus === "function") {
      lastTrigger.focus();
    }
  }

  global.AdminDrawer = { open, close, getBody: () => bodyEl, getFooter: () => footerEl };
})(window);
```

#### 2.6.3 `admin-toast.js` & `toast.css` — Sonner-Style Stacked Toast Manager
Replaces every `window.alert()`, `window.confirm()`, and inline banner hack. Supports `success`, `error`, `warning`, `info`, `promise(asyncFn, messages)`, and `action` buttons (e.g., Undo / Re-login redirect on `SESSION_EXPIRED`).

```css
/* [ABSENT / PLANNED] src/main/resources/static/css/admin/v2/toast.css */
.av2-toast-region {
  position: fixed;
  right: 24px;
  bottom: 24px;
  z-index: var(--av2-z-toast);
  display: flex;
  flex-direction: column-reverse;
  gap: 10px;
  width: min(390px, calc(100vw - 32px));
  pointer-events: none;
}

.av2-toast {
  pointer-events: auto;
  display: flex;
  align-items: flex-start;
  justify-content: space-between;
  gap: 12px;
  padding: 14px 16px;
  border-radius: 18px;
  background: var(--av2-surface-obsidian);
  color: var(--av2-ink-inverse);
  border: 1px solid var(--av2-hairline-inverse);
  box-shadow: var(--av2-shadow-toast);
  transform: translate3d(0, 16px, 0) scale(0.96);
  opacity: 0;
  transition:
    transform var(--av2-dur-base) var(--av2-ease-fluid),
    opacity var(--av2-dur-fast) var(--av2-ease-fluid);
}

.av2-toast.is-visible {
  transform: translate3d(0, 0, 0) scale(1);
  opacity: 1;
}

.av2-toast--error { border-color: rgba(200, 16, 46, 0.55); }
.av2-toast--success { border-color: rgba(13, 122, 74, 0.55); }
.av2-toast--warning { border-color: rgba(180, 105, 14, 0.55); }

.av2-toast-title { font-size: 0.875rem; font-weight: 600; line-height: 1.35; }
.av2-toast-desc { margin-top: 3px; font-size: 0.8125rem; color: var(--av2-ink-inverse-muted); line-height: 1.4; }
.av2-toast-action {
  padding: 6px 12px;
  border-radius: var(--av2-radius-pill);
  border: 1px solid var(--av2-hairline-inverse);
  background: rgba(255, 255, 255, 0.10);
  color: #ffffff;
  font-size: 0.75rem;
  font-weight: 500;
  white-space: nowrap;
}
```

```javascript
/* [ABSENT / PLANNED] src/main/resources/static/js/admin/core/admin-toast.js */
(function (global) {
  "use strict";

  let regionEl = null;
  const MAX_VISIBLE = 4;

  function ensureRegion() {
    if (regionEl) return regionEl;
    regionEl = document.createElement("section");
    regionEl.className = "av2-toast-region";
    regionEl.setAttribute("aria-live", "polite");
    regionEl.setAttribute("aria-label", "Notifications");
    document.body.appendChild(regionEl);
    return regionEl;
  }

  const FALLBACK_ESCAPE_MAP = {
    "&": "&amp;",
    "<": "&lt;",
    ">": "&gt;",
    '"': "&quot;",
    "'": "&#39;",
    "`": "&#96;"
  };

  function fallbackEscapeHtml(value) {
    if (value === null || value === undefined) {
      return "";
    }
    return String(value).replace(/[&<>"'`]/g, (ch) => FALLBACK_ESCAPE_MAP[ch]);
  }

  function dismiss(toastEl) {
    if (!toastEl || !toastEl.parentNode || toastEl.dataset.dismissing === "true") return;
    toastEl.dataset.dismissing = "true";
    toastEl.classList.remove("is-visible");

    let cleaned = false;
    const cleanup = () => {
      if (cleaned) return;
      cleaned = true;
      toastEl.removeEventListener("transitionend", onEnd);
      if (toastEl.parentNode) toastEl.remove();
    };
    const onEnd = (e) => {
      if (e.target === toastEl && e.propertyName === "transform") {
        cleanup();
      }
    };

    toastEl.addEventListener("transitionend", onEnd);
    setTimeout(cleanup, 430);
  }

  function show(type, title, options = {}) {
    const region = ensureRegion();
    while (region.children.length >= MAX_VISIBLE) {
      region.firstElementChild.remove();
    }

    const esc = (global.AdminApi && typeof global.AdminApi.escapeHtml === "function")
      ? global.AdminApi.escapeHtml
      : fallbackEscapeHtml;
    const el = document.createElement("article");
    el.className = `av2-toast av2-toast--${type}`;
    el.setAttribute("role", type === "error" ? "alert" : "status");

    const hasDesc = options.description !== undefined && options.description !== null && options.description !== "";
    const descHtml = hasDesc ? `<div class="av2-toast-desc">${esc(options.description)}</div>` : "";
    const hasAction = options.actionLabel !== undefined && options.actionLabel !== null && options.actionLabel !== "";
    const actionHtml = hasAction
      ? `<button type="button" class="av2-toast-action">${esc(options.actionLabel)}</button>`
      : "";

    el.innerHTML = `
      <div>
        <div class="av2-toast-title">${esc(title)}</div>
        ${descHtml}
      </div>
      ${actionHtml}
    `;

    if (hasAction && typeof options.onAction === "function") {
      el.querySelector(".av2-toast-action").addEventListener("click", () => {
        options.onAction();
        dismiss(el);
      });
    }

    region.appendChild(el);
    requestAnimationFrame(() => el.classList.add("is-visible"));

    const duration = options.duration ?? (type === "error" ? 6500 : 4200);
    if (duration > 0) {
      let timer = setTimeout(() => dismiss(el), duration);
      el.addEventListener("mouseenter", () => clearTimeout(timer));
      el.addEventListener("mouseleave", () => {
        timer = setTimeout(() => dismiss(el), 1800);
      });
    }

    return { dismiss: () => dismiss(el), el };
  }

  async function promise(asyncTask, { loading = "Đang xử lý...", success = "Hoàn tất", error = "Thao tác thất bại" } = {}) {
    const pending = show("info", loading, { duration: 0 });
    try {
      const result = await asyncTask;
      pending.dismiss();
      show("success", typeof success === "function" ? success(result) : success);
      return result;
    } catch (err) {
      pending.dismiss();
      const desc = err && err.message ? err.message : "";
      show("error", typeof error === "function" ? error(err) : error, { description: desc });
      throw err;
    }
  }

  global.AdminToast = {
    success: (title, opts) => show("success", title, opts),
    error: (title, opts) => show("error", title, opts),
    warning: (title, opts) => show("warning", title, opts),
    info: (title, opts) => show("info", title, opts),
    promise
  };
})(window);
```

#### 2.6.4 `skeleton.css` — GPU-Safe Skeleton Shimmer
Uses a `translate3d(-100%, 0, 0)` -> `translate3d(100%, 0, 0)` pseudo-element sweep (`background-position` animation is avoided to prevent paint-layer invalidation):

```css
/* [ABSENT / PLANNED] src/main/resources/static/css/admin/v2/skeleton.css */
.av2-skeleton {
  position: relative;
  overflow: hidden;
  background: var(--av2-surface-subtle);
  border-radius: var(--av2-radius-sm);
}

.av2-skeleton::after {
  content: "";
  position: absolute;
  inset: 0;
  transform: translate3d(-100%, 0, 0);
  background: linear-gradient(
    90deg,
    transparent 0%,
    rgba(255, 255, 255, 0.72) 50%,
    transparent 100%
  );
  animation: av2-shimmer 1.35s var(--av2-ease-fluid) infinite;
  will-change: transform;
}

@keyframes av2-shimmer {
  to { transform: translate3d(100%, 0, 0); }
}

.av2-skeleton--kpi { height: 148px; border-radius: var(--av2-radius-core); }
.av2-skeleton--chart { height: 300px; border-radius: var(--av2-radius-core); }
.av2-skeleton--row { height: 48px; margin-bottom: 10px; }
.av2-skeleton--drawer-line { height: 20px; margin-bottom: 12px; }
```

#### 2.6.5 `shell.css`, `components.css` (Core Table, Form Controls, Pagination & Mobile Collapse) & `print.css`
```css
/* [ABSENT / PLANNED] src/main/resources/static/css/admin/v2/shell.css */
*, *::before, *::after { box-sizing: border-box; }
html { color-scheme: light; }
body {
  margin: 0;
  min-height: 100vh;
  background: var(--av2-canvas);
  color: var(--av2-ink-950);
  font-family: var(--av2-font-ui);
  -webkit-font-smoothing: antialiased;
}

.admin-shell {
  display: grid;
  grid-template-columns: var(--av2-sidebar-w) minmax(0, 1fr);
  min-height: 100vh;
}

.admin-sidebar {
  position: sticky;
  top: 0;
  height: 100vh;
  padding: 24px 18px;
  background: var(--av2-surface-core);
  border-right: 1px solid var(--av2-hairline);
  overflow-y: auto;
  z-index: var(--av2-z-sidebar-mobile);
}

.admin-main {
  min-width: 0;
  display: flex;
  flex-direction: column;
}

.av2-scroll-sentinel {
  height: 1px;
  width: 100%;
  pointer-events: none;
}

.topbar {
  position: sticky;
  top: 0;
  z-index: var(--av2-z-sticky);
  padding: 20px 36px;
  background: var(--av2-surface-glass);
  backdrop-filter: blur(18px) saturate(160%);
  border-bottom: 1px solid transparent;
  transition:
    background-color var(--av2-dur-fast) var(--av2-ease-fluid),
    border-color var(--av2-dur-fast) var(--av2-ease-fluid);
}

body.topbar-condensed .topbar {
  border-bottom-color: var(--av2-hairline);
  box-shadow: var(--av2-shadow-ambient);
}

.topbar-inner {
  max-width: var(--av2-content-max);
  margin: 0 auto;
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 20px;
}

.content-wrap {
  width: 100%;
  max-width: var(--av2-content-max);
  margin: 0 auto;
  padding: 28px 36px 56px;
}

.av2-eyebrow {
  font-family: var(--av2-font-mono);
  font-size: 0.7rem;
  letter-spacing: 0.14em;
  text-transform: uppercase;
  color: var(--av2-ink-500);
}

.page-title {
  margin: 4px 0 0;
  font-family: var(--av2-font-heading);
  font-size: clamp(1.5rem, 2.2vw, 2rem);
  font-weight: 600;
  letter-spacing: -0.025em;
  color: var(--av2-ink-950);
}

@media (max-width: 768px) {
  .admin-shell {
    grid-template-columns: 1fr;
  }
  .admin-sidebar {
    position: fixed;
    inset: 0 auto 0 0;
    width: min(var(--av2-sidebar-w), 84vw);
    transform: translate3d(-100%, 0, 0);
    transition: transform var(--av2-dur-base) var(--av2-ease-fluid);
    box-shadow: var(--av2-shadow-drawer);
  }
  body.sidebar-open .admin-sidebar {
    transform: translate3d(0, 0, 0);
  }
  .topbar {
    padding: 14px 18px;
  }
  .topbar-inner {
    flex-wrap: wrap;
    gap: 12px;
  }
  .content-wrap {
    padding: 18px 18px 40px;
  }
}
```

```css
/* [ABSENT / PLANNED] src/main/resources/static/css/admin/v2/components.css (Core Table, Form Controls & Rescued Pagination) */
.av2-stat-grid {
  display: grid;
  grid-template-columns: repeat(4, minmax(0, 1fr));
  gap: 18px;
}

.av2-kpi-figure {
  font-family: var(--av2-font-display);
  font-variant-numeric: tabular-nums lining-nums;
  font-size: clamp(1.75rem, 2.4vw, 2.25rem);
  font-weight: 600;
  letter-spacing: -0.03em;
  color: var(--av2-ink-950);
}

.av2-table-wrap {
  width: 100%;
  overflow-x: auto;
}

.av2-table {
  width: 100%;
  border-collapse: collapse;
  font-size: 0.875rem;
}

.av2-table th {
  padding: 13px 16px;
  text-align: left;
  font-family: var(--av2-font-mono);
  font-size: 0.72rem;
  font-weight: 500;
  letter-spacing: 0.06em;
  text-transform: uppercase;
  color: var(--av2-ink-500);
  background: var(--av2-surface-subtle);
  border-bottom: 1px solid var(--av2-hairline);
  white-space: nowrap;
}

.av2-table td {
  padding: 14px 16px;
  color: var(--av2-ink-700);
  border-bottom: 1px solid var(--av2-hairline);
  vertical-align: middle;
}

.av2-table tbody tr:last-child td {
  border-bottom: 0;
}

.av2-table tbody tr:hover {
  background: var(--av2-surface-subtle);
}

.av2-num {
  font-family: var(--av2-font-mono);
  font-variant-numeric: tabular-nums lining-nums;
}

.av2-input,
.av2-select,
.av2-textarea {
  width: 100%;
  min-height: 42px;
  padding: 9px 14px;
  border-radius: var(--av2-radius-sm);
  border: 1px solid var(--av2-hairline-strong);
  background: var(--av2-surface-core);
  color: var(--av2-ink-950);
  font-family: var(--av2-font-ui);
  font-size: 0.875rem;
  transition:
    border-color var(--av2-dur-fast) var(--av2-ease-fluid),
    box-shadow var(--av2-dur-fast) var(--av2-ease-fluid);
}

.av2-textarea {
  min-height: 88px;
  resize: vertical;
}

.av2-badge {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  padding: 4px 10px;
  border-radius: var(--av2-radius-pill);
  font-size: 0.75rem;
  font-weight: 600;
  line-height: 1.2;
  white-space: nowrap;
}

.av2-badge--success { background: var(--av2-status-success-bg); color: var(--av2-status-success); }
.av2-badge--warn { background: var(--av2-status-warn-bg); color: var(--av2-status-warn); }
.av2-badge--danger { background: var(--av2-status-danger-bg); color: var(--av2-status-danger); }
.av2-badge--info { background: var(--av2-status-info-bg); color: var(--av2-status-info); }
.av2-badge--neutral { background: var(--av2-surface-subtle); color: var(--av2-ink-700); }

/* Rescued & modernized pagination from legacy list-product.css:222-281 */
.pagination {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 6px;
  padding: 16px;
  border-top: 1px solid var(--av2-hairline);
  font-size: 0.8125rem;
  white-space: nowrap;
}

.pg-nav {
  display: inline-flex;
  align-items: center;
  gap: 4px;
  border: 1px solid transparent;
  background: transparent;
  color: var(--av2-ink-950);
  padding: 6px 12px;
  border-radius: var(--av2-radius-pill);
  font-weight: 500;
  cursor: pointer;
}

.pg-nav:disabled { opacity: 0.35; cursor: default; }
.pg-nav:not(:disabled):hover { background: var(--av2-surface-subtle); }
.pg-pages { display: inline-flex; align-items: center; gap: 4px; }

.pg-num {
  min-width: 34px;
  height: 34px;
  padding: 0 8px;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  border: 1px solid transparent;
  background: transparent;
  color: var(--av2-ink-700);
  border-radius: var(--av2-radius-pill);
  font-family: var(--av2-font-mono);
  font-variant-numeric: tabular-nums;
  cursor: pointer;
}

.pg-num:hover { background: var(--av2-surface-subtle); }
.pg-num.is-active {
  background: var(--av2-surface-obsidian);
  color: var(--av2-ink-inverse);
  font-weight: 600;
}

@media (max-width: 1024px) {
  .av2-stat-grid { grid-template-columns: repeat(2, minmax(0, 1fr)); }
}

@media (max-width: 640px) {
  .av2-stat-grid { grid-template-columns: 1fr; }
}
```

```css
/* [ABSENT / PLANNED] src/main/resources/static/css/admin/v2/print.css */
#invoicePrintMount {
  display: none;
}

@media print {
  @page {
    size: A4 portrait;
    margin: 14mm;
  }

  html,
  body {
    overflow: visible !important;
    height: auto !important;
    background: #ffffff !important;
    color: #000000 !important;
  }

  /* #invoicePrintMount MUST be appended directly under <body>, outside .admin-shell */
  .admin-shell,
  .promo-strip,
  .av2-drawer,
  .av2-drawer-backdrop,
  .av2-toast-region {
    display: none !important;
  }

  #invoicePrintMount {
    display: block !important;
    position: static !important;
    width: 100% !important;
    background: #ffffff !important;
    color: #000000 !important;
    font-family: var(--av2-font-ui);
    font-size: 11pt;
    line-height: 1.45;
  }

  .av2-invoice-head {
    display: flex;
    justify-content: space-between;
    align-items: flex-start;
    padding-bottom: 12px;
    border-bottom: 1.5pt solid #000000;
    margin-bottom: 16px;
  }

  .av2-invoice-table {
    width: 100%;
    border-collapse: collapse;
    margin: 14px 0;
  }

  .av2-invoice-table th,
  .av2-invoice-table td {
    padding: 7px 8px;
    border-bottom: 0.75pt solid #d4d4d8;
    text-align: left;
  }

  .av2-invoice-table tr {
    break-inside: avoid;
  }

  .av2-invoice-totals {
    margin-left: auto;
    width: 260px;
    break-inside: avoid;
  }
}
```

---

## 3. Part II — Cross-Cutting Backend, Security & Flyway Schema Hardening

### 3.1 Spring Security 6 Hardening (`SecurityConfig.java`)

1. **Close Critical Privilege Escalation on `POST /api/coupons/admin/create`**:
   - **Current Defect**: `CouponController.java:17,30-35` exposes `POST /api/coupons/admin/create`. Because `SecurityConfig.java:62,85` only restricts `/api/v1/admin/**` and `/admin/**` to `hasRole("ADMIN")`, `POST /api/coupons/admin/create` falls through to `.anyRequest().authenticated()` (`SecurityConfig.java:87`). **Any `ROLE_USER` customer can mint unlimited 100% discount coupons.**
   - **Target Fix**:
     1. Enable `@EnableMethodSecurity` on `SecurityConfig.java` (currently 0 occurrences of `@EnableMethodSecurity`, `@PreAuthorize`, `@Secured`, or `@RolesAllowed` exist across all 204 `.java` files).
     2. Annotate every admin controller class (`AdminPageController`, `AdminPageDataController`, `AdminProductController`, `AdminCategoryController`, plus planned `AdminDashboardController`, `AdminOrderController`, `AdminCouponController`, `AdminUserController`) with `@PreAuthorize("hasRole('ADMIN')")`.
     3. Move coupon administration strictly to `/admin/api/coupons/**` (`AdminCouponController` **`[ABSENT / PLANNED]`**) and deprecate/remove `POST /api/coupons/admin/create` from `CouponController` (if temporarily retained during rollout, annotate `@PreAuthorize("hasRole('ADMIN')")` and return `Deprecation: true` + `Sunset` headers).

2. **Request-Aware JSON `AuthenticationEntryPoint` & `AccessDeniedHandler` for `/admin/api/**`**:
   - **Current Defect**: In `SecurityConfig.java:71-129` (`@Order(3)`), unauthenticated `fetch()` requests to `/admin/api/**` hit `formLogin` and receive `302 Found -> /login` (HTML). Furthermore, `SecurityConfig.java:111-126` catches `CsrfException`, invalidates the session, clears `JSESSIONID`, and returns `302 Found -> /login?expired=true` (HTML), while non-CSRF `AccessDeniedException` calls `response.sendError(403)` (Tomcat HTML error page).
   - **Target Fix**: Keep Cookie + HTTP Session + CSRF (`window.APP_CSRF`) for `/admin/**` JSP + `/admin/api/**` AJAX calls, and configure `RequestMatcher`-aware handlers inside `@Order(3)` `.exceptionHandling(...)`:
     - Match `/admin/api/**` (or `X-Requested-With: XMLHttpRequest` / `Accept: application/json`):
       - **`AuthenticationEntryPoint`** -> HTTP `401 Unauthorized`, `Content-Type: application/json`, body `{"status":401,"code":"UNAUTHORIZED","message":"Authentication required or session expired.","path":"/admin/api/...","timestamp":...}`.
       - **`AccessDeniedHandler`** -> If `CsrfException`, invalidate expired session and clear the `JSESSIONID` cookie with `cookie.setPath("/")`, `cookie.setHttpOnly(true)`, and `cookie.setMaxAge(0)` **without** `302` redirect, returning HTTP `403 Forbidden`, `Content-Type: application/json`, `code: "CSRF_EXPIRED"`; otherwise return HTTP `403 Forbidden` with `code: "ACCESS_DENIED"`.
     - Non-API HTML requests (`/admin`, `/admin/order/list`, etc.) preserve `302` redirects to `/login` or `/login?expired=true`.

---

### 3.2 `GlobalExceptionHandler` & Standardized Error Envelope

**Current Defect (`src/main/java/vn/demo/nike/shared/exception/GlobalExceptionHandler.java:32-164`)**:
- `ErrorResponse` (`shared/dto/ErrorResponse.java:3-6`) contains only `(int status, String message, Long timestamp)`.
- `@Valid` failures on `@RequestBody` throw `MethodArgumentNotValidException`; invalid path/query params throw `HandlerMethodValidationException` / `ConstraintViolationException`; malformed JSON / invalid enum values (e.g., invalid `OrderStatus`) throw `HttpMessageNotReadableException`. None are handled in `GlobalExceptionHandler`, causing all of them to fall into `@ExceptionHandler(Exception.class)` (`:129-133`) and return HTTP `500 Internal Server Error`!
- Missing domain exception handlers in `GlobalExceptionHandler`: `OutOfLimitException` (`features/coupon/exception/`), `InvalidFileMappingException`, `InvalidUploadedImageException`, `ProductColorNotFoundException` (`features/admin/product/exception/`), `ConflictException` **`[ABSENT / PLANNED]`**, and `AccessDeniedException`. Furthermore, `handleDataIntegrity` (`GlobalExceptionHandler.java:51-55`) currently returns `400 Bad Request` (`HttpStatus.BAD_REQUEST`) for `DataIntegrityViolationException`, contradicting `409 Conflict` expectations on concurrent `uk_category_name` / `uc_coupons_code` / `uk_product_variants_sku` races.

**Target Error Envelope (`[ABSENT / PLANNED]` backward-compatible extension of `ErrorResponse`)**:
Retain existing `status`, `message`, `timestamp` fields and expose a **backward-compatible 3-argument delegating constructor** `public ErrorResponse(int status, String message, Long timestamp) { this(status, null, message, null, timestamp, List.of()); }` so all 25 existing `@ExceptionHandler` call sites and storefront JS compile untouched, while adding optional `code`, `path`, and `errors[]`:

```json
{
  "status": 400,
  "code": "VALIDATION_ERROR",
  "message": "Request validation failed",
  "path": "/admin/api/coupons",
  "timestamp": 1795754645000,
  "errors": [
    { "field": "discountValue", "message": "must be greater than 0" },
    { "field": "endDate", "message": "endDate must be strictly after startDate" }
  ]
}
```

**Required New `@ExceptionHandler` Mappings in `GlobalExceptionHandler`**:
| Exception Class | HTTP Status | `code` | Notes |
|---|---|---|---|
| `MethodArgumentNotValidException` | `400 Bad Request` | `VALIDATION_ERROR` | Maps `BindingResult.getFieldErrors()` + `getGlobalErrors()` into `errors[]` |
| `HandlerMethodValidationException` / `ConstraintViolationException` | `400 Bad Request` | `CONSTRAINT_VIOLATION` | Maps parameter violations |
| `HttpMessageNotReadableException` | `400 Bad Request` | `MALFORMED_JSON` | Handles bad JSON syntax and invalid Enum values safely without leaking stack traces |
| `InvalidFileMappingException`, `InvalidUploadedImageException` | `400 Bad Request` | `INVALID_PRODUCT_MEDIA` | Product upload validation |
| `ProductColorNotFoundException` | `404 Not Found` | `PRODUCT_COLOR_NOT_FOUND` | Variant/color lookup failure |
| `OutOfLimitException` | `409 Conflict` | `COUPON_USAGE_LIMIT_REACHED` | Coupon redemption limit reached |
| `ConflictException` **`[ABSENT / PLANNED]`** | `409 Conflict` | `CONFLICT` (or domain code e.g. `LAST_ACTIVE_ADMIN_FORBIDDEN`) | Business conflict errors in Modules 3, 4, 5, 6 |
| `DataIntegrityViolationException` (`GlobalExceptionHandler.java:51-55`, update from `400` -> `409`) | `409 Conflict` | `DATA_INTEGRITY_CONFLICT` (or constraint-mapped `DUPLICATE_COUPON_CODE` / `DUPLICATE_CATEGORY_NAME` / `DUPLICATE_SKU`) | Maps concurrent unique-key races (`uk_category_name`, `uc_coupons_code`, `uk_product_variants_sku`, `uk_coupon_usage_coupon_order`) and FK violations to `409 Conflict` instead of `400` |
| `ObjectOptimisticLockingFailureException` / `OptimisticLockException` | `409 Conflict` | `CONCURRENT_MODIFICATION` | `@Version` conflict on `Order` / `ProductVariant` / `Coupon` |
| `AccessDeniedException` | `403 Forbidden` | `ACCESS_DENIED` | When `@PreAuthorize("hasRole('ADMIN')")` rejects an authenticated caller |

---

### 3.3 Flyway `V11` Schema Hardening & Existing Entity/Repo Bug Fixes

All schema changes MUST ship via Flyway (`V11__admin_v2_hardening.sql` **`[ABSENT / PLANNED]`**) because `spring.jpa.hibernate.ddl-auto=validate` (`application.properties:13`) will fail application startup if JPA entities diverge from MySQL 8 DDL.

#### 3.3.1 Pre-Existing Repository & Entity Drift Bugs to Fix Alongside V11
1. **`ProductStylePostRepository.java:14`**: `Page<StylePostStatus> findByStatus(StylePostStatus status, Pageable pageable)` returns the enum `StylePostStatus` instead of `Page<ProductStylePost>` — must be corrected to `Page<ProductStylePost>` before any admin moderation or product-cleanup query uses it.
2. **`CouponRepository.java:16`**: `Object findByCode(String code)` returns raw `Object` — replace with `Optional<Coupon> findByCodeIgnoreCase(String code)` (already at `CouponRepository.java:12`) and add atomic conditional increment `@Modifying(flushAutomatically = true) @Query` (without `clearAutomatically = true`, see Module 5 `§4.5(c)`).
3. **`order_items.size` & `order_items.color` Truncation Drift**: `product_variants.size` is `VARCHAR(50)` (`V1:113`) while `order_items.size` is `VARCHAR(20)` (`V1:180`); `product_colors.color_name` is `VARCHAR(100)` (`V1:79`) while `order_items.color` is `VARCHAR(50)` (`V1:181`). Checkout snapshots fail on MySQL strict mode (`DataIntegrityViolationException`) for long colorways or wide sizes! **Implementation reminder**: alongside `V11` widening `order_items`, update `@Column(name = "size", length = 50)` and `@Column(name = "color", length = 100)` on `OrderItem.java:33-37` (`ddl-auto=validate`). Also ensure `CouponService.applyCoupon` (`CouponService.java:60`) null-checks `coupon.getMinimumOrderAmount()` in addition to `V11` backfilling `0.00`.
4. **`product_style_posts` `RESTRICT` FK Blocking `AdminProductService.deleteProduct()`**: `V10__create_product_style_posts_table.sql:14` defines `FOREIGN KEY (product_id) REFERENCES products(id)` (`RESTRICT`), which blocks `productRepository.delete(product)` (`AdminProductService.java:101`) whenever a product has any style post. Either cascade/archive style posts or transition catalog deletion to `ProductStatus.DISCONTINUED` soft-archiving when historical orders/style posts exist.

#### 3.3.2 Flyway `V11__admin_v2_hardening.sql` **`[ABSENT / PLANNED]`** Complete Migration Plan
```sql
-- [ABSENT / PLANNED] src/main/resources/db/migration/V11__admin_v2_hardening.sql
-- 1. Reconcile order_items snapshot column widths with product_variants / product_colors
-- (Also update @Column(length = 50 / 100) on OrderItem.java:33-37)
ALTER TABLE order_items
    MODIFY COLUMN size VARCHAR(50) NULL,
    MODIFY COLUMN color VARCHAR(100) NULL;

-- 2. Module 1 & 2 & 6: Orders indexes, optimistic locking, fulfillment audit & coupon linkage
ALTER TABLE orders
    ADD COLUMN version BIGINT NOT NULL DEFAULT 0,
    ADD COLUMN coupon_id BIGINT NULL,
    ADD COLUMN coupon_code VARCHAR(50) NULL,
    ADD COLUMN tracking_number VARCHAR(100) NULL,
    ADD COLUMN carrier VARCHAR(60) NULL,
    ADD COLUMN cancel_reason VARCHAR(500) NULL,
    ADD COLUMN admin_note VARCHAR(500) NULL,
    ADD COLUMN status_updated_at DATETIME(6) NULL,
    ADD COLUMN status_updated_by BIGINT NULL,
    ADD CONSTRAINT fk_orders_coupon FOREIGN KEY (coupon_id) REFERENCES coupons (id) ON DELETE SET NULL,
    ADD CONSTRAINT fk_orders_status_updated_by FOREIGN KEY (status_updated_by) REFERENCES users (id) ON DELETE SET NULL;

CREATE INDEX idx_orders_create_date ON orders (create_date DESC);
CREATE INDEX idx_orders_status_create_date ON orders (order_status, create_date DESC);
CREATE INDEX idx_orders_user_status_created ON orders (user_id, order_status, create_date DESC);

-- 3. Module 3: Product catalog & matrix variant integrity
CREATE INDEX idx_products_create_date ON products (create_date DESC);

UPDATE product_variants SET stock = 0 WHERE stock IS NULL OR stock < 0;
UPDATE product_variants SET active = b'1' WHERE active IS NULL;
UPDATE product_variants SET size = 'ONE_SIZE' WHERE size IS NULL OR TRIM(size) = '';
UPDATE product_variants
SET sku = CONCAT('NIKE-AUTO-', id)
WHERE sku IS NULL OR TRIM(sku) = '';

ALTER TABLE product_variants
    ADD COLUMN version BIGINT NOT NULL DEFAULT 0,
    MODIFY COLUMN size VARCHAR(50) NOT NULL,
    MODIFY COLUMN sku VARCHAR(100) NOT NULL,
    MODIFY COLUMN stock INT NOT NULL DEFAULT 0,
    MODIFY COLUMN active BIT(1) NOT NULL DEFAULT b'1',
    ADD CONSTRAINT uk_product_variants_sku UNIQUE (sku),
    ADD CONSTRAINT chk_product_variants_stock_nonneg CHECK (stock >= 0);

-- 4. Module 4: Category uniqueness
ALTER TABLE category
    ADD CONSTRAINT uk_category_name UNIQUE (name);

-- 5. Module 5: Coupon defaults, check constraint & redemption audit table
UPDATE coupons SET usage_count = 0 WHERE usage_count IS NULL;
UPDATE coupons SET minimum_order_amount = 0.00 WHERE minimum_order_amount IS NULL;
UPDATE coupons SET active = b'1' WHERE active IS NULL;

ALTER TABLE coupons
    ADD COLUMN version BIGINT NOT NULL DEFAULT 0,
    MODIFY COLUMN usage_count INT NOT NULL DEFAULT 0,
    MODIFY COLUMN minimum_order_amount DECIMAL(15, 2) NOT NULL DEFAULT 0.00,
    MODIFY COLUMN active BIT(1) NOT NULL DEFAULT b'1',
    ADD CONSTRAINT chk_coupons_usage_limit CHECK (usage_limit IS NULL OR usage_count <= usage_limit);

CREATE TABLE coupon_usage (
    id BIGINT NOT NULL AUTO_INCREMENT,
    coupon_id BIGINT NOT NULL,
    user_id BIGINT NOT NULL,
    order_id BIGINT NOT NULL,
    discount_amount DECIMAL(15, 2) NOT NULL,
    redeemed_at DATETIME(6) NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_coupon_usage_coupon_order (coupon_id, order_id),
    KEY idx_coupon_usage_coupon_user (coupon_id, user_id),
    CONSTRAINT fk_coupon_usage_coupon FOREIGN KEY (coupon_id) REFERENCES coupons (id) ON DELETE RESTRICT,
    CONSTRAINT fk_coupon_usage_user FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE RESTRICT,
    CONSTRAINT fk_coupon_usage_order FOREIGN KEY (order_id) REFERENCES orders (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 6. Module 6: Users defaults & indexes
UPDATE users SET locked = b'0' WHERE locked IS NULL;
UPDATE users SET enabled = b'1' WHERE enabled IS NULL;

ALTER TABLE users
    MODIFY COLUMN locked BIT(1) NOT NULL DEFAULT b'0',
    MODIFY COLUMN enabled BIT(1) NOT NULL DEFAULT b'1';

CREATE INDEX idx_users_role_created ON users (role, create_date DESC);
CREATE INDEX idx_users_locked_enabled ON users (locked, enabled);
```

*(Pre-flight caveat for V11 execution: Before running `V11` against any non-empty dev/staging database, execute read-only pre-flight checks for: (1) duplicate `category.name`; (2) duplicate `product_variants.sku` (`SELECT sku, COUNT(*) FROM product_variants GROUP BY sku HAVING COUNT(*) > 1`); (3) duplicate blank/null `(color_id, size)` rows (`SELECT color_id, COUNT(*) FROM product_variants WHERE size IS NULL OR TRIM(size) = '' GROUP BY color_id HAVING COUNT(*) > 1` or existing `'ONE_SIZE'` collisions against `V1:119` `uk_product_variants_color_size`); and (4) coupons violating `usage_count > usage_limit` (`SELECT id, code, usage_count, usage_limit FROM coupons WHERE usage_limit IS NOT NULL AND usage_count > usage_limit`) before applying `chk_coupons_usage_limit`.)*

---

## 4. Part III — Functional Modules & Gap Fixes (Modules 1–6)

---

### 4.1 Module 1 — Command Center Dashboard

#### (a) Verified As-Is vs. `[ABSENT / PLANNED]` Gap Table
| Aspect | As-Is (Verified) | `[ABSENT / PLANNED]` Gap |
|---|---|---|
| **Route & View** | `GET /admin` (`AdminPageController.java:11`) -> `administrator/dashboard.jsp` (`data-page="dashboard"`) | Upgrade `dashboard.jsp` layout to 4 Double-Bezel KPIs + Chart.js container + Pipeline + Top 5 + Low-Stock panel |
| **API Endpoint** | `GET /admin/api/page-data/dashboard` (`AdminPageDataController.java:36-39`) -> `AdminDashboardResponse` (5 flat fields) | **`[ABSENT / PLANNED]`** `GET /admin/api/dashboard?range=7d\|30d\|90d\|12m&lowStockThreshold=10` (`AdminDashboardController`) |
| **Revenue Query** | `OrderRepository.sumTotalRevenue()` (`OrderRepository.java:19-20`) sums **all** rows regardless of `orderStatus` | Fix query to include **only** recognized statuses: `PAID`, `PROCESSING`, `SHIPPING`, `DELIVERED` + add prior-period delta % |
| **Time-Series Chart** | No Chart.js library loaded; no daily/monthly aggregation query | **`[ABSENT / PLANNED]`** Vendor `static/js/vendor/chart.umd.min.js` + `revenueSeries[]` aggregation grouped by date/month |
| **Pipeline & Top 5** | No fulfillment breakdown by `OrderStatus`; no Top 5 products query | **`[ABSENT / PLANNED]`** `pipelineCounts` (`GROUP BY o.orderStatus`) + `topProducts[]` JPQL projection over `OrderItem` |
| **Low-Stock Alert** | `ProductRepository.countLowStockProducts(10)` (`:58-66`) only returns `COUNT(DISTINCT p.id)` and excludes `stock = 0` (`WHERE v.stock > 0`) | **`[ABSENT / PLANNED]`** Variant-level `lowStockAlerts[]` including `stock = 0` (`OUT_OF_STOCK`) & `1..threshold`, filtering `v.active = true AND p.productStatus <> DISCONTINUED` |

#### (b) Exact Backend REST API Contract
- **Endpoint**: `GET /admin/api/dashboard` **`[ABSENT / PLANNED]`** (`@PreAuthorize("hasRole('ADMIN')")`)
- **Query Parameters**:
  - `range`: `7d` | `30d` (default) | `90d` | `12m`
  - `lowStockThreshold`: integer `1..100` (default `10`)
- **Response (`200 OK`, `AdminDashboardV2Response`)**:
```json
{
  "range": "30d",
  "recognizedStatuses": ["PAID", "PROCESSING", "SHIPPING", "DELIVERED"],
  "kpis": {
    "recognizedRevenue": 482900000.00,
    "revenueDeltaPct": 14.2,
    "recognizedOrderCount": 148,
    "orderCountDeltaPct": 8.8,
    "activeProductCount": 64,
    "totalCategoryCount": 9,
    "lowStockVariantCount": 17,
    "outOfStockVariantCount": 4
  },
  "revenueSeries": [
    { "bucket": "2026-11-01", "label": "01/11", "revenue": 18400000.00, "orderCount": 6 },
    { "bucket": "2026-11-02", "label": "02/11", "revenue": 22150000.00, "orderCount": 7 }
  ],
  "pipeline": {
    "PENDING_PAYMENT": 5,
    "PAID": 2,
    "PAYMENT_FAILED": 3,
    "PROCESSING": 14,
    "SHIPPING": 19,
    "DELIVERED": 113,
    "CANCELLED": 9
  },
  "topProducts": [
    {
      "productId": 12,
      "productName": "Nike Air Max Dn8",
      "categoryName": "Lifestyle",
      "imageUrl": "https://res.cloudinary.com/demo/image/upload/dn8.webp",
      "unitsSold": 46,
      "revenue": 165600000.00
    }
  ],
  "lowStockAlerts": [
    {
      "productId": 18,
      "variantId": 204,
      "productName": "Nike Pegasus Plus",
      "colorName": "Obsidian / Volt",
      "size": "42",
      "sku": "PEG-PLUS-OBS-42",
      "stock": 0,
      "severity": "OUT_OF_STOCK"
    }
  ]
}
```

#### (c) Repository Query & Aggregation Design
- **Recognized-Status Constant**: `Set<OrderStatus> REVENUE_STATUSES = Set.of(OrderStatus.PAID, OrderStatus.PROCESSING, OrderStatus.SHIPPING, OrderStatus.DELIVERED);`
  *(Note: In current `CheckoutService.java:309-310`, COD orders initialize directly to `PROCESSING`; in `VNPayPaymentService.java:282`, successful VNPay orders move from `PENDING_PAYMENT` to `PROCESSING`. Including `PAID` preserves future gateway states without excluding current orders.)*
- **KPI & Delta Query**: Execute two single-pass aggregate queries (`[currentStart, now)` and `[prevStart, currentStart)`) backed by `idx_orders_status_create_date (order_status, create_date DESC)`. Delta calculation: if `prev == 0`, return `null` (displayed as `"New"` in UI rather than `Infinity%`).
- **Time-Series Gap-Filling**: MySQL `DATE(create_date)` (for `7d`/`30d`/`90d`) or `DATE_FORMAT(create_date, '%Y-%m')` (for `12m`) returns sparse rows only on days with orders. `AdminDashboardService` **must** zero-fill missing calendar buckets in Java so Chart.js always plots a continuous horizontal axis.
- **Top 5 Products Query**:
```java
@Query("""
    SELECT oi.productId, MAX(oi.productName), SUM(oi.quantity), SUM(oi.lineTotal)
    FROM OrderItem oi
    JOIN oi.order o
    WHERE o.orderStatus IN :statuses
      AND o.createDate >= :since
    GROUP BY oi.productId
    ORDER BY SUM(oi.quantity) DESC, SUM(oi.lineTotal) DESC
""")
List<Object[]> findTopSellingProducts(@Param("statuses") Set<OrderStatus> statuses,
                                      @Param("since") LocalDateTime since,
                                      Pageable pageable);
```
- **Low-Stock Variant Query**: Query `ProductVariant v JOIN v.color c JOIN c.product p` where `v.active = true AND p.productStatus <> ProductStatus.DISCONTINUED AND v.stock <= :threshold`, ordered by `v.stock ASC, p.id ASC`, capped at `PageRequest.of(0, 12)`.

#### (d) JSP / JS / CSS UI Specification
- **4 Double-Bezel KPI Cards (`.av2-stat-grid`)**: Each wrapped in `.av2-bezel > .av2-bezel-core.av2-kpi`, displaying `Clash Display` tabular numerals (`recognizedRevenue`, `recognizedOrderCount`, `activeProductCount`, `lowStockVariantCount`) + monochromatic delta pill.
- **Chart.js Revenue Area Chart (`#revenueChartCanvas`)**:
  - Vendored `static/js/vendor/chart.umd.min.js` **`[ABSENT / PLANNED]`** (no external CDN dependency).
  - Range segmented control (`7D` | `30D` | `90D` | `12M`) triggers `GET /admin/api/dashboard?range=...`.
  - **In-Flight Request Cancellation & Canvas Lifecycle Rule**: Maintain `let activeDashboardController = null;` and `let revenueChartInstance = null;` inside `dashboard.js`. Before dispatching `AdminApi.get(..., { signal: activeDashboardController.signal })`, abort any prior controller (`if (activeDashboardController) activeDashboardController.abort(); activeDashboardController = new AbortController();`) and silently ignore `err.name === "AbortError"` so rapid `7D -> 30D -> 7D` clicks never render stale out-of-order responses. Always invoke `if (revenueChartInstance) { revenueChartInstance.destroy(); revenueChartInstance = null; }` before instantiating `new Chart(ctx, ...)` so switching ranges never leaks memory or overlays ghost tooltips on hover.
  - Visual styling: `1.5px` `#0f1012` stroke, vertical linear gradient fill (`rgba(15, 16, 18, 0.14)` -> `rgba(15, 16, 18, 0.0)`), dashed `rgba(15, 17, 21, 0.06)` Y-axis gridlines, `Geist Mono` tick labels.
- **Live Fulfillment Pipeline Strip**: 7 interactive status counters (`PENDING_PAYMENT`, `PAID`, `PROCESSING`, `SHIPPING`, `DELIVERED`, `PAYMENT_FAILED`, `CANCELLED`); clicking any status navigates to `${env}/admin/order/list?status=<ENUM>`.
- **Top 5 Products & Low-Stock Alert Bento**: `span-6` + `span-6` Double-Bezel cards; each low-stock row includes a deep-link `"Restock →"` action to `${env}/admin/product/list?openStockProductId=<productId>`.
- **Loading & XSS**: Render `.av2-skeleton--kpi` and `.av2-skeleton--chart` placeholders on boot; escape all product/category strings via `AdminApi.escapeHtml()`.

---

### 4.2 Module 2 — Fulfillment Pipeline / Order Management

#### (a) Verified As-Is vs. `[ABSENT / PLANNED]` Gap Table
| Aspect | As-Is (Verified) | `[ABSENT / PLANNED]` Gap |
|---|---|---|
| **Route & View** | `GET /admin/order/list` (`AdminPageController.java:47`) -> `administrator/order/list.jsp` | Replace sticky `.order-detail` aside and static `"Operator notes"` (`order/list.jsp:78-86`) with 540px Slide-over Drawer + `@media print` A4 invoice mount |
| **Order List API** | `GET /admin/api/page-data/orders` (`AdminPageDataController.java:31`) capped at 200 rows, N+1 on `user`/`items`, returns Vietnamese `statusLabel` only | **`[ABSENT / PLANNED]`** `GET /admin/api/orders?page=&size=&status=&paymentMethod=&shippingMethod=&from=&to=&q=` (`AdminOrderListPageResponse`) returning raw enum codes + labels + `statusCounts` |
| **Order Detail API** | None | **`[ABSENT / PLANNED]`** `GET /admin/api/orders/{id}` returning items, shipping address, pricing breakdown, `PaymentTransaction` audit list, and `allowedNextStatuses` |
| **Status Transition API** | None; `Order` (`Order.java:24`) lacks `@Version` and central state machine | **`[ABSENT / PLANNED]`** `PUT /admin/api/orders/{id}/status` with strict transition matrix + `V11` `@Version` + deterministic pessimistic variant stock restoration |
| **Print Invoice** | Zero `@media print` CSS in `static/css/admin/**` (only customer PLP defines one at `static/css/customer/product-list/product-list-responsive.css:1101`) | **`[ABSENT / PLANNED]`** `css/admin/v2/print.css` + `#invoicePrintMount` mounted directly on `<body>` and rendered cleanly from `GET /admin/api/orders/{id}` |

#### (b) Exact Backend REST API Contracts **`[ABSENT / PLANNED]`**
1. **`GET /admin/api/orders`**
   - **Query Params**: `page` (default `0`), `size` (`1..100`, default `20`), `status` (optional `OrderStatus`), `paymentMethod` (optional `PaymentMethod`), `shippingMethod` (optional `ShippingMethod`), `from` (ISO date `YYYY-MM-DD`), `to` (ISO date `YYYY-MM-DD`), `q` (matches order ID, recipient name, phone, customer email/username).
   - **Response (`200 OK`)**: Dedicated wrapper record `AdminOrderListPageResponse(List<AdminOrderSummaryResponse> content, int page, int size, long totalElements, int totalPages, Map<OrderStatus, Long> statusCounts)` (avoiding raw Jackson serialization of Spring `Page`, which omits top-level `statusCounts` and nests pagination fields). Each item carries `orderStatus` (enum), `statusLabel`, `paymentMethod` (enum), `paymentStatus`, `shippingMethod` (enum), `total`, `itemCount`, `createdAt`.
2. **`GET /admin/api/orders/{orderId}`**
   - **Response (`200 OK`, `AdminOrderDetailResponse`)**:
```json
{
  "id": 1042,
  "version": 3,
  "orderStatus": "PROCESSING",
  "statusLabel": "Đang xử lý",
  "allowedNextStatuses": ["SHIPPING", "CANCELLED"],
  "createdAt": "2026-11-26T09:15:22",
  "statusUpdatedAt": "2026-11-26T09:16:05",
  "trackingNumber": null,
  "carrier": null,
  "cancelReason": null,
  "adminNote": "Ưu tiên giao nội thành",
  "customer": {
    "id": 45,
    "username": "minh.runner",
    "email": "minh@example.com"
  },
  "shipping": {
    "recipientName": "Nguyễn Văn Minh",
    "phone": "0901234567",
    "line1": "120 Lê Lợi",
    "line2": "Phường Bến Nghé",
    "city": "Quận 1",
    "province": "TP. Hồ Chí Minh",
    "postalCode": "700000",
    "country": "Vietnam",
    "shippingMethod": "EXPRESS",
    "shippingMethodLabel": "Giao hỏa tốc"
  },
  "pricing": {
    "subtotal": 4200000.00,
    "shippingCost": 50000.00,
    "discount": 420000.00,
    "couponCode": "NIKE10",
    "total": 3830000.00
  },
  "items": [
    {
      "id": 2201,
      "productId": 12,
      "variantId": 88,
      "sku": "DN8-BLK-42",
      "productName": "Nike Air Max Dn8",
      "size": "42",
      "color": "Black / Anthracite",
      "unitPrice": 4200000.00,
      "quantity": 1,
      "lineTotal": 4200000.00
    }
  ],
  "payment": {
    "paymentMethod": "VNPAY",
    "transactions": [
      {
        "txnRef": "VNP10421732612522",
        "provider": "VNPAY",
        "status": "SUCCESS",
        "amount": 3830000.00,
        "bankCode": "NCB",
        "transactionNo": "14692011",
        "payDate": "2026-11-26T09:16:04",
        "failureReason": null
      }
    ]
  }
}
```
3. **`PUT /admin/api/orders/{orderId}/status`**
   - **Request Body (`UpdateOrderStatusRequest`)**:
```json
{
  "targetStatus": "SHIPPING",
  "expectedVersion": 3,
  "trackingNumber": "GHN-884920192",
  "carrier": "GiaoHangNhanh",
  "cancelReason": null,
  "adminNote": "Đã bàn giao bưu cục Q1"
}
```
   - **Bean Validation**: `@NotNull OrderStatus targetStatus`, `@NotNull Long expectedVersion`, `@Size(max=100) trackingNumber`, `@Size(max=60) carrier`, `@Size(max=500) cancelReason`, `@Size(max=500) adminNote`. Business rule: if `targetStatus == CANCELLED`, `cancelReason` MUST be non-blank (`400 Bad Request`).
   - **Response Codes**: `200 OK` (returns updated `AdminOrderDetailResponse`), `400 Bad Request` (missing `cancelReason` / invalid payload), `404 Not Found` (`OrderNotFoundException`), `409 Conflict` (`InvalidOrderStateException` for illegal state transition or stale `expectedVersion` optimistic lock failure).

#### (c) State Machine, VNPay/COD Stock Side-Effects & Deadlock-Free Locking
1. **7-State Transition Matrix (`OrderStatus.java:3-11`)**:
   - `PENDING_PAYMENT` (`VNPAY` initial state per `CheckoutService.java:312`):
     - Allowed manual admin targets: **`{CANCELLED}` only** (unless a future manual-reconcile override explicitly verifies `PaymentTransaction.status == SUCCESS`). **Manual transition `PENDING_PAYMENT -> PAID` or `PROCESSING` for `VNPAY` is blocked** because `VNPayPaymentService.finalizeSuccessfulPaymentOrder()` (`:279-283`) handles stock deduction + cart clearing atomically upon cryptographic IPN/return verification. Allowing manual override would risk double-deduction or fulfilling unpaid orders.
   - `PAYMENT_FAILED` -> `{CANCELLED}` (terminal/cleanup only; stock was never deducted).
   - `PAID` -> `{PROCESSING, CANCELLED}`.
   - `PROCESSING` -> `{SHIPPING, CANCELLED}`.
   - `SHIPPING` -> `{DELIVERED, CANCELLED}`.
   - `DELIVERED`, `CANCELLED` -> `{}` (strictly terminal — throws `InvalidOrderStateException` `409 Conflict`).
2. **Stock Restoration Rules on `CANCELLED`**:
   - **Stock WAS deducted** (`Order` is in `{PAID, PROCESSING, SHIPPING}`, OR `paymentMethod == COD`): On transition to `CANCELLED`, sort `order.getItems()` by `variantId ASC`, acquire `ProductVariantRepository.findByIdForUpdate(variantId)` for each item (`variantId != null`), and increment `variant.setStock(variant.getStock() + item.getQuantity())`.
   - **Stock WAS NOT deducted** (`paymentMethod == VNPAY` AND `fromStatus` is `PENDING_PAYMENT` or `PAYMENT_FAILED`): **Do NOT restore stock**, avoiding phantom inventory inflation.
3. **Concurrency Lock Ordering**:
   - In `AdminOrderService`: acquire pessimistic write lock on `Order` (`orderRepository.findByIdForUpdate(orderId)` **`[ABSENT / PLANNED]`**) first, verify `order.getVersion().equals(request.expectedVersion())` and `orderStatus` transition legality, then lock `ProductVariant` rows strictly in ascending `variantId` order.
   - In `CheckoutService`: sort `cartItems` by `variant.getId() ASC` in `loadCartItems()` / **before** `buildOrderItemSnapshots()` (`CheckoutService.java:165-181`, because `buildOrderItemSnapshots()` already acquires `productVariantRepository.findByIdForUpdate(variantId)` at `:181` prior to `deductStock()` at `:351-372`), and keep `deductStock()` (`:351-354`) sorted by `variantId ASC` to eliminate AB-BA deadlocks between concurrent multi-item checkouts and admin cancellations.
   - In `VNPayPaymentService` (`:137, 199`): immediately after acquiring `paymentTransactionRepository.findByTxnRefForUpdate(txnRef)`, explicitly acquire `orderRepository.findByIdForUpdate(txn.getOrder().getId())` before mutating order state or calling `deductStock()` (`:326-329`, sorted by `variantId ASC`), guaranteeing a uniform lock hierarchy (`PaymentTransaction` -> `Order` -> `ProductVariant` ascending ID) across VNPay IPN/Return and `AdminOrderService`.

#### (d) JSP / JS / CSS UI Specification
- **Faceted Filter Deck**: Search input (`#orderSearch`), Status pills (`All`, `PENDING_PAYMENT`, `PROCESSING`, `SHIPPING`, `DELIVERED`, `CANCELLED`, `PAYMENT_FAILED`), Payment Method select (`ALL`, `COD`, `VNPAY`), Date Range (`from`, `to`), and `"Clear filters"` reset button. All filter state mirrors URL query params (`URLSearchParams`) so Dashboard deep-links (`?status=PROCESSING`) land directly on filtered queues.
- **Dense Hairline Table (`.av2-table-surface`)**: Columns: `#ID`, `Timestamp`, `Customer`, `Items`, `Payment`, `Shipping`, `Total`, `Status`, `Action` (`Inspect →`).
- **540px Slide-over Sheet Drawer (`admin-drawer.js`)**:
  - Opens on row click / `"Inspect"` via `GET /admin/api/orders/{id}` with `.av2-skeleton--drawer-line` placeholders during fetch.
  - Displays: Status Timeline badge, Next-State Action Form (populated strictly from `allowedNextStatuses[]`, showing conditional `trackingNumber` + `carrier` inputs when `SHIPPING` is chosen, and mandatory `cancelReason` textarea when `CANCELLED` is chosen), Line Items table, Customer & Shipping Snapshot, Pricing Breakdown (including `couponCode` + `discount`), Payment Transaction log (`txnRef`, `bankCode`, `transactionNo`), and `"Print Invoice"` button.
- **Print Invoice (`css/admin/v2/print.css` `[ABSENT / PLANNED]`)**:
  - Clicking `"Print Invoice"` mounts/populates `#invoicePrintMount` **directly as a child of `<body>`** (never inside `.admin-shell` or `.content-wrap`, and hidden on screen via `display: none`) using `escapeHtml()` and triggers `window.print()`.
  - Inside `@media print` (full CSS defined in `§2.6.5`): `@page { size: A4 portrait; margin: 14mm; }`; resets `html, body { overflow: visible !important; height: auto !important; background: #ffffff !important; }` (overriding `AdminDrawer`'s `body.style.overflow = "hidden"` when printing from the open order drawer); hides `.admin-shell, .promo-strip, .av2-drawer, .av2-drawer-backdrop, .av2-toast-region { display: none !important; }`; and sets `#invoicePrintMount { display: block !important; position: static !important; width: 100% !important; color: #000; background: #fff; }` with crisp monochrome invoice header, SKU line table, and totals.

---

### 4.3 Module 3 — Matrix Inventory & Product Catalog

#### (a) Verified As-Is vs. `[ABSENT / PLANNED]` Gap Table
| Aspect | As-Is (Verified) | `[ABSENT / PLANNED]` Gap |
|---|---|---|
| **Routes & Views** | `GET /admin/product/{list,add,edit/{productId}}` -> `administrator/product/{list,add,edit}.jsp` | Remove hardcoded `"124 SKUs"` / `"12 low stock"` pills (`product/list.jsp:45-46`); fix unstyled `.pagination` (stranded in unlinked `list-product.css:222-281`); replace sticky `.quick-view` aside with Matrix Stock Drawer; fix dead selectors in `product-form.js:36-47,149-158` |
| **Inventory List API** | `GET /admin/api/page-data/products` capped at 200, N+1 lazy loads, omits `productStatus` enum | **`[ABSENT / PLANNED]`** `GET /admin/api/products?page=&size=&categoryId=&status=&stockState=&q=` returning paginated `AdminProductListPageResponse` (with `productStatus` enum + `variantCount` + `lowStockVariantCount` + real `summary` counts) |
| **Product Form DTO** | `AdminProductFormResponse.AdminVariantFormItem` (`:38-44`) omits `variantId` | Add `Long variantId` + `Long version` to `AdminVariantFormItem` so Matrix Drawer & Edit form address variants and optimistic locking deterministically |
| **Quick Stock Matrix API** | Only full-product `PUT /admin/api/products/{productId}` (`MULTIPART_FORM_DATA_VALUE`) requiring all images/colors/variants; overwrites stock without locking (`AdminProductService.java:66-90`) | **`[ABSENT / PLANNED]`** `PATCH /admin/api/products/{productId}/variants/stock` using `findByIdForUpdate` sorted by `variantId ASC` + `@Version` |
| **Bulk Actions API** | None | **`[ABSENT / PLANNED]`** `PATCH /admin/api/products/bulk-status` (using `targetStatus: "DISCONTINUED"` for bulk archival) + single `DELETE /admin/api/products/{productId}?archive=true` |

#### (b) Exact Backend REST API Contracts **`[ABSENT / PLANNED]`**
1. **`GET /admin/api/products`**
   - **Query Params**: `page` (`0`), `size` (`20`), `categoryId` (optional), `status` (`ProductStatus`), `stockState` (`ALL` | `IN_STOCK` | `LOW_STOCK` | `OUT_OF_STOCK`), `q` (matches product name or SKU).
   - **Response (`200 OK`)**: Dedicated wrapper record `AdminProductListPageResponse(List<AdminProductInventoryItemV2Response> content, int page, int size, long totalElements, int totalPages, AdminProductSummaryStats summary)` where `summary` carries `{ totalProducts, totalSkus, lowStockSkus, outOfStockSkus }` (replacing hardcoded JSP pills `"124 SKUs"` / `"12 low stock"`!).
2. **`GET /admin/api/products/{productId}`** (existing `AdminProductController:30-33`)
   - **Non-Breaking DTO Upgrade**: Add `Long variantId` and `Long version` as the leading fields of `AdminVariantFormItem(Long variantId, Long version, String sku, String size, Integer stock, Boolean active)`.
3. **`PATCH /admin/api/products/{productId}/variants/stock`**
   - **Request Body (`BulkVariantStockUpdateRequest`)**:
```json
{
  "syncProductStatus": true,
  "updates": [
    { "variantId": 88, "expectedVersion": 2, "stock": 14, "active": true },
    { "variantId": 89, "expectedVersion": 0, "stock": 0, "active": true }
  ]
}
```
   - **Bean Validation**: `@NotEmpty @Size(max = 200) List<VariantStockPatchItem> updates`; each item requires `@NotNull Long variantId`, `@NotNull @Min(0) @Max(100000) Integer stock`, `@NotNull Boolean active`.
   - **Server Validation**: Every `variantId` MUST belong to `productId` (`v.getColor().getProduct().getId().equals(productId)`), otherwise throw `VariantNotFoundException` (`404`) or `IllegalArgumentException` (`400`) to prevent cross-product IDOR tampering.
   - **Response (`200 OK`)**: `{ "productId": 12, "productStatus": "ACTIVE", "totalStock": 42, "updatedVariants": [ ... ] }`.
4. **`PATCH /admin/api/products/bulk-status`**
   - **Request Body**: `{ "productIds": [12, 18, 21], "targetStatus": "DISCONTINUED" }` (`@NotEmpty @Size(max = 100) List<Long> productIds`, `@NotNull ProductStatus targetStatus`).
   - **Response (`200 OK`)**: `{ "updatedCount": 3, "targetStatus": "DISCONTINUED" }`.
5. **Product Delete / Archive (`DELETE /admin/api/products/{productId}` & `V10` `product_style_posts` Fix)**:
   - Currently `AdminProductService.deleteProduct()` (`:98-102`) deletes `CartItem` rows and attempts `productRepository.delete(product)`. If `product_style_posts` (`V10:14`, `RESTRICT` FK) or `order_items` references `productId`, hard deletion either fails with `DataIntegrityViolationException` or orphans historical order item references.
   - **Target Behavior**: If any `OrderItem` or `ProductStylePost` references `productId`, reject hard delete with `409 Conflict` (`PRODUCT_HAS_HISTORY`, recommending `DISCONTINUED` bulk status transition) **or** support `?archive=true` to mark `DISCONTINUED` + deactivate all variants.

#### (c) Locking & Product Status Auto-Sync Design
- Sort `updates` by `variantId ASC`, acquire `ProductVariantRepository.findByIdForUpdate(variantId)` for each row, verify `expectedVersion` (if provided) to prevent silent overwrites of concurrent checkouts, set `stock` and `active`.
- When `syncProductStatus == true` and current `product.getProductStatus()` is **not** `DRAFT` or `DISCONTINUED`:
  - Sum total active variant stock (`sumActiveStock`).
  - If `sumActiveStock == 0` -> `ProductStatus.OUT_OF_STOCK`.
  - Else if any active variant has `stock <= 10` (or `sumActiveStock <= 10`) -> `ProductStatus.FEW_LEFT`.
  - Else -> `ProductStatus.ACTIVE`.

#### (d) JSP / JS / CSS UI Specification
- **Live Inventory Header Pills**: Bind `#kpiTotalSkus` and `#kpiLowStockSkus` dynamically from `GET /admin/api/products` `summary` object.
- **Filter Toolbar**: Search input (`name` or `SKU`), Category chips, Product Status dropdown (`ACTIVE`, `DRAFT`, `FEW_LEFT`, `OUT_OF_STOCK`, `DISCONTINUED`), Stock State filter (`ALL`, `LOW_STOCK`, `OUT_OF_STOCK`).
- **Bulk Action Floating Bar**: Appears cleanly via `transform: translate3d(0, 0, 0)` when 1+ row checkboxes are selected (`N selected`), offering `"Set Active"`, `"Set Draft"`, `"Discontinue"`, and `"Clear"`.
- **Size × Color Matrix Stock Drawer (540px)**:
  - Triggered from any product row's `"Stock Matrix"` button -> calls `GET /admin/api/products/{id}` -> renders a visual Color-tabbed / grouped **Size × Color grid** (`<input type="number" min="0" data-variant-id="...">` + active toggle switch per cell, color-coded hairline for `stock === 0` crimson and `1..10` amber).
  - `"Save Matrix"` dispatches `PATCH /admin/api/products/{id}/variants/stock` via `AdminToast.promise(...)`, refreshing only the updated row and summary pills.
- **Form Cleanup (`product/add.jsp`, `product/edit.jsp`, `product-form.js`)**: Remove dead DOM references (`#launchChecklist`, `#stepMeter`, `#previewProductName`) or implement the actual live launch-readiness panel in JSP; replace all `window.alert()` calls with `AdminToast` + inline field error rendering.

---

### 4.4 Module 4 — Category & Taxonomy

#### (a) Verified As-Is vs. `[ABSENT / PLANNED]` Gap Table
| Aspect | As-Is (Verified) | `[ABSENT / PLANNED]` Gap |
|---|---|---|
| **Page Routes** | `GET /admin/category/{list,add,edit}` (`AdminPageController.java:32-45`) — `categoryEdit()` lacks `{categoryId}` path param | **`[ABSENT / PLANNED]`** `GET /admin/category/edit/{categoryId}` setting `model.addAttribute("categoryId", categoryId)` |
| **JSP Views** | `category/list.jsp` has no Edit/Delete column; `category/edit.jsp` (`:14-48`) is static hardcoded `"Running"` HTML with unwired `"Update category"` button; `category/add.jsp` displays unpersisted fields (`#catSlug`, `#catDesc`, `#catStatus`, `#catBadge`) | Wire `category/edit.jsp` (`data-category-id="${categoryId}"`) to `GET/PUT/DELETE /admin/api/categories/{id}`; remove unpersisted mock inputs on `add.jsp` & `edit.jsp` (schema has only `id, name, create_date, update_date`) |
| **REST APIs** | `AdminCategoryController.java:14-25` implements **only** `POST /admin/api/categories`; `AdminPageDataController:26` exposes read-only list (`category.getProducts().size()` N+1) | **`[ABSENT / PLANNED]`** `GET /admin/api/categories`, `GET /admin/api/categories/{id}`, `PUT /admin/api/categories/{id}`, `DELETE /admin/api/categories/{id}` |
| **DB Schema** | `category` (`V1:49-55`) has no `UNIQUE(name)`; `products.category_id` (`V1:64,71-72`) is `NOT NULL` with `RESTRICT` FK | `V11` adds `uk_category_name UNIQUE (name)`; `DELETE` enforces `409 Conflict` or atomic `?reassignToCategoryId=` migration |

#### (b) Exact Backend REST API Contracts **`[ABSENT / PLANNED]`**
1. **`GET /admin/api/categories`**
   - Returns `List<AdminCategoryListItemResponse>` computed via a single JPQL `LEFT JOIN` aggregate (`SELECT c.id, c.name, COUNT(p.id) FROM Category c LEFT JOIN c.products p GROUP BY c.id, c.name ORDER BY c.name ASC`) — eliminating the N+1 `category.getProducts().size()` load in `AdminPageDataService.java:123`.
2. **`GET /admin/api/categories/{categoryId}`**
   - **Response (`200 OK`)**: `{ "id": 3, "name": "Running", "productCount": 14, "redirectUrl": "/admin/category/list" }`, or `404 Not Found` (`CategoryNotFoundException`).
3. **`PUT /admin/api/categories/{categoryId}`**
   - **Request Body**: `{ "name": "Trail Running" }` (`@NotBlank @Size(min = 2, max = 120)`).
   - **Validation**: Normalize whitespace via `AdminCategoryService.normalizeName()` (`:32-42`); check `categoryRepository.existsByNameIgnoreCaseAndIdNot(normalizedName, categoryId)` -> throw `IllegalArgumentException` (`400`) or `DataIntegrityViolationException` (`409` on concurrent race against `uk_category_name`).
   - **Response (`200 OK`)**: `AdminCategoryResponse(id, name, "/admin/category/list")`.
4. **`DELETE /admin/api/categories/{categoryId}?reassignToCategoryId={optionalTargetId}`**
   - **Guard Logic**:
     - If `categoryId` does not exist -> `404 CategoryNotFoundException`.
     - Count `products` referencing `categoryId` (`productRepository.countByCategoryId(categoryId)`).
     - If `productCount > 0` and `reassignToCategoryId == null` -> return `409 Conflict` (`code: "CATEGORY_IN_USE"`, `message: "Category has 14 linked products. Reassign them before deleting."`).
     - If `reassignToCategoryId != null`: verify `reassignToCategoryId != categoryId` (`400` if equal) and target exists (`404` if missing); execute atomic `@Modifying` `UPDATE Product p SET p.category = :target WHERE p.category.id = :sourceId` inside `@Transactional`, then delete `categoryId` -> `204 No Content`.

#### (c) JSP / JS / CSS UI Specification
- **Category Table (`category/list.jsp`)**: Add `Actions` column with `"Edit"` (`href="${env}/admin/category/edit/${id}"` or opens Quick Edit Drawer) and `"Delete"` button.
- **Guarded Delete 540px Drawer**: When `"Delete"` is clicked for a category with `productCount > 0`, open `AdminDrawer` showing the exact impacted product count and a `<select>` dropdown (`reassignToCategoryId`) populated with other categories, requiring explicit target selection before enabling `"Reassign & Delete"` (`DELETE /admin/api/categories/{id}?reassignToCategoryId=...`).
- **`category/edit.jsp`**: Replace static `"Running"` value (`category/edit.jsp:42`) with skeleton loader -> hydrate from `GET /admin/api/categories/{categoryId}` -> bind `"Update category"` button to `PUT /admin/api/categories/{categoryId}` with `AdminToast.promise(...)`.

---

### 4.5 Module 5 — Promotions & Voucher Engine

#### (a) Verified As-Is vs. `[ABSENT / PLANNED]` Gap Table
| Aspect | As-Is (Verified) | `[ABSENT / PLANNED]` Gap |
|---|---|---|
| **Routes & Views** | Completely absent in `AdminPageController.java` and `sidebar.jsp` | **`[ABSENT / PLANNED]`** `GET /admin/coupons` -> `administrator/coupon/list.jsp` (`data-page="coupons"`) + Sidebar `06 Promotions` |
| **Security & Endpoints** | `CouponController.java:30-35` exposes `POST /api/coupons/admin/create` callable by **any `ROLE_USER`** (`SecurityConfig.java:87`); zero `GET`/`PUT`/`PATCH`/`DELETE` endpoints | **`[ABSENT / PLANNED]`** `AdminCouponController` under `/admin/api/coupons/**` (`@PreAuthorize("hasRole('ADMIN')")`); lock/remove `/api/coupons/admin/create` |
| **Validation & DTO** | `CouponCreateRequest.java:8-19` has **zero** `@NotBlank`/`@NotNull`/`@Positive` annotations, includes unused `Long id`, and **omits `usageLimit`** | **`[ABSENT / PLANNED]`** `AdminCouponUpsertRequest` with full Jakarta Bean Validation, `usageLimit`, cross-field date/percentage rules |
| **Service Bugs & Checkout Coupling** | `CouponService.java:47,56,60` throws `NPE` on nullable `active`/`usageCount`/`minimumOrderAmount`; `markCouponAsUsed()` (`:91-96`) has 0 callers & lost-update race; `CheckoutService.java:62` hardcodes `discount = BigDecimal.ZERO` | Fix `CouponService` null safety; add atomic conditional `UPDATE` + `coupon_usage` insert inside `CheckoutService` / `VNPayPaymentService` |
| **Flyway Schema** | `V9__create_coupons_table.sql` has nullable `usage_count`/`active`, no `CHECK (usage_count <= usage_limit)`, no `coupon_usage` table, no `orders.coupon_id`/`coupon_code` | `V11` enforces `NOT NULL DEFAULT`, `CHECK`, `@Version`, `orders.coupon_id`/`coupon_code`, and `coupon_usage` table |

#### (b) Exact Backend REST API Contracts **`[ABSENT / PLANNED]`**
1. **`GET /admin/api/coupons?page=0&size=20&status=ALL|ACTIVE|SCHEDULED|EXPIRED|INACTIVE&q=`**
   - Returns wrapper record `AdminCouponListPageResponse(List<AdminCouponResponse> content, int page, int size, long totalElements, int totalPages, AdminCouponSummaryStats summary)` where `summary` carries `{ activeCount, scheduledCount, totalRedemptions }`.
   - Computed server-side `lifecycleState`: `INACTIVE` (`!active`), `SCHEDULED` (`now < startDate`), `EXPIRED` (`now > endDate` or `usageLimit != null && usageCount >= usageLimit`), or `ACTIVE`.
2. **`GET /admin/api/coupons/{id}`**
   - Returns coupon fields + `recentUsages[]` (last 10 rows from `coupon_usage` joined with `users` & `orders`).
3. **`POST /admin/api/coupons`** & **`PUT /admin/api/coupons/{id}`**
   - **Request Body (`AdminCouponUpsertRequest`)**:
```json
{
  "code": "NIKE20FALL",
  "description": "20% off running footwear orders over 1,500,000đ",
  "discountType": "PERCENTAGE",
  "discountValue": 20.00,
  "minimumOrderAmount": 1500000.00,
  "maximumDiscount": 500000.00,
  "startDate": "2026-11-27T00:00:00",
  "endDate": "2026-12-31T23:59:59",
  "usageLimit": 500,
  "active": true,
  "expectedVersion": 0
}
```
   - **Validation Rules**:
     - `code`: `@NotBlank @Size(min = 3, max = 50) @Pattern(regexp = "^[A-Za-z0-9_-]+$")`; normalized in service via `trim().toUpperCase(Locale.ROOT)`.
     - `discountType`: `@NotNull DiscountType` (`PERCENTAGE` | `FIXED_AMOUNT`).
     - `discountValue`: `@NotNull @DecimalMin("0.01")`; if `PERCENTAGE`, MUST satisfy `<= 100.00` (`400 Bad Request`).
     - `minimumOrderAmount`: `@DecimalMin("0.00")` (normalized to `0.00` when null).
     - `maximumDiscount`: nullable; if provided, `@DecimalMin("0.01")`.
     - `startDate` / `endDate`: `@NotNull`; `endDate.isAfter(startDate)` required (`400 Bad Request`).
     - `usageLimit`: nullable (unlimited) or `@Min(1)`; on `PUT`, if `usageLimit != null && usageLimit < coupon.getUsageCount()`, reject with `409 Conflict`.
   - **Responses**: `201 Created` (`POST`), `200 OK` (`PUT`), `400 Bad Request`, `409 Conflict` (`DUPLICATE_COUPON_CODE` or `CONCURRENT_MODIFICATION`).
4. **`PATCH /admin/api/coupons/{id}/status`**
   - **Request Body**: `{ "active": false, "expectedVersion": 1 }` -> `200 OK`.
5. **`DELETE /admin/api/coupons/{id}`**
   - **Soft-Deactivate Guard**: If `coupon.getUsageCount() > 0` or `orderRepository.existsByCouponId(id)`, reject hard delete with `409 Conflict` (`COUPON_HAS_REDEMPTIONS`, recommending `PATCH .../status` `active=false`), unless `?forceDeactivate=true` soft-deactivates it (`active = false`) and returns `200 OK`. Hard `DELETE` (`204 No Content`) is permitted only for never-used coupons (`usageCount == 0` and unreferenced by `orders`).

#### (c) Atomic Redemption & `CheckoutService` Integration Design
- **Fixing `CouponRepository`**: Replace `Object findByCode(String)` (`CouponRepository.java:16`) and add atomic conditional reservation + release queries (**without `clearAutomatically = true`** — using `flushAutomatically = true` only, and calling `saveAndFlush` beforehand when needed, so JPA dirty-checked `Order` / `PaymentTransaction` entities in `VNPayPaymentService.handleReturn()` / `handleIpn()` are never detached mid-transaction!):
```java
@Modifying(flushAutomatically = true)
@Query("""
    UPDATE Coupon c
    SET c.usageCount = c.usageCount + 1, c.version = c.version + 1
    WHERE c.id = :couponId
      AND c.active = true
      AND c.startDate <= :now
      AND c.endDate >= :now
      AND (c.usageLimit IS NULL OR c.usageCount < c.usageLimit)
""")
int tryIncrementUsageAtomically(@Param("couponId") Long couponId, @Param("now") LocalDateTime now);

@Modifying(flushAutomatically = true)
@Query("""
    UPDATE Coupon c
    SET c.usageCount = CASE WHEN c.usageCount > 0 THEN c.usageCount - 1 ELSE 0 END,
        c.version = c.version + 1
    WHERE c.id = :couponId
""")
int releaseReservedUsageAtomically(@Param("couponId") Long couponId);
```
- **Checkout Flow (`CheckoutService.placeOrder` & `VNPayPaymentService` Safety)**:
  - When `PlaceCheckoutRequest` carries an optional `couponCode`: validate coupon inside `CheckoutService.placeOrder()` (fixing `CouponService.java:47,56,60` null safety on `active`, `usageCount`, `minimumOrderAmount`), compute `discountAmount`, persist `order.couponId`, `order.couponCode`, and `order.discount`.
  - **Reserve atomically at `placeOrder()` for both `COD` and `VNPAY`**: immediately after saving the `Order`, invoke `tryIncrementUsageAtomically(coupon.getId(), now)`; if affected rows `== 0`, throw `OutOfLimitException` (`409 Conflict`) to roll back `placeOrder()` before any payment URL is generated or COD order is committed, and insert the `coupon_usage` record (`UNIQUE(coupon_id, order_id)`).
  - **Why reserve at `placeOrder()` instead of `VNPayPaymentService.finalizeSuccessfulPaymentOrder()`**: Deferring `tryIncrementUsageAtomically` to `handleIpn()`/`handleReturn()` causes two concurrent VNPay buyers who already paid real money at the gateway to race on the last slot—throwing `OutOfLimitException` (`409`) inside `handleIpn()` would roll back payment settlement and break the `VNPayIpnResponse` `RspCode` JSON contract! Reserving at `placeOrder()` eliminates post-payment exhaustion; additionally, inside `VNPayPaymentService`, never throw `409 OutOfLimitException` during `handleIpn()`—if a legacy/edge discrepancy is ever detected post-payment, log/flag the order anomaly and still return valid `VNPayIpnResponse` `RspCode("00")` after recording settlement.
  - **Release on `PAYMENT_FAILED` / `CANCELLED`**: If a `VNPAY` order transitions to `PAYMENT_FAILED` (in `VNPayPaymentService.applyGatewayResult`) or any reserved unpaid/cancelled order transitions to `CANCELLED` (when finance policy releases failed/cancelled reservations), atomically delete its `coupon_usage` row (checking affected rows `> 0` for idempotency) and invoke `releaseReservedUsageAtomically(order.getCouponId())`—preventing `usage_count` leaks without ever going below zero.

#### (d) JSP / JS / CSS UI Specification
- **Route**: `administrator/coupon/list.jsp` (`data-page="coupons"`), JS controller `js/admin/pages/coupons.js` **`[ABSENT / PLANNED]`**.
- **Top Strip**: 3 Double-Bezel summary cards (`Active Campaigns`, `Scheduled`, `Total Redemptions`) + Button-in-Button `"Create voucher"` CTA.
- **Filter Bar & Table**: Status tabs (`ALL`, `ACTIVE`, `SCHEDULED`, `EXPIRED`, `INACTIVE`), search by `code`/`description`, table columns: `Code` (`Geist Mono` uppercase pill), `Discount` (`20% · Cap 500,000₫` or `100,000₫`), `Min Order`, `Window`, `Usage` (`42 / 500` progress hairline), `State` badge, `Actions` (`Edit`, `Toggle Active`, `Delete`).
- **540px Create/Edit Slide-over Drawer**: Live discount preview calculator (`"On a 2,000,000₫ cart -> saves 400,000₫"`), uppercase `code` auto-formatting, datetime-local pickers, and validation feedback routed through `AdminToast` + field-level inline errors.

---

### 4.6 Module 6 — Nike Membership & Customer 360

#### (a) Verified As-Is vs. `[ABSENT / PLANNED]` Gap Table
| Aspect | As-Is (Verified) | `[ABSENT / PLANNED]` Gap |
|---|---|---|
| **Routes & Views** | Completely absent in `AdminPageController.java` and `sidebar.jsp` | **`[ABSENT / PLANNED]`** `GET /admin/users` -> `administrator/user/list.jsp` (`data-page="users"`) + Sidebar `07 Membership` |
| **Admin User APIs** | Zero controllers/services in `features/user/`; `UserRepository` only has `findWithAddressesById`, `findByEmail`, `existsByUsername`, `existsByEmail` | **`[ABSENT / PLANNED]`** `AdminUserController` (`/admin/api/users`, `/admin/api/users/{id}`, `/admin/api/users/{id}/lock`, optional `/admin/api/users/{id}/role`) |
| **LTV & Order History** | `Order.user` (`Order.java:25-27`) links orders to users; no aggregation query exists; naive `sum(o.total)` would include cancelled/failed orders | **`[ABSENT / PLANNED]`** Single aggregated JPQL LTV projection filtered to `PAID`, `PROCESSING`, `SHIPPING`, `DELIVERED` + `idx_orders_user_status_created` |
| **Session & JWT Revocation** | `User.locked` (`User.java:41,72-74`) blocks *new* logins, but active `JSESSIONID` sessions (`SessionRegistry` unconfigured) and 30-min JWTs (`application.properties:10`) remain valid! | Configure `SessionRegistry` invalidation on lock + document `UserStatusCheckFilter` / JWT revocation decision in R2 `/grill-me` |

#### (b) Exact Backend REST API Contracts **`[ABSENT / PLANNED]`**
1. **`GET /admin/api/users?page=0&size=20&role=&locked=&enabled=&q=`**
   - **Query Params**: `role` (`USER` | `ADMIN`), `locked` (`true` | `false`), `enabled` (`true` | `false`), `q` (matches `username` or `email`).
   - **Response (`200 OK`)**: `AdminUserListPageResponse(List<AdminUserSummaryResponse> content, int page, int size, long totalElements, int totalPages)` (each row includes `isSelf: boolean` computed from `currentUserProvider.getCurrentUserId()`):
```json
{
  "content": [
    {
      "id": 45,
      "username": "minh.runner",
      "email": "minh@example.com",
      "role": "USER",
      "locked": false,
      "enabled": true,
      "isSelf": false,
      "joinedAt": "2026-08-14T11:20:00",
      "orderCount": 6,
      "lifetimeValue": 18450000.00,
      "lastOrderAt": "2026-11-26T09:15:22"
    }
  ],
  "page": 0,
  "size": 20,
  "totalElements": 312,
  "totalPages": 16
}
```
2. **`GET /admin/api/users/{userId}?ordersPage=0&ordersSize=10`**
   - **Response (`200 OK`, `AdminUserDetailResponse`)**:
     - `profile`: `{ id, username, email, role, locked, enabled, isSelf, joinedAt }` (never returns `password` hash!; `isSelf` drives the `"Current session"` disable state in the drawer, optionally corroborated by `data-current-user-id` on `#appRuntime`).
     - `metrics`: `{ recognizedOrderCount, totalOrderCount, cancelledOrderCount, lifetimeValue, averageOrderValue, lastOrderAt }`.
     - `addresses[]`: `Address` list (`recipientName, phone, line1, line2, city, province, country, primaryAddress`).
     - `recentOrders`: paginated order summaries (`id, createdAt, orderStatus, statusLabel, paymentMethod, total, itemCount`).
3. **`PATCH /admin/api/users/{userId}/lock`**
   - **Request Body**: `{ "locked": true, "reason": "Chargeback abuse investigation" }` (`@NotNull Boolean locked`, `@Size(max = 250) String reason`).
   - **Safety Guards**:
     - **Self-Lock Guard**: If `currentUserProvider.getCurrentUserId().equals(userId)` -> throw `IllegalArgumentException` (`400`, `SELF_LOCK_FORBIDDEN`).
     - **Last-Admin Guard**: If target user has `role == Role.ADMIN`, `locked == true`, and `userRepository.countByRoleAndLockedFalseAndEnabledTrue(Role.ADMIN) <= 1` -> throw `ConflictException` (`409 Conflict`, `LAST_ACTIVE_ADMIN_FORBIDDEN`) — never reuse `InvalidOrderStateException`, whose `(Long orderId, OrderStatus, OrderStatus)` constructor is domain-specific to orders.
   - **Response (`200 OK`)**: `{ "id": 45, "locked": true, "sessionsInvalidated": 1 }`.

#### (c) DB Aggregation & Session Revocation Design
- **Single-Pass LTV Query (`UserRepository`)**:
  Use a Spring Data `Page<AdminUserSummaryProjection>` `@Query` with `countQuery` explicitly defined so Hibernate executes `SELECT u.id, u.username, u.email, u.role, u.locked, u.enabled, u.createDate, COUNT(o.id), COALESCE(SUM(o.total), 0), MAX(o.createDate) FROM User u LEFT JOIN Order o ON o.user.id = u.id AND o.orderStatus IN :recognizedStatuses WHERE ... GROUP BY u.id` without N+1 queries or in-memory pagination warnings.
- **Active `JSESSIONID` & JWT Revocation**:
  - Register `HttpSessionEventPublisher` + `SessionRegistryImpl` (`SecurityConfig` `.sessionManagement(s -> s.maximumSessions(-1).sessionRegistry(sessionRegistry))`).
  - **Why `sessionRegistry.getAllSessions(dbUser, false)` fails**: `User.java:23` and `BaseEntity.java:14` do not override `equals()`/`hashCode()`, and Google OAuth2/OIDC logins store `NikeOAuth2User` (`NikeOAuth2User.java:12`) or `NikeOidcUser` (`NikeOidcUser.java:15`) principals in `SessionRegistryImpl` rather than `User`. Querying `getAllSessions(dbUser, false)` with a freshly loaded `User` entity returns `0` sessions!
  - **Correct Revocation Algorithm**: When `PATCH /admin/api/users/{id}/lock` sets `locked = true`, iterate `sessionRegistry.getAllPrincipals()`, extract `userId` (and `email` fallback) across all four principal types (`User`, `CustomUserPrincipal`, `NikeOAuth2User`, `NikeOidcUser`), and for every matching principal invoke `sessionRegistry.getAllSessions(matchedPrincipal, false)` -> `sessionInfo.expireNow()`.
  - For stateless `/api/v1/**` JWTs (`access-token-ttl=PT30M` in `application.properties:10`): either add a lightweight `OncePerRequestFilter` checking a short-TTL cache/DB `locked` flag for `/api/v1/**`, or accept up to 30-minute JWT expiry window (see R2 Frontier Question `Q8`).

#### (d) JSP / JS / CSS UI Specification
- **Route**: `administrator/user/list.jsp` (`data-page="users"`), JS controller `js/admin/pages/users.js` **`[ABSENT / PLANNED]`**.
- **Top Strip**: 3 Double-Bezel KPIs (`Total Members`, `Active Admins`, `Locked Accounts`).
- **Faceted Table**: Filter by `Role` (`ALL`, `USER`, `ADMIN`), `Account State` (`ALL`, `ACTIVE`, `LOCKED`, `UNVERIFIED`), and search (`username`/`email`). Columns: `Member`, `Role`, `Status`, `Orders`, `Recognized LTV` (`Clash Display` / `Geist Mono` tabular-nums), `Last Order`, `Actions` (`View 360° →`).
- **540px Customer 360 Drawer**:
  - Top dark Double-Bezel card (`av2-bezel--dark`) displaying Member Avatar monogram, `email`, `Joined` date, and **Recognized LTV** figure.
  - Lock/Unlock Toggle Panel with reason input and confirmation toast (disabled for current logged-in admin with `"Current session"` badge).
  - Saved Addresses stack + Paginated Order History list where clicking any order opens `${env}/admin/order/list?openOrderId=<id>` (or inline order summary).

---

## 5. Part IV — `/grill-me` Critical Review, Risk Analysis & Decision-Tree Interrogation (R2)

---

### 5.1 Section A: Codebase Assumption & Gap Audit

Static verification across `src/main/java` (204 files), `db/migration/V1`–`V10`, `WEB-INF/views/administrator/**` (11 JSPs), and `static/{css,js}/admin/**` (22 files + shared `static/js/common/runtime.js`) invalidates **10 hidden assumptions** that would break a naive Admin v2 rollout:

| # | False Assumption | Grounded Reality in Current Repository | Consequence if Left Unresolved |
|---|---|---|---|
| **A1** | "All `/admin/**` operations are safe behind `SecurityConfig:85`." | `CouponController.java:30` maps `POST /api/coupons/admin/create` under `/api/coupons/**`, which hits `.anyRequest().authenticated()` (`SecurityConfig.java:87`), and **0** `@PreAuthorize`/`@EnableMethodSecurity` annotations exist in the codebase. | **Any logged-in `ROLE_USER` customer can create arbitrary discount coupons.** |
| **A2** | "`fetch()` to `/admin/api/**` gets `401`/`403` JSON when auth/CSRF expires." | `SecurityConfig.java:111-126` redirects `CsrfException` with `302 Found -> /login?expired=true` (HTML) and `formLogin` redirects unauthenticated requests (`302`). Standard `fetch()` follows `302` silently and gets `200 OK` HTML. | Every drawer mutation silently crashes on `res.json()` or appears stuck without error feedback. |
| **A3** | "Spring `@Valid` DTO errors automatically return structured `400` JSON." | `GlobalExceptionHandler.java:32-164` has **no** `@ExceptionHandler` for `MethodArgumentNotValidException` or `HttpMessageNotReadableException`; both fall into `Exception.class` (`:129-133`). | Invalid coupon/order/stock forms return HTTP `500` `"An unexpected error occurred"` instead of field-level `400` guidance. |
| **A4** | "`OrderRepository.sumTotalRevenue()` reports real revenue." | `OrderRepository.java:19-20` runs `select coalesce(sum(o.total), 0) from Order o` with zero `WHERE` filter on `orderStatus`. | `CANCELLED`, `PAYMENT_FAILED`, and abandoned `PENDING_PAYMENT` VNPay orders inflate Dashboard GMV. |
| **A5** | "Order stock is always deducted at checkout and can always be restored on cancel." | `CheckoutService.java:66-68,80` deducts stock immediately for `COD`, whereas `VNPayPaymentService.java:280,326` deducts stock only on gateway `SUCCESS`. Neither `Order` nor `ProductVariant` has `@Version`. | Cancelling `PENDING_PAYMENT` VNPay orders would fabricate phantom stock; manual `PENDING_PAYMENT -> PROCESSING` skips payment; concurrent IPN vs admin cancel causes lost updates. |
| **A6** | "Admin product edit/delete is safe against concurrent checkouts and FKs." | `AdminProductService.updateProduct()` (`:66-90`) overwrites `variant.stock` without locking; `V10` `product_style_posts.product_id` (`V10:14`) is `RESTRICT`, blocking `deleteProduct()` (`:101`). `order_items.size` (`VARCHAR(20)`) & `color` (`VARCHAR(50)`) are narrower than `product_variants.size` (`50`) & `product_colors.color_name` (`100`). | Silent stock overwrite races with checkout; `deleteProduct()` fails on reviewed products; long colorways/sizes crash checkout with SQL truncation. |
| **A7** | "`CouponService` and `V9` `coupons` are ready for checkout." | `CouponCreateRequest` (`:8-19`) omits `usageLimit` & Bean Validation; `CouponService.java:47,56,60` NPEs when `active`/`usageCount`/`minimumOrderAmount` are `NULL` (allowed by `V9:10,15,16`); `CheckoutService.java:62` hardcodes `discount = BigDecimal.ZERO`. | Coupon admin UI would create unvalidated coupons that crash `applyCoupon()` or never actually apply at checkout. |
| **A8** | "Existing `WEB-INF/views/administrator/**` pages only need styling." | `product/list.jsp:45-46` hardcodes `"124 SKUs"`/`"12 low stock"`; `.pagination` CSS is stranded in unlinked `list-product.css`; `category/edit.jsp` is hardcoded `"Running"` and `AdminPageController:42` lacks `{categoryId}`; `product-form.js:36-47` queries dead DOM IDs; `AdminVariantFormItem` omits `variantId`. | Cosmetic redesign alone leaves broken pagination, fake SKU counters, dead category edit, and impossible matrix stock patching. |
| **A9** | "Admin JS renders server strings safely." | No HTML escape helper exists in `js/admin/`; `orders.js`, `product-list.js`, `categories.js`, and `product-form.js` interpolate `customerName`, `productName`, `categoryName`, `colorName` straight into `innerHTML`. | Stored XSS inside the authenticated `ROLE_ADMIN` session via crafted customer shipping names or product titles. |
| **A10** | "`Nike Futura`, `Helvetica Now`, and `backdrop-filter` work cleanly everywhere in this app." | Commercial `Helvetica Now` and `Nike Futura` `.woff2` files are not bundled in `static/fonts/`, condensed athletic display fonts without Vietnamese subsets cause mid-word fallback on `"Đang xử lý"`, and `shell.js:20` uses `window.addEventListener("scroll")`. | Relying on unbundled commercial fonts causes OS-dependent fallback; applying condensed display fonts to Vietnamese copy causes mid-word glyph weight mismatches; applying `backdrop-filter` to scrolling cards tanks frame rate. |

---

### 5.2 Section B: Dependency-Ordered Architectural Decision Tree

Decisions below are ordered strictly by downstream dependency—**Tier 1** choices constrain **Tier 2**, which constrain **Tier 3–5**:

```text
[TIER 1: Security & Transport Contract]
 ├── D1.1 Admin Auth & API Boundary: Keep Cookie+Session+CSRF (/admin/api/**) vs Migrate to Bearer JWT?
 │     └── Determines -> CSRF/Session-expiry JSON EntryPoint (D1.2) + User Lock Revocation Strategy (D5.2)
 └── D1.2 Legacy Endpoint Disposition: Delete vs Deprecate+Guard POST /api/coupons/admin/create?

[TIER 2: Flyway V11 Schema & Domain Invariants] (Requires ddl-auto=validate compatibility)
 ├── D2.1 Order Concurrency & Audit Columns: Add @Version + tracking/cancel columns on orders?
 ├── D2.2 Product Deletion Policy: Hard Delete vs Soft-Archive (DISCONTINUED) when order_items / style_posts exist?
 ├── D2.3 Category Hierarchy: Flat UNIQUE(name) vs Hierarchical parent_id + slug?
 └── D2.4 Coupon Checkout Coupling: Wire CouponService + coupon_usage in V11 now vs Admin-CRUD-only first?

[TIER 3: Concurrency & State Machine Rules] (Depends on Tier 2)
 ├── D3.1 Order Status Transition Authority: Block vs Allow manual VNPay PENDING_PAYMENT -> PROCESSING?
 └── D3.2 Matrix Stock Update Semantics: Absolute Set (with @Version + findByIdForUpdate) vs Relative Delta?

[TIER 4: Frontend Shell, Fonts & CSS Isolation] (Depends on Tier 1 JSON error contract)
 ├── D4.1 Font & Chart Asset Hosting: Self-hosted .woff2 + Vendored Chart.js vs External CDNs?
 ├── D4.2 JSP Layout Strategy: Upgrade WEB-INF/views/administrator/** modular CSS (v2/) vs SPA rewrite?
 └── D4.3 Vietnamese / English UI Copy Normalization: Bilingual consistency vs Strict single language?

[TIER 5: Module-Specific UX & Operational Policies] (Depends on Tiers 1–4)
 ├── D5.1 Category Delete UX: 409 Block Only vs In-Drawer Reassignment (?reassignToCategoryId=)?
 └── D5.2 User Lock Enforcement Window: SessionRegistry Immediate Invalidation + 30m JWT vs Per-Request DB Filter?
```

---

### 5.3 Section C: Per-Module Failure Mode & Blast-Radius Matrix (Modules 1–6)

| Module | Concrete Failure Trigger | Verified Repo Root Cause | Blast Radius / Impact | Concrete Mitigation |
|---|---|---|---|---|
| **M1: Dashboard** | Admin opens Dashboard when `CANCELLED` + `PAYMENT_FAILED` orders total 40% of rows; or switches chart range rapidly (`7d` -> `30d` -> `7d`). | `OrderRepository.sumTotalRevenue()` (`:19-20`) lacks status filter; `ProductRepository.countLowStockProducts()` (`:58-66`) ignores `stock = 0`; no Chart.js `.destroy()` lifecycle. | Executive KPIs overstate revenue by 40%+; `stock = 0` stockouts hidden; Chart.js throws `"Canvas is already in use"` / leaks memory. | Restrict queries to `{PAID, PROCESSING, SHIPPING, DELIVERED}`; split `lowStock` (`1..threshold`) vs `outOfStock` (`0`); enforce `chart.destroy()` + `idx_orders_status_create_date`. |
| **M2: Orders** | VNPay IPN callback arrives simultaneously with Admin cancelling `PENDING_PAYMENT` order; or Admin cancels `COD` order twice in two tabs; or multi-item checkout races. | `Order` lacks `@Version`; `CheckoutService.buildOrderItemSnapshots()` (`:172-209`) locks unsorted `cartItems` at `:181` before `deductStock()`; `VNPayPaymentService` (`:137,199`) locks `PaymentTransaction` without `orderRepository.findByIdForUpdate`. | Double-restocked inventory (phantom stock), fulfilled cancelled order, or MySQL AB-BA deadlock between checkout and cancel. | Lock `Order` (`findByIdForUpdate`) + verify `expectedVersion`; sort `cartItems` by `variantId ASC` before `buildOrderItemSnapshots()`; lock `Order` inside `VNPayPaymentService` after `PaymentTransaction`; restore stock only from stock-deducted states. |
| **M3: Catalog & Matrix** | Admin saves Matrix Stock drawer (`stock=5`) 100ms after a customer checks out (`stock 4 -> 3`); or deletes a product with `product_style_posts` rows. | `AdminProductService.updateProduct()` (`:66-90`) overwrites stock without `findByIdForUpdate` or `@Version`; `V10:14` FK is `RESTRICT`; `AdminVariantFormItem` omits `variantId` and `version`. | Customer purchase silently overwritten (overselling risk); `500` / `400 DataIntegrityViolationException` on delete; drawer cannot identify/version-check variants. | Include `variantId` + `version` in DTO; `PATCH .../variants/stock` acquires `findByIdForUpdate` in `variantId ASC` order + checks `expectedVersion`; archive (`DISCONTINUED`) products with history. |
| **M4: Categories** | Admin clicks `"Edit"` on category #5 or deletes `"Running"` (14 products); or two admins simultaneously rename categories to `"Training"`. | `AdminPageController:42` lacks `{categoryId}`; `AdminCategoryController` lacks `PUT`/`DELETE`; `products.category_id` is `NOT NULL RESTRICT`; `category` lacks `UNIQUE(name)`; `GlobalExceptionHandler:51-55` returns `400`. | Edit page always shows static `"Running"`; delete triggers unhandled FK failure; concurrent rename creates duplicate categories or returns `400` instead of `409`. | Add `/admin/category/edit/{categoryId}`, `GET/PUT/DELETE` endpoints, `uk_category_name` in V11, `409` mapping in `GlobalExceptionHandler`, and `?reassignToCategoryId=` drawer flow. |
| **M5: Coupons** | `ROLE_USER` scripts `POST /api/coupons/admin/create`; two VNPay buyers race on the last `usage_limit=1` slot; `clearAutomatically = true` detaches `Order`; `minimumOrderAmount` is `NULL`. | `SecurityConfig:87` allows `ROLE_USER`; `CouponService` (`:47,56,60`) NPEs on nulls; `VNPayPaymentService.handleReturn()` has no `.save()` calls (dirty-checking lost if context cleared); throwing `409` in `handleIpn()` breaks `VNPayIpnResponse`. | Unlimited unauthorized coupon creation; `usage_count > usage_limit`; silently dropped `OrderStatus.PROCESSING`; paid VNPay IPN rolled back with HTTP `409`. | `@PreAuthorize("hasRole('ADMIN')")` + `/admin/api/coupons`; `V11` `NOT NULL DEFAULT` + `CHECK` + `coupon_usage`; `@Modifying(flushAutomatically = true)` (no `clearAutomatically`); atomic reservation at `placeOrder()` + release on `PAYMENT_FAILED`/`CANCELLED`. |
| **M6: Users / 360** | Admin locks a fraudulent account or accidentally locks own admin account; or OAuth2/form-login session stays active after lock. | No `/admin/users` APIs; `User`/`BaseEntity` lack `equals`/`hashCode` and OAuth2 uses `NikeOAuth2User`/`NikeOidcUser` (`sessionRegistry.getAllSessions(user, false)` returns 0); no self/last-admin guard. | Locked attacker continues placing orders via active `JSESSIONID` or 30-min JWT; admin locks self out; slow page / OOM on large user tables. | DB-level `Page` + JPQL LTV projection; `SELF_LOCK_FORBIDDEN` (`400`) + `ConflictException` (`409` `LAST_ACTIVE_ADMIN_FORBIDDEN`); scan `sessionRegistry.getAllPrincipals()` by `userId`/`email` to `expireNow()` + JWT filter. |

---

### 5.4 Section D: Dependency-Ordered Frontier Questions (Round 1 & Round 2) — [STATUS: RATIFIED & LOCKED IN CHOICE A]

> **Stakeholder Ratification Notice (2026-11-27)**: All 11 frontier questions (`Q1`–`Q11`) below have been reviewed and formally **ratified into Choice A** as the binding architectural contract for the Admin v2 production implementation.

Following `grilling/SKILL.md`, open architectural branches are grilled in **rounds** strictly matching the Section 5.2 dependency tree:
- **Round 1 (Unblocked Frontier)** contains every decision (`Q1`–`Q8`) whose prerequisites are already settled in the codebase.
- **Round 2 (Conditional Downstream Frontier)** contains decisions (`Q9`–`Q11`) whose branches hang directly off Round 1 settlements (`Q1` and `Q3`/`D2.1`), each annotated with its exact unlocking prerequisite and priority tier (`P0`/`P1`/`P2`).

---

#### Round 1 — Unblocked Frontier (`Q1`–`Q8`)

##### Tier `P0` — Security, Transport & Error Envelope

❓ **Q1 (`P0`, Tree `D1.1` + `D1.2`)** - **Admin API Authentication & Legacy Coupon Endpoint Boundary**:
Current admin pages use server-rendered JSPs (`WEB-INF/views/administrator/**`) under `SecurityConfig` `@Order(3)` (stateful HTTP session + CSRF), while `/api/v1/**` uses `@Order(2)` stateless JWT. Meanwhile, `POST /api/coupons/admin/create` (`CouponController.java:30`) sits outside both `/admin/**` and `/api/v1/admin/**`, exposing admin coupon creation to any `ROLE_USER`. Should Admin v2 move `/admin/api/**` to stateless Bearer JWT under `/api/v1/admin/**`, or stay on Cookie+Session+CSRF with JSON `401`/`403` entry points—and what happens to `POST /api/coupons/admin/create`?
- **Choice A**: Keep `/admin/api/**` on `@Order(3)` Cookie+Session+CSRF, add request-matcher JSON `AuthenticationEntryPoint` (`401`) & `AccessDeniedHandler` (`403` `CSRF_EXPIRED`, clearing `JSESSIONID` with `path="/"`), enable `@EnableMethodSecurity` + `@PreAuthorize("hasRole('ADMIN')")` on all admin controllers, and remove (or `@PreAuthorize`-lock + deprecate) `POST /api/coupons/admin/create`.
- **Choice B**: Rewrite admin frontend to obtain and store JWT tokens in `localStorage`/`sessionStorage` via `/api/v1/auth/login` and move all admin APIs under `/api/v1/admin/**`.

➡️ **Recommended Answer (Choice A)**: Keep `/admin/api/**` on Cookie + Session + CSRF with request-aware JSON `401`/`403` handlers, enable `@EnableMethodSecurity` + `@PreAuthorize("hasRole('ADMIN')")` everywhere, and immediately gate/remove `POST /api/coupons/admin/create`. *(Unlocks Round 2 `Q11` session/JWT revocation strategy.)*
- **Trade-offs / Rejected Alternatives**: Choice B forces storing JWTs in browser JS memory/storage (introducing XSS token-exfiltration risk) and requires duplicate login flows for JSP admins who already authenticate via `/login`. Choice A preserves `HttpOnly` `JSESSIONID` + CSRF protection while fixing the `302 /login` AJAX trap cleanly.

---

❓ **Q2 (`P0`, Cross-Cutting `GlobalExceptionHandler`)** - **Error Envelope Evolution (`GlobalExceptionHandler` + `ErrorResponse`)**:
`ErrorResponse` (`shared/dto/ErrorResponse.java:3-6`) currently has `(status, message, timestamp)` and `GlobalExceptionHandler` turns `@Valid` failures (`MethodArgumentNotValidException`) and bad enum JSON (`HttpMessageNotReadableException`) into HTTP `500`, while `DataIntegrityViolationException` (`:51-55`) returns `400 Bad Request` instead of `409 Conflict`. Should we replace `ErrorResponse` with a pure RFC 7807 `ProblemDetail` or extend `ErrorResponse` backward-compatibly?
- **Choice A**: Extend `ErrorResponse` backward-compatibly with a 3-argument delegating constructor `(int status, String message, Long timestamp)` plus `(code, path, errors: [{field, message}])`; map `MethodArgumentNotValidException`, `HttpMessageNotReadableException`, `ConstraintViolationException`, `OutOfLimitException`, `ConflictException`, `AccessDeniedException`, and `ObjectOptimisticLockingFailureException`; and update `handleDataIntegrity` (`:51-55`) from `400` to `409 Conflict`.
- **Choice B**: Replace `ErrorResponse` wholesale with Spring's `ProblemDetail` across both storefront and admin.

➡️ **Recommended Answer (Choice A)**: Extend `ErrorResponse` backward-compatibly and map all missing exceptions + `409` integrity conflicts in `GlobalExceptionHandler`.
- **Trade-offs / Rejected Alternatives**: Choice B breaks existing customer storefront JS (`cart.js`, `checkout-page.js`, `add-to-cart.js`) that reads `err.message`, and breaks all 25 existing 3-arg `error(...)` call sites in `GlobalExceptionHandler`. Choice A gives Admin v2 drawers actionable field-level `errors[]` and machine-readable `code` strings (`CSRF_EXPIRED`, `CATEGORY_IN_USE`, `CONCURRENT_MODIFICATION`, `DATA_INTEGRITY_CONFLICT`) with zero storefront regressions.

---

##### Tier `P1` — Flyway `V11` Schema & Domain Invariants

❓ **Q3 (`P1`, Tree `D2.1`)** - **Order Concurrency (`@Version`) & Fulfillment Audit Model (`orders` Columns vs. `order_status_history` Table)**:
`Order` (`Order.java:24`) currently has neither `@Version` nor fulfillment metadata (`trackingNumber`, `carrier`, `cancelReason`, `adminNote`, `statusUpdatedAt`, `statusUpdatedBy`). Should `V11` add optimistic locking `@Version` plus flat audit/tracking columns directly onto `orders`, or introduce a separate normalized `order_status_history` append-only audit table?
- **Choice A**: Add `version BIGINT NOT NULL DEFAULT 0` plus the flat fulfillment/audit columns (`tracking_number`, `carrier`, `cancel_reason`, `admin_note`, `status_updated_at`, `status_updated_by`) directly on `orders` in `V11`.
- **Choice B**: Add `version` on `orders` **and** create a normalized `order_status_history` table (`id, order_id, from_status, to_status, note, changed_by, changed_at`) recording every status hop.

➡️ **Recommended Answer (Choice A for Milestone 1, extensible to Choice B)**: Add `@Version` + flat fulfillment/audit columns directly onto `orders` in `V11`. *(Unlocks Round 2 `Q9` and `Q10` concurrency/state-machine choices.)*
- **Trade-offs / Rejected Alternatives**: Choice B provides multi-hop timeline compliance auditing (useful if dispute resolution needs full actor history beyond the latest transition), at the cost of an extra Flyway table, entity, repository, and drawer timeline join in M1. Choice A directly satisfies Module 2's drawer fields (`trackingNumber`, `carrier`, `cancelReason`, `adminNote`, `statusUpdatedAt`) with one single-table `UPDATE`, and `order_status_history` can be appended non-destructively in a later `V12` migration without altering `orders` columns.

---

❓ **Q4 (`P1`, Tree `D2.2`)** - **Product Deletion vs. Historical Integrity (`order_items` & `V10` `product_style_posts`)**:
`AdminProductService.deleteProduct()` (`:98-102`) attempts a hard `DELETE` on `products`. However, `V10` `product_style_posts.product_id` has a `RESTRICT` FK (causing `DELETE` to fail whenever a product has style posts), and `order_items.product_id` stores a snapshot reference. Should hard `DELETE /admin/api/products/{id}` remain permitted for products with history, or enforce archive-only (`ProductStatus.DISCONTINUED`)?
- **Choice A**: Enforce a history guard: allow hard `DELETE` **only** when `order_items` count `== 0` and `product_style_posts` count `== 0`; otherwise return `409 Conflict` (`PRODUCT_HAS_HISTORY`) and support `?archive=true` / `PATCH /admin/api/products/bulk-status` (`targetStatus: "DISCONTINUED"`), setting `variant.active = false` and cleaning `cart_items`.
- **Choice B**: Add `ON DELETE CASCADE` to `product_style_posts` and hard-delete products regardless of `order_items`.

➡️ **Recommended Answer (Choice A)**: Guard hard deletion and default to `DISCONTINUED` archival whenever order history or community style posts exist.
- **Trade-offs / Rejected Alternatives**: Choice B destroys customer-submitted `product_style_posts` and leaves `order_items.product_id` pointing to vanished rows (breaking Customer 360 / Top-5 product drilldowns). Choice A keeps historical accounting and reviews intact while removing the item from active storefront listings.

---

❓ **Q5 (`P1`, Tree `D2.4`)** - **Coupon Checkout Integration & Reservation Timing (`CheckoutService.java:62` & `V11` `coupon_usage`)**:
Currently `CheckoutService.placeOrder()` hardcodes `BigDecimal.ZERO` discount and `CouponService.markCouponAsUsed()` (`:91-96`) is uncalled and non-atomic. Furthermore, deferring atomic coupon increment to `VNPayPaymentService.finalizeSuccessfulPaymentOrder()` risks throwing `409 OutOfLimitException` during `handleIpn()` *after* a customer has already paid at VNPay (breaking `VNPayIpnResponse` `RspCode` JSON), and `@Modifying(clearAutomatically = true)` would detach dirty-checked `Order`/`PaymentTransaction` entities! When should coupon usage be reserved and how should checkout coupling ship?
- **Choice A**: Ship `V11` schema (`orders.coupon_id`, `orders.coupon_code`, `coupon_usage`, `minimum_order_amount` backfill + `CHECK`) + `CouponService` null fixes + `CheckoutService.placeOrder()` atomic reservation (`@Modifying(flushAutomatically = true)` **without** `clearAutomatically = true`) for both `COD` and `VNPAY`, releasing the reservation atomically if a `VNPAY` order transitions to `PAYMENT_FAILED` or an unpaid/cancelled order is `CANCELLED`.
- **Choice B**: Ship only Admin `/admin/coupons` CRUD now and leave `CheckoutService.java:62` hardcoded to `BigDecimal.ZERO` (or increment only in `VNPayPaymentService.handleIpn()`).

➡️ **Recommended Answer (Choice A)**: Wire `V11` + atomic reservation at `placeOrder()` + release on `PAYMENT_FAILED`/`CANCELLED` in the same milestone, keeping `clearAutomatically` disabled (`flushAutomatically = true` only) and never throwing `409` inside `VNPayPaymentService.handleIpn()`.
- **Trade-offs / Rejected Alternatives**: Leaving `CheckoutService:62` at `BigDecimal.ZERO` creates a dead-end marketing feature; deferring `tryIncrementUsageAtomically` to `handleIpn()` creates post-payment exhaustion races for real-money VNPay callbacks. Reserving at `placeOrder()` guarantees both `COD` and `VNPAY` honor `usage_limit` up front while `VNPayPaymentService` remains clean and idempotent.

---

##### Tier `P2` — Taxonomy, Assets & Copy Localization

❓ **Q6 (`P2`, Tree `D2.3` + `D5.1`)** - **Category Taxonomy Model & Deletion Guard (Module 4)**:
`category` (`V1:49-55`) is flat (`id, name, create_date, update_date`), while existing static JSP mocks (`category/add.jsp`, `category/edit.jsp`) display unpersisted `slug`, `description`, `status`, and `badgeTone` inputs. Should Module 4 keep the flat `category` schema (`UNIQUE(name)`) and remove those mock fields, or expand `V11` with `parent_id`, `slug`, and `description`?
- **Choice A**: Keep flat taxonomy in `V11` with `uk_category_name UNIQUE(name)` (and clean `category/add.jsp` / `category/edit.jsp` to persisted `name` only), plus enforce `409 Conflict` / `?reassignToCategoryId=` on `DELETE /admin/api/categories/{id}`.
- **Choice B**: Add `parent_id`, `slug`, `description`, `status` to `category` and rewrite storefront navigation (`HomeService`, `CategoryService`, `ProductListService`) to support nested trees.

➡️ **Recommended Answer (Choice A)**: Keep flat `category` with `uk_category_name` + reassignment-safe `DELETE`, removing dead mock inputs from `add.jsp`/`edit.jsp`.
- **Trade-offs / Rejected Alternatives**: Choice B introduces storefront navigation scope creep (`HomeService`, `CategoryView`, PLP filters) with zero user demand in `ORIGINAL_REQUEST.md`. Keeping the schema flat while fixing `PUT`, `DELETE`, `{categoryId}` routing, and `UNIQUE(name)` delivers 100% functional Module 4 parity cleanly.

---

❓ **Q7 (`P2`, Tree `D4.1`)** - **Self-Hosted `.woff2` Fonts & Vendored `chart.umd.min.js` vs. Public CDNs**:
`static/fonts/` currently holds only `hildera-webfont.*`, and no chart library is present. Should Admin v2 load `Inter` (Vietnamese-safe storefront twin for `Helvetica Now`), `Barlow Condensed` (open-source twin for `Futura Condensed Extra Bold` / `Nike Futura`), `JetBrains Mono`, and `Chart.js` from external CDNs (`Google Fonts`/`jsDelivr`) or self-host/vendor them inside `src/main/resources/static/`?
- **Choice A**: Self-host all three open-source `.woff2` font files under `static/fonts/admin/` (`Inter-Variable.woff2`, `BarlowCondensed-ExtraBold.woff2` with `unicode-range: U+0020-007E, U+20AB;`, `JetBrainsMono-Variable.woff2`) layered behind `"Helvetica Now"` / `"Helvetica Neue"` / `"Futura Condensed Extra Bold"` in `--av2-font-*`, and vendor `chart.umd.min.js` under `static/js/vendor/`.
- **Choice B**: Load `Inter` and `Chart.js` from third-party CDNs as `user/layout/css.jsp:16` currently does.

➡️ **Recommended Answer (Choice A)**: Self-host `.woff2` fonts and vendor `chart.umd.min.js` locally inside `static/`.
- **Trade-offs / Rejected Alternatives**: Self-hosting adds ~350–500 KB of gzipped static assets to the WAR (cached indefinitely by browsers), eliminates third-party CDN outages/latency in local Docker (`docker-compose.local.yml`), avoids FOUT/FOIT flashes, and ensures strict CSP compatibility (`default-src 'self'; font-src 'self'; script-src 'self'`).

---

❓ **Q8 (`P2`, Tree `D4.3`)** - **UI Copy Language Normalization (Vietnamese vs. English)**:
Current JSPs mix English headings/buttons (`"Product Inventory"`, `"Add product"`, `"Operator notes"`) with Vietnamese operational labels (`"Đang tải..."`, `"Đang xử lý"`, `"Bộ lọc kho hàng"`). Should Admin v2 standardize on one language or maintain bilingual conventions?
- **Choice A**: Standardize Admin v2 on **English-primary architectural labels & chrome** (`"Fulfillment"`, `"Inventory"`, `"Memberships"`, `"Create voucher"`, `"Inspect"`) paired with **Vietnamese operational formatting & domain values** (`₫` currency, `dd/MM/yyyy HH:mm`, Vietnamese status labels paired with enum code badges), enforced under Section 2.2's official Nike `"Helvetica Now" / "Helvetica Neue" / "Inter"` + `unicode-range` condensed display rules.
- **Choice B**: Extract every string across all 13 admin JSPs and 7 page JS controllers into Spring `MessageSource` bundles (`messages_vi.properties` / `messages_en.properties`) for full dual-locale switching.

➡️ **Recommended Answer (Choice A)**: Adopt English-primary architectural labels with Vietnamese operational formatting/values for M1, while strictly applying Section 2.2's Nike official typography stack and `unicode-range` isolation.
- **Trade-offs / Rejected Alternatives**: Choice B delivers full multi-locale switching for international ops teams, but requires creating and maintaining parallel `messages_*.properties` keys across server JSPs and injecting an `i18n` dictionary into all vanilla JS drawers/toasts without a current business requirement. Choice A matches the existing Nike VN operator mental model with zero `i18n` boilerplate while eliminating jarring mixed-language headers (`"Operator notes"` next to `"Đang tải"`).

---

#### Round 2 — Conditional Downstream Frontier (`Q9`–`Q11`, Unlocked by Round 1 `Q1` & `Q3`/`D2.1`)

*(Per `grilling/SKILL.md`, these questions sit downstream of Round 1 choices `Q1` and `Q3` [`D2.1`] and are presented once Round 1 prerequisites are locked.)*

❓ **Q9 (`P1`, Tree `D3.1` — *Unlocked by Round 1 `Q3` / `D2.1` `@Version` on `orders`*)** - **VNPay `PENDING_PAYMENT` Manual Admin Override & Lock Hierarchy**:
In `CheckoutService.java:66-68,309-312`, `COD` orders start in `PROCESSING` (stock already deducted), whereas `VNPAY` orders start in `PENDING_PAYMENT` (stock **not** deducted until `VNPayPaymentService.finalizeSuccessfulPaymentOrder()` at `:279-283`). Should `PUT /admin/api/orders/{id}/status` allow an admin to manually advance a `PENDING_PAYMENT` VNPay order to `PROCESSING`, or strictly restrict `PENDING_PAYMENT` manual transitions to `CANCELLED`?
- **Choice A**: Strictly allow `PENDING_PAYMENT -> {CANCELLED}` only (requiring no stock restoration), and let only verified VNPay IPN/Return transactions advance `PENDING_PAYMENT -> PROCESSING` — using `@Version` on `Order`, sorting `cartItems` by `variantId ASC` **before** `CheckoutService.buildOrderItemSnapshots()` (`:165-181`), and having `VNPayPaymentService` acquire `orderRepository.findByIdForUpdate(orderId)` after `PaymentTransaction` lock (`PaymentTransaction` -> `Order` -> `ProductVariant` ascending ID).
- **Choice B**: Allow admins to manually click `"Mark Paid / Processing"` on `PENDING_PAYMENT` VNPay orders.

➡️ **Recommended Answer (Choice A)**: Block manual `PENDING_PAYMENT -> PAID/PROCESSING` for `VNPAY`; permit only `PENDING_PAYMENT -> CANCELLED`, and enforce the uniform `Order` -> `ProductVariant (ASC)` lock hierarchy across `CheckoutService`, `VNPayPaymentService`, and `AdminOrderService`.
- **Trade-offs / Rejected Alternatives**: Choice B creates severe financial and inventory risk—admins could ship unpaid orders or bypass `VNPaySignatureService` HMAC verification, and without conditional stock deduction it would corrupt inventory. If ops ever need manual reconciliation for stuck VNPay orders, build a dedicated `"Re-query VNPay Transaction"` action rather than a manual status dropdown.

---

❓ **Q10 (`P1`, Tree `D3.2` — *Unlocked by Round 1 `Q3` / `D2.1` `@Version` pattern*)** - **Matrix Stock Patch Concurrency (`PATCH /admin/api/products/{id}/variants/stock`)**:
When an admin edits the Size × Color matrix drawer while a customer checks out concurrently, absolute stock assignment (`stock = 10`) can overwrite a concurrent decrement (`10 -> 9`). Should `PATCH .../variants/stock` use pessimistic locking + `@Version` (`expectedVersion`) per variant, or a relative delta (`delta: +5 / -2`) endpoint?
- **Choice A**: Absolute `stock` payload **combined with** per-variant `expectedVersion` (`@Version` on `ProductVariant` in V11, exposed on `AdminVariantFormItem(variantId, version, ...)`) + `findByIdForUpdate` acquired in ascending `variantId` order (`409 Conflict` if a checkout incremented `version` while the drawer was open, prompting drawer refresh).
- **Choice B**: Relative `delta` (`UPDATE product_variants SET stock = stock + :delta WHERE id = :id AND stock + :delta >= 0`) without version checks.

➡️ **Recommended Answer (Choice A)**: Absolute `stock` with `expectedVersion` (`409` stale-read guard) + sorted `findByIdForUpdate`.
- **Trade-offs / Rejected Alternatives**: Admins counting physical warehouse boxes think in absolute quantities (`"There are 12 pairs on the shelf"`), not deltas. Without `expectedVersion` (current `AdminProductService.updateProduct` behavior), absolute writes silently erase concurrent checkouts. Choice A gives natural UX *and* prevents lost updates by rejecting stale drawer state with an actionable Sonner `"Inventory changed by a recent order — refresh matrix"` toast.

---

❓ **Q11 (`P2`, Tree `D5.2` — *Unlocked by Round 1 `Q1` Choice A keeping Cookie+Session alongside `/api/v1/**` JWTs*)** - **User Lock Enforcement Across Active `JSESSIONID` and 30-Minute JWTs (Module 6)**:
Setting `users.locked = true` prevents *future* logins (`User.isAccountNonLocked()`), but active `JSESSIONID` sessions (`@Order(3)`) and existing 30-minute JWTs (`@Order(2)`, `application.properties:10`) are not automatically terminated. Moreover, `User.java:23` / `BaseEntity.java:14` lack `equals()`/`hashCode()` and OAuth2/OIDC sessions store `NikeOAuth2User` / `NikeOidcUser`, so `sessionRegistry.getAllSessions(dbUser, false)` returns `0` sessions! How strict must immediate revocation be when an admin locks a user?
- **Choice A**: Configure `SessionRegistryImpl` + `HttpSessionEventPublisher` in `SecurityConfig`; on `PATCH /admin/api/users/{id}/lock`, scan `sessionRegistry.getAllPrincipals()` matching `userId` (or `email` fallback) across `User`, `CustomUserPrincipal`, `NikeOAuth2User`, and `NikeOidcUser` to call `expireNow()` on all matching `JSESSIONID` sessions, **and** add a lightweight `OncePerRequestFilter` on `/api/v1/**` backed by a short-TTL Caffeine/in-memory revocation set (`lockedUserIds` invalidated on unlock) so both web and API tokens are blocked immediately without querying MySQL on every JWT request.
- **Choice B**: Update `users.locked = true` only in DB and wait up to 30 minutes for JWT/session expiry.

➡️ **Recommended Answer (Choice A)**: Immediate principal-scanning `SessionRegistry` invalidation across all 4 principal types + lightweight in-memory/short-TTL revocation filter for `/api/v1/**` (with DB fallback on cache miss).
- **Trade-offs / Rejected Alternatives**: Choice B leaves a compromised or abusive account active for up to 30 minutes (or hours for idle `JSESSIONID` sessions) after an admin explicitly clicks `"Lock Account"`. Choice A adds <60 lines of config with negligible latency overhead. *(Note: On multi-instance horizontal scaling, replace the local revocation cache with Redis `StringRedisTemplate` or Spring Session Redis.)*

---

## 6. Implementation & Verification Gate Checklist (For Future Implementation PR)

1. **Security**: `@EnableMethodSecurity` active; `@PreAuthorize("hasRole('ADMIN')")` on every admin controller; `POST /api/coupons/admin/create` removed or `ADMIN`-locked; `/admin/api/**` returns `401`/`403` JSON instead of `302 /login` (clearing `JSESSIONID` with `path="/"` on `CsrfException`); `GlobalExceptionHandler` handles `MethodArgumentNotValidException` + `HttpMessageNotReadableException` + `OutOfLimitException` + `ConflictException` + `ObjectOptimisticLockingFailureException`, maps `DataIntegrityViolationException` to `409 Conflict`, and keeps `ErrorResponse` 3-arg constructor compatibility.
2. **Database & Flyway**: `V11__admin_v2_hardening.sql` passes pre-flight duplicate/constraint checks and runs cleanly against MySQL 8 with `spring.jpa.hibernate.ddl-auto=validate` and `spring.jpa.open-in-view=false`; `OrderItem.java:33-37` widened to `50`/`100`; `ProductStylePostRepository` and `CouponRepository` (`flushAutomatically = true`, no `clearAutomatically = true`) fixed; `CheckoutService.buildOrderItemSnapshots()` + `VNPayPaymentService` lock ordering verified.
3. **Frontend Integrity**: `administrator/layout/css.jsp` loads **zero** storefront/Tailwind CSS; typography uses the official Nike stack (`"Helvetica Now Text"/"Helvetica Now Display"/"Helvetica Neue"/"Inter"` + `"Futura Condensed Extra Bold"/"Nike Futura"/"Barlow Condensed"` restricted to `U+0020-007E, U+20AB` + `"JetBrains Mono"`), with zero off-brand fonts (`Roboto`, `Open Sans`, `Clash Display`, `Geist`), zero `alert()`/`confirm()`, zero `window.addEventListener("scroll")`, `.promo-strip` injection removed from `shell.js`, `AdminApi.safeUrl()` blocks `data:image/svg+xml` and `//` and HTML-escapes URLs, `#invoicePrintMount` mounts on `<body>` with `print.css` overriding `overflow: hidden` and `.admin-shell`, and Chart.js `AbortController` + `.destroy()` verified across range switches.
4. **Functional Modules 1–6**: All endpoints (`GET /admin/api/dashboard`, `GET/PUT /admin/api/orders/**`, `GET/PATCH /admin/api/products/**`, `GET/PUT/DELETE /admin/api/categories/{id}`, `GET/POST/PUT/PATCH/DELETE /admin/api/coupons/**`, `GET/PATCH /admin/api/users/**`) covered by MockMvc integration tests asserting `ROLE_USER` `403`, `ROLE_ADMIN` `200/201/204/409`, and concurrent locking/revocation invariants.
