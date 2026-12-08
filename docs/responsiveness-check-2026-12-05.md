# Responsiveness Check Report — Nike E-Commerce Web Application

**Date:** 2026-12-05  
**Target URL:** `http://127.0.0.1:8080`  
**Baseline Reference:** Official Nike website (`https://www.nike.com`, inspected at `375x812` mobile and `1440x900` desktop)  
**Breakpoints Tested:** `320px`, `375px`, `430px`, `768px`, `1024px`, `1440px`  
**Scope:** Full Customer Storefront (11 routes audited; 8 active, 3 returned HTTP 404)

---

## 1. Official Nike.com Baseline Summary

| Area | Mobile (`<960px`) | Desktop (`>=960px` / `1440px`) |
|---|---|---|
| **Header & Nav** | `60px` single-tier white bar (`24px` gutters); Swoosh left, 4 icon buttons right (Search, Sign In, Bag, Menu); `320px` right slide-in drawer with `45px` category rows | `36px` utility bar (`#F5F5F5`, `48px` gutters) + `60px` main nav (`48px` gutters), centered text menu, pill search input + Favourites + Bag |
| **Home** | Full-bleed hero with above-the-fold white pill CTA; `24px` outer gutters; horizontal carousels (`12px` gap) | `48px` outer gutters; `~2:1` full-bleed hero; multi-column editorial cards & carousels |
| **Product List (PLP)** | Horizontal category strip (`40px`); sticky filter/sort bar; edge-to-edge 2-col grid (`6px` gap, 1:1 images); full-screen filter modal with 50/50 sticky Clear/Apply footer | Persistent `260px` left filter rail; 3-col product grid (`16px` col gap, `49px` row gap, 1:1 images) |
| **Product Detail (PDP)** | Title/category/price above 4:5 swipeable gallery; 3-col `48px` size grid (`7px` gap); `60px` full-width pill CTAs; smart sticky Add to Bag bar; `84px` collapsible accordions | 2-col layout (sticky gallery left, details/sizes/CTAs right) |
| **Footer** | `24px` gutters; `72px` collapsible accordions (*Resources* open by default, others collapsed); stacked sub-footer legal links | 4-column horizontal layout (`48px` gutters) + right location link + horizontal legal bar |

---

## 2. Storefront Findings by Page & Severity

### Shared Layout (Header & Footer)
- **[High] Desktop navigation withheld through `1024px`** (`header.css:661` `@media (max-width: 1180px)`):
  - At `768px` and `1024px`, `.nav-center`, `.nav-menu`, and `.nav-right` are hidden while `button.mobile-menu-btn` remains visible. Tablet landscape & small-laptop users (`1024px`) are forced into the mobile hamburger drawer instead of seeing desktop navigation (Nike.com switches at `960px`).
- **[Medium] Mobile footer renders all 3 columns fully expanded** (`footer.css`, `footer.jsp`):
  - Unlike Nike.com's collapsible accordions, all 19 footer links stack vertically on mobile, creating excessive scroll length, with `.nike-footer__link` height at `20px` (`<44px`).
- **[Medium] Mobile header touch targets `<44px`**:
  - `header a.logo` measures `40x19px` (`320px`) / `45x19px` (`375–430px`).

### Homepage (`/`)
- **[Medium] Heritage section cards appear blank/grey** (`index.jsp:454-478`):
  - Under *"Phong cách sáng tạo. Cảm hứng di sản."*, *Nike Moon Shoe* and *Nike Zoom Skylon 11* render visually blank/grey boxes without clear shoe imagery.
- **[Medium] Mobile interactive targets `<44px`** (`320px`, `375px`, `430px`):
  - `.vw-hero-dot` (`6x6px`–`7x7px`), `.vw-hero-pause-btn` (`32x32px`), `.vw-promo-slide__link` (`76x18px`).
- **[Pass]** `0px` horizontal overflow; hero headline & primary CTA visible above the fold at all 6 widths; mobile nav drawer opens cleanly.

### Product List (`/products/list`)
- **[High] Colorway swatch row clips/overflows inside `1024px` 3-column cards** (`product-list-responsive.css`, `product-list-cards.css`):
  - With the `240px` sidebar open at `1024px`, cards shrink to `208px` wide; cards with 5+ colorway swatches + `"+1"` clip past the card's right edge.
- **[Medium] Mobile filter controls & swatches `<44px`** (`320px`, `375px`):
  - `button.mobile-filter-btn` (`42x42px`), `.mobile-filter-chip` (`42px` height, horizontal strip lacks clear scroll-fade cue), colorway swatch buttons (`36x36px`).
- **[Pass]** `0px` document overflow; clean `1 -> 2 -> 3` column progression; filter drawer opens cleanly at `375px`.

