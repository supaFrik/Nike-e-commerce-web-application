# Mobile Responsiveness & UX/UI Refactor Design

**Date:** 2026-12-05  
**Status:** Draft — Pending User Approval  
**Target Source Repo:** `C:\Users\aDMIN\Documents\02_DuAn\Nike Ecommerce Web Application`  
**E2E Test Repo:** `c:\Users\aDMIN\Documents\Nike Ecommerce Web Application`  
**Baseline:** Official Nike.com (`375x812` mobile & `1440x900` desktop)

---

## 1. Intent & Why

The customer storefront currently suffers from fragmented CSS breakpoints (e.g., `1180px`, `1024px`, `992px`, `960px`, `768px`, `600px`, `576px`, `480px`, `360px`), horizontal overflows on small phones (`/cart` at `320px`, `/checkout` at `320–375px`), clipped controls (`/search` category pills, `/products/list` `1024px` swatches), an intrusive PDP sticky bar covering reviews/footer, and widespread sub-`44px` mobile touch targets.

This refactor aligns the entire customer storefront's responsive behavior with the official **Nike.com** baseline so every shopping step—from landing to checkout—is clean, touch-friendly, overflow-free, and consistent across `320px` to `1440px+`.

---

## 2. Goals, Non-Goals & Anti-Goals

### Goals
- **Zero horizontal overflow (`0px`)** at every viewport from `320px` to `1440px+` across all customer storefront pages.
- **Unified breakpoint architecture** anchored on Nike.com's `960px` (desktop/mobile nav switch), `768px` (tablet), and `480px` (small phone) transitions.
- **Mobile touch targets `>= 44x44px`** for primary buttons, icon buttons, filter chips, size pills, quantity controls, search inputs, and footer accordion triggers on mobile (`<768px`).
- **Nike.com mobile UX parity** for key interactions:
  - Desktop nav & search visible at `1024px` (mobile hamburger activates `<960px`).
  - Smart PDP sticky CTA that hides when the inline CTA or footer is visible (never duplicating or covering reviews/footer).
  - Collapsible mobile footer accordions (`<768px`, first section open by default).
  - Clean mobile Cart, Checkout, PLP, and Search layouts with zero clipped text, prices, or buttons.
- **Zero E2E regressions**: preserve all existing backend routes, controllers, DOM IDs, and Playwright selectors.

### Non-Goals
- Redesigning the Administrator dashboard (`WEB-INF/views/administrator/**`).
- Creating new Spring Boot backend controllers for `/orders`, `/profile`, or `/contact` (flagged in the audit report as separate backend work).
- Changing product pricing, checkout business logic, or visual brand identity.

### Anti-Goals
- Breaking desktop (`1440px`) visual hierarchy or Playwright tests (`auth-flow`, `catalog-cart`, `e2e-user-checkout-flow`).
- Introducing horizontal scrollbars via `100vw` or negative margins without `box-sizing: border-box` / containment.

---

## 3. Approaches Considered

| Approach | Summary | Trade-offs | Decision |
|---|---|---|---|
| **Approach A (Selected)** | **Unified Nike-Baseline Responsive Refactor** — Consolidate conflicting breakpoints around `960 / 768 / 480px`, fix all High & Medium audit defects across storefront pages, and add targeted Nike.com mobile UX patterns (footer accordions, smart PDP sticky CTA, `>=44px` touch targets). | Touches ~9 CSS files + 3 small JS/JSP updates. Best balance of UX polish, maintainability, and low regression risk. | **Picked by user** |
| **Approach B** | Minimal Surgical Bug-Fix Patch — Fix only measured overflows/clipping without unifying breakpoints or adding mobile footer accordions. | Smaller diff, but leaves conflicting `1180/992/960` media queries and overly tall mobile footer. | Rejected |
| **Approach C** | Full Mobile-First CSS Rewrite — Rewrite all storefront stylesheets from scratch using `min-width`. | Cleanest theoretical CSS, but high risk of desktop regressions and unnecessary churn. | Rejected |

---

## 4. Detailed Design by Area

