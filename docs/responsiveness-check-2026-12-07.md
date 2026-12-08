# Responsiveness Check Report — Nike Direct Admin V2 (Shadcn Inset Redesign)

- **Date:** 2026-12-07
- **Reference Design System:** `https://shadcnuikit.com/dashboard/ecommerce`
- **Mode:** Standard 8-Breakpoint Multi-URL Check (`320, 375, 768, 1024, 1280, 1440, 1920, 2560px` × `900px`)
- **Verified URLs (4 Parallel Browser Subagents):**
  1. `/admin` (4-Row Ecommerce Dashboard + AI Copilot Sheet + Light/Dark Toggle)
  2. `/admin/product/list` + `/admin/product/add` (Inventory Matrix & 2:1 Add Product Form)
  3. `/admin/order/list` + `/admin/order/1` (Unified Divided KPI Strip, Order Inspector Sheet & Delivery Stepper)
  4. `/admin/ai/hitl` + `/admin/ai/kpis`, `/admin/coupons`, `/admin/users` (AI Suite & Growth Pages)

---

## Executive Summary

- **Viewport Horizontal Overflow:** `0px` across all **32** breakpoint/route combinations (`320px` to `2560px`).
- **Critical Issues:** `0`
- **High Issues Found & Patched:** `2`
  1. **`#orderDetailDrawer` retained `aria-hidden="true"` when open** -> Fixed in `admin-drawer.js` (`aria-hidden="false"` on open, `"true"` on close).
  2. **`768px` tablet auto-collapse overridden by persisted desktop `av2-sidebar` state** -> Fixed in `css.jsp`, `components.css`, and `admin-header.js` (`data-sidebar-tablet` isolated from desktop `localStorage`, plus automatic mobile backdrop cleanup on resize `>= 768px`).
- **Medium Issues Found & Patched:**
  - Double `<select>` dropdown carets -> Fixed via `-webkit-appearance: none; -moz-appearance: none; appearance: none;` in `components.css`.
  - Mobile segmented tabs horizontal scrollbar -> Hidden cleanly (`scrollbar-width: none; ::-webkit-scrollbar { display: none; }`).
  - Mobile touch targets `< 44px` on `.av2-btn`, `.av2-page-btn`, `.av2-copy-btn` -> Enforced `min-width: 44px; min-height: 44px;` under `@media (max-width: 767px)`.
  - `Escape` key closing mobile navigation Sheet -> Upgraded to capture-phase `window` keydown listener in `admin-header.js`.
  - `/admin/ai/kpis` topbar breadcrumb double-escaping (`AI KPIs &amp; Eval`) -> Fixed in `ai/kpis.jsp`.

---

## Breakpoint Transition Map

| Transition | From | To | Observed Behavior |
|---|---|---|---|
| **Mobile Off-Canvas Sheet → Tablet `64px` Icon Rail** | `375px` | `768px` | Full-bleed `<main>` (`0px` margin/radius) switches to inset `12px` bordered `<main>` next to `64px` icon rail at `768px`. |
| **KPI Grid / Unified Strip: 1-col → 2×2** | `375px` | `768px` | Reflows cleanly at `640px` (KPI Grid) / `560px` (Order KPI Strip). |
| **Tablet `64px` Icon Rail → Desktop `256px` Inset Sidebar** | `768px` | `1024px` | Full `256px` sidebar + collapsible `Thương mại điện tử` submenu with hairline guide activates at `1024px`. |
| **KPI Grid: 2×2 → 4-col & Dashboard 4-Row Grids** | `1024px` | `1280px` | Row 1 (`4-col`), Row 2 (`50/50`), Row 3 (`3-col`), Row 4 (`7:5`) activate cleanly at `1280px`. |
| **Ultra-Wide Container Cap (`1440px` centered)** | `1440px` | `1920px` / `2560px` | `.av2-content-wrap` caps at `1408px` inner width and centers symmetrically inside the inset `<main>`. |

---

## Per-Route Matrix Summary

| Route | 320px | 375px | 768px | 1024px | 1280px | 1440px | 1920px | 2560px | Dark Mode |
|---|---|---|---|---|---|---|---|---|---|
| **`/admin`** | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS |
| **`/admin/product/list`** | PASS | PASS | PASS (post-fix) | PASS | PASS | PASS | PASS | PASS | PASS |
| **`/admin/order/list`** | PASS | PASS | PASS (post-fix) | PASS | PASS | PASS | PASS | PASS | PASS |
| **`/admin/ai/hitl`** | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS |
| **`/admin/ai/kpis`, `/admin/coupons`, `/admin/users`, `/admin/order/1`, `/admin/product/add`** | — | PASS | — | — | — | PASS | — | — | PASS |

---

## Interactive & Visual Verification Notes
- **Light / Dark Theme Persistence:** Verified `[data-theme="light"]` ↔ `[data-theme="dark"]` toggles cleanly via `#av2ThemeToggleBtn` and persists across reloads and route changes without FOUC.
- **AI Copilot Sheet & Drawers:** `#adminAiCopilotDrawer`, `#orderDetailDrawer`, and mobile sidebar `Sheet` render cleanly with zero page overflow.
- **Zero Console / Network Errors:** `0` HTTP `>= 400` API errors and `0` JS console errors across verified routes.
