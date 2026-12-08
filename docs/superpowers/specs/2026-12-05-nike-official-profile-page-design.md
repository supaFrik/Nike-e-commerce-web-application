# Nike Official Member Profile Page & PDP Swatch Fix — Design Specification

**Date:** 2026-12-05  
**Status:** Draft — Pending User Approval  
**Target Source Repo:** `C:\Users\aDMIN\Documents\02_DuAn\Nike Ecommerce Web Application`  
**Visual Baseline:** Official Nike Membership & Member Profile (`https://www.nike.com/vn/membership`, inspected at `1440x900` and `375x812`)

---

## 1. Intent & Why

Clicking the authenticated user menu (`Xin Chào, Customer Nike` -> `/profile`) or footer order links (`/orders`) currently returns **HTTP 404**, even though `WEB-INF/views/user/profile.jsp`, `css/customer/profile/*`, `images/member/*`, and `users.first_name / last_name / date_of_birth` already exist in the codebase. Additionally, the Product Detail page (`product-detail?id=20430`) stretches single/mobile colorway thumbnail buttons into wide horizontal strips.

This project builds a complete, mobile-responsive **Nike Official Member Profile Hub** at `/profile` (with `/orders` aliased to `/profile?tab=orders`) and fixes the PDP color swatch aspect ratio bug.

---

## 2. Goals & Scope

### Goals
1. **Unified Nike Member Hub (`/profile?tab=profile|inbox|orders|settings`)**:
   - **Profile Header**: Circular member avatar (with user initials fallback), Display Name (`user.getDisplayName()`), and *"Thành viên Nike từ [Tháng/Năm]"* (derived from `user.getCreateDate()`).
   - **Sticky/Horizontal Sub-Nav Bar**: `Hồ sơ` (`profile`), `Hộp thư` (`inbox`), `Đơn hàng` (`orders`), `Yêu thích` (links directly to `/favourites`), `Cài đặt` (`settings`) — horizontal scrollable with `>=44px` tap targets on mobile.
   - **Tab 1 — Hồ sơ (`profile`)**:
     - **Sở thích (Interests)**: Category filter tabs (`Tất cả`, `Thể thao`, `Sản phẩm`, `Đội`, `Vận động viên`, `Thành phố`) + interactive **Chỉnh sửa (Edit Interests)** modal with Nike-curated options (Running, Basketball, Football, Training, Air Force 1, Air Jordan, Pegasus, Dunk, etc.), persisted per-user in `localStorage`.
     - **Yêu thích (Favourites preview)**: Live carousel synced with the user's wishlist (`localStorage` / `window.NikeWishlist` + fallback recommended products from DB) with link to `/favourites`.
     - **Quyền lợi thành viên (Member Benefits)**: Nike.com **4:5 portrait** card carousel (`12px` gap, 3 cards + peek on desktop, 1 card + peek on mobile) using existing `images/member/member-home-carousel-1..5.jpg`, bottom-left white copy + `36px` white pill CTAs (*Sản phẩm thành viên*, *Nike By You*, *Ưu đãi thành viên*, *Trải nghiệm độc quyền*).
     - **Kết nối qua Nike Apps**: 3-column desktop / 1-column mobile grid (*Nike App*, *Nike Run Club*, *Nike Training Club*) with centered rounded-square badges and underlined `Khám phá` links.
   - **Tab 2 — Hộp thư (`inbox`)**:
     - Dynamically generated from the user's real order status updates (linking to `/orders/{id}`) + Nike Member welcome & exclusive benefit messages, with unread/read filter pills and mark-as-read state.
   - **Tab 3 — Đơn hàng (`orders`)**:
     - Backed by MySQL `OrderRepository.findAllByUser_IdOrderByCreateDateDesc(userId)`.
     - Displays order code (`#NK-...`), date, status badge, item thumbnails/count, formatted total (`₫`), and `"Xem chi tiết"` CTA linking directly to existing `/orders/{id}`! Clean empty state with `"Khám phá sản phẩm"` CTA when no orders exist.
     - Also map `GET /orders` -> `redirect:/profile?tab=orders` in `OrderPageController`, eliminating the footer 404!
   - **Tab 4 — Cài đặt tài khoản (`settings`)**:
     - Backed by MySQL `UserRepository` & `AddressRepository` via `POST /api/profile/details`, `POST /api/profile/address`, and `POST /api/profile/password` (with CSRF token support and inline validation + toast feedback):
       - **Thông tin tài khoản**: Edit `firstName`, `lastName`, `dateOfBirth` (email displayed read-only).
       - **Địa chỉ giao hàng mặc định**: Edit/save primary `Address` (`recipientName`, `phone`, `line1`, `city`, `province`, `postalCode`).
       - **Đổi mật khẩu**: Verify current password via `PasswordEncoder.matches`, validate new password (`>=8` chars), and persist encoded password.