### 4.1 Shared Header & Navigation (`header.css`, `product-list-responsive.css`)
- **Unify nav breakpoint to `max-width: 959px`** (replacing `max-width: 1180px` in `header.css` and `max-width: 992px` in `product-list-responsive.css`).
- At `960px–1180px` (including `1024px` tablet landscape / small laptops):
  - Show `.nav-center`, `.nav-menu` (compact gap `16px–20px`, `white-space: nowrap`), and `.nav-right` (compact `.search-input` width `140–160px`).
  - Keep `.mobile-actions` and `.mobile-menu-btn` hidden at `>=960px`.
- At `<960px`:
  - Show single-tier `60px` header (`16px–24px` gutters), Swoosh left, Search / Bag / Profile / Hamburger right, with every clickable header button/logo given `min-height: 44px; min-width: 44px` hit area.

### 4.2 Shared Footer (`footer.jsp`, `footer.css`, `js.jsp` or inline small script)
- **Desktop (`>=768px`)**: Keep existing 3-column horizontal layout + right location link + bottom legal row.
- **Mobile (`<768px`)**: Match official Nike.com collapsible accordions:
  - Wrap `.nike-footer__title` or make it an interactive accordion toggle button (preserving text & `.nike-footer__title` styling on desktop) with a `+/-` or chevron indicator (`min-height: 52px`, `border-bottom: 1px solid #e5e5e5`).
  - Default state on mobile: **Column 1 (*Tài nguyên*) expanded**, Columns 2 & 3 (*Trợ giúp*, *Công ty*) collapsed.
  - Raise `.nike-footer__link` tap area on mobile (`padding: 10px 0; min-height: 44px; display: inline-flex; align-items: center`).
  - Stack `.nike-footer__legal-links` cleanly with `min-height: 40–44px` tap targets.

### 4.3 Homepage (`index.jsp`, `landing-page-responsive.css`, `hero.css`)
- **Touch targets on mobile**:
  - `.vw-hero-pause-btn`: `min-width: 44px; min-height: 44px`.
  - `.vw-hero-dot`: keep visual `8px` dot inside a `24–32px` hit area or `::after` tap target so dots don't feel cramped while remaining compact visually.
  - `.vw-promo-slide__link`: add vertical padding (`padding: 10px 4px`) for comfortable tapping.
- **Heritage cards (*Nike Moon Shoe*, *Nike Zoom Skylon 11*)**:
  - Inspect why `creator-1-land.png` / `creator-2-land.png` rendered blank/grey (check actual image files & CSS `.vw-editorial-card__img` / `.vw-editorial-card__scrim` rules) and fix styling or asset reference if misconfigured.

### 4.4 Product List Page (`product-list-responsive.css`, `product-list-cards.css`, `product-list-header.css`)
- **Fix `1024px` colorway swatch overflow**:
  - Add `flex-wrap: wrap` or responsive swatch sizing (`28x28px` at `1024–1199px` with `overflow: hidden` / clean wrapping and `max-width: 100%`) on `.product-card` swatch containers so 5+ swatches + `"+1"` never clip at the right edge of `208px` cards.
- **Mobile filter bar & chips (`<768px`)**:
  - Raise `button.mobile-filter-btn` and `.mobile-filter-chip` to `min-height: 44px`.
  - Add subtle right-edge scroll fade mask (`mask-image` or `::after` gradient) on the horizontally scrollable filter chip strip so users immediately see it scrolls.
- **Mobile product grid**:
  - Keep clean 2-col grid at `>=360px` (`gap: 24px 8px` or `12px`, `padding: 0 12px`–`16px`) and 1-col at `<360px` (`320px`).