### Product Detail (`/product-detail?id=20427`)
- **[High] Sticky bottom CTA stays visible over inline CTAs, reviews, and footer** (`product-detail-page.js:290-301`, `product-detail-responsive.css`):
  - `IntersectionObserver` only toggles `.pdp-sticky-cta-visible` on `!inlineAddBtn.isIntersecting`, so once scrolled past the inline CTA into Reviews or Footer, the sticky `"Thêm vào giỏ hàng"` bar re-appears and obscures lower content.
- **[Medium] Mobile targets `<44px` & thumbnail strip**:
  - `.image-zoom-btn` (`40x40px`), `"Hướng dẫn chọn kích cỡ"` button (`210x24px`).
- **[Pass]** `0px` document overflow; 3-col size grid; `58–62px` primary CTAs.

### Cart / Bag (`/cart` — authenticated)
- **[High] Item price & wishlist button overflow/clip at `320px`** (`cart.css`):
  - `.item-price` overflows right edge by **26px** (clipped to `"2,"`); `.action-icon-btn.wishlist-btn` overflows by **2px** off-screen, creating an inner horizontal scrollbar.
- **[High] Mobile touch targets `<44px`** (`320px`, `375px`):
  - `.quantity-btn` (`20x20px`), `.action-icon-btn.remove-btn` (`13x32px`), `.action-icon-btn.wishlist-btn` (`15x32px`), `.carousel-arrow-btn` (`36x36px`), `.learn-more-link` / `.pickup-link` (`36px`).
- **[Medium] Summary row & VNPay pill wrapping at `320px`**:
  - `"Phí vận chuyển dự tính"` and `"Miễn phí"` touch with `0px` gap; `"Thanh toán nhanh qua VNPay QR"` wraps tightly inside a constrained pill height.
- **[Medium] Primary `"Thanh toán"` CTA below fold on `<=768px`** (`y=1307–1616px`).

### Checkout (`/checkout` — authenticated)
- **[High] Horizontal page overflow (`11px`) at `320px` and `375px`** (`checkout.css`):
  - `scrollWidth > clientWidth` by `11px`; `#applyPromoBtn.promo-box-btn` overflows right edge at `320px`.
- **[Medium] CVV helper link overlaps floating label & cramped 4-col footer** (`checkout.css`):
  - `"Mã bảo mật là gì?"` (`.cvv-help-trigger`) sits directly over the CVV input top border opposite the floating label.
  - `.nike-checkout-footer` keeps 4 legal links side-by-side at `375px`, forcing narrow multi-line wrapping.
- **[Medium] Mobile touch targets `<44px`**:
  - `.saved-address-toggle-btn` (`34px`), `.enter-address-manually-link` (`16px`).

### Search (`/search?q=Air`)
- **[High] Category filter pills clipped behind/beside `Sắp xếp` button at `320px` & `375px`** (`search.css`):
  - `Nữ`, `Trẻ em`, and `Unisex` are clipped by the pinned `button.sort-btn` without a clean scroll container or row break.
- **[Medium] Search input height `<44px`**:
  - `input.search-input` measures `38.4px` height on mobile.

### Favourites (`/favourites`) & Auth (`/login`)
- **[Medium] Auth mobile touch targets `<44px`**:
  - Header logo (`96x28px`), country `<select>` (`65x24px`), privacy/terms buttons (`21px` height).
- **[Pass]** `0px` horizontal overflow across all widths; clean form and empty-state layouts.

### Broken Routes Discovered (Backend Info)
- **[Critical — Out of CSS/UX Scope]** `/orders`, `/profile`, and `/contact` return **HTTP 404** even when authenticated, despite being linked from `header.jsp` and `footer.jsp` (`OrderPageController` only maps `/orders/{id}`; no controller maps `/profile` or `/contact`). The 404 page itself is responsive (`0px` overflow, `>=44px` CTAs).

---

## 3. Transition Map (Current vs. Target Nike Baseline)

| Element | Current Switch | Issue | Target (Nike.com Baseline) |
|---|---|---|---|
| **Desktop Nav -> Mobile Hamburger** | `1180px` (`header.css`) & `992px` (`product-list-responsive.css`) | Conflicting rules; hides desktop nav at `1024px` | Unified **`960px`** (`max-width: 959px` mobile, `>=960px` desktop) |
| **PLP Sidebar + Grid** | `1024px` (3-col + 240px sidebar -> `208px` cards) | Swatches clip at `1024px` | Keep 3-col at `>=1024px` with compact responsive swatches / wrap, 2-col at `375–1023px`, 1-col `<360px` |
| **Footer Columns** | 3-col -> 2-col (`768px`) -> 1-col (`480px`) | All links expanded on mobile | 3-col desktop (`>=960px`), **collapsible accordions** `<768px` (1st open) |
| **PDP Sticky CTA** | Always shown whenever inline CTA not in view | Covers reviews & footer | Shown **only** while scrolled above inline CTA (hidden when inline CTA or footer visible) |