2. **PDP Color Swatch Image Bug Fix (`product-info.css`)**:
   - Fix `.color-options-grid` and `.color-btn` below `960px` so color thumbnails remain crisp square (`76x76px` or `aspect-ratio: 1 / 1; max-width: 86px`) instead of stretching to `width: 100%; height: 86px`.
3. **Full Responsive Polish (`320`, `375`, `768`, `1024`, `1440px`)**:
   - `48px` desktop / `24px` mobile gutters, `0px` horizontal overflow, `>=44px` mobile touch targets.

### Non-Goals
- Adding Flyway DB migrations (`V16+`) — zero schema migration risk.
- Modifying Admin user management views.

---

## 3. Architecture & Approaches

- **Selected Approach (Single Sensible Path): Spring MVC Page + JSON REST API on Existing `User`/`Address`/`Order` Entities**
  - `ProfilePageController` (`GET /profile`, `@RequestParam(defaultValue = "profile") String tab`): Loads `User`, primary `Address`, user's `List<Order>`, and recommended/featured products for the Favourites fallback, rendering `user/profile.jsp`.
  - `ProfileApiController` (`@RequestMapping("/api/profile")`): Handles `PUT/POST /details`, `/address`, and `/password` for the authenticated `CurrentUserProvider.getCurrentUserId()`, returning clean JSON `{ success, message, user }`.
  - `OrderPageController`: Adds `@GetMapping({"", "/"})` redirecting to `/profile?tab=orders`.
  - `OrderRepository`: Adds `@EntityGraph(attributePaths = "items") List<Order> findAllByUser_IdOrderByCreateDateDesc(Long userId)`.
  - **Why alternatives don't fit**:
    - *Full multi-page controllers (`/profile/inbox`, `/profile/settings`, `/orders`)* would duplicate header/sub-nav JSP templates and increase maintenance without UX benefit over URL-synced `?tab=` routing.
    - *Adding Flyway V16 for Interests/Inbox* adds schema migration risk for secondary UI personalization when `localStorage` + dynamic order notifications deliver instant UX with zero DB risk.

---

## 4. Verification Plan

1. Compile and package with Maven (`mvn package -DskipTests`) in `C:\Users\aDMIN\Documents\02_DuAn\Nike Ecommerce Web Application`.
2. Deploy updated `target/nike-starter.war` to Docker container `nikeecommercewebapplication-app-1` and restart.
3. Verify in the live browser at `375px`, `768px`, and `1440px`:
   - `GET /profile` (all 4 tabs: Hồ sơ, Hộp thư, Đơn hàng, Cài đặt), interactive Interests edit modal, real Account Settings save + reload persistence, `GET /orders` redirect -> `/profile?tab=orders`, `0px` horizontal overflow, `>=44px` mobile touch targets.
   - `GET /product-detail?id=20430` at `375px` & `1440px`: verify `"Chọn màu Multi-Colour/Black"` swatch renders as a crisp square thumbnail with zero stretching.