### 4.5 Product Detail Page (`product-detail-page.js`, `product-detail-responsive.css`, `product-images.css`)
- **Smart Sticky Bottom CTA (matching Nike.com)**:
  - Update the sticky CTA observer in `product-detail-page.js` so `.pdp-sticky-cta-visible` is active **only when**:
    1. Viewport is mobile (`<768px`), AND
    2. The inline `#add-to-cart-button` is **below** the viewport (user hasn't scrolled to it yet) — i.e., `rect.top > window.innerHeight` — so once the user reaches the inline CTA, Reviews, Recommendations, or Footer, the sticky bar cleanly hides and never duplicates CTAs or obscures lower content.
- **Touch targets & thumbnail strip**:
  - `.image-zoom-btn`: `min-width: 44px; min-height: 44px`.
  - Size guide trigger (`"Hướng dẫn chọn kích cỡ"`): `min-height: 44px; display: inline-flex; align-items: center`.
  - Ensure `.thumbnail-strip` / `.thumbnails` uses `max-width: 100%; overflow-x: auto; box-sizing: border-box` so thumbnails stay strictly contained.

### 4.6 Cart / Bag (`cart.css`)
- **Fix `320px` item price & wishlist overflow**:
  - On `<=480px`, switch `.cart-item` layout so image + details use `min-width: 0; flex: 1`, stack `.item-price` cleanly below or wrap `.item-header` (`flex-wrap: wrap; gap: 4px 12px`), and place the quantity/remove/wishlist action bar in a clean full-width flex row (`flex-wrap: wrap; gap: 8px`) with zero horizontal overflow.
- **Mobile touch targets `>=44px`**:
  - `.quantity-btn`, `.action-icon-btn.remove-btn`, `.action-icon-btn.wishlist-btn`: `min-width: 44px; min-height: 44px` on mobile (inside a tidy rounded pill group matching Nike's bag controls).
  - `.carousel-arrow-btn`: `min-width: 44px; min-height: 44px`.
  - `.learn-more-link`, `.pickup-link`, `.back-to-shop`: `min-height: 44px; display: inline-flex; align-items: center`.
- **Summary spacing & VNPay pill**:
  - Add `gap: 12px` between label and value in summary rows so `"Phí vận chuyển dự tính"` and `"Miễn phí"` never touch at `320px`.
  - Give `.vnpay-quick-btn` `height: auto; min-height: 52px; padding: 12px 16px; line-height: 1.3; flex-wrap: wrap` so it wraps gracefully on narrow phones.

### 4.7 Checkout (`checkout.css`)
- **Eliminate `11px` horizontal overflow (`320px–375px`)**:
  - Audit and fix box-sizing, padding, negative margins, and `#applyPromoBtn.promo-box-btn` / `.promo-box-row` (allow `min-width: 0; flex: 1` on `.promo-box-input` and `flex-shrink: 0` or stacked promo row at `<=360px`).
- **Fix CVV helper link overlap**:
  - Reposition `.cvv-help-trigger` (`"Mã bảo mật là gì?"`) below the CVV input (or in a clean flex header above the input) on mobile so it never collides with the floating `"Mã bảo mật (CVV) *"` label.
- **Stack `.nike-checkout-footer` legal links on mobile (`<=640px`)**:
  - Switch `.checkout-footer-right` to `flex-direction: column; align-items: flex-start; gap: 12px` on mobile so legal links never squish into narrow 4-column strips.
- **Mobile touch targets**:
  - `.saved-address-toggle-btn` and `.enter-address-manually-link`: `min-height: 44px; display: inline-flex; align-items: center`.

### 4.8 Search (`/search` — `search.css`)
- **Fix category pill clipping at `320px–375px`**:
  - On `<=767px`, stack the filter bar cleanly into two rows (or give `.category-filters` its own full-width horizontally scrollable rail with `flex: 1 1 100%; overflow-x: auto` and place `button.sort-btn` on a dedicated aligned row/control) so `Tất cả`, `Nam`, `Nữ`, `Trẻ em`, `Unisex` are never hidden behind `Sắp xếp`.
- **Search input touch target**:
  - Raise `.search-page .search-header .search-input` height to `min-height: 44px` on mobile.

### 4.9 Auth (`/login` — `auth-header.css`, `auth-forms.css`)
- Raise mobile touch targets (`<=767px`) for the header logo link, country `<select>`, and privacy/terms buttons to `min-height: 44px`.

---

## 5. Deployment & Verification Plan

1. Apply all edits in `C:\Users\aDMIN\Documents\02_DuAn\Nike Ecommerce Web Application`.
2. Update `scratch/sync_war.py` (if any newly edited files aren't listed in its `file_mapping`) and run it to patch `nike-starter.war`, copy into Docker container `nikeecommercewebapplication-app-1`, and restart.
3. Re-run the live **browser responsiveness check** across `320`, `375`, `430`, `768`, `1024`, `1440px` on all 8 active storefront pages to confirm `0px` horizontal overflow, fixed `1024px` nav, fixed PDP sticky CTA, fixed Cart/Checkout/PLP/Search issues, and working mobile footer accordions.
4. Run the full **Playwright E2E test suite** (`npm test`) in `c:\Users\aDMIN\Documents\Nike Ecommerce Web Application` to confirm zero functional regressions.
