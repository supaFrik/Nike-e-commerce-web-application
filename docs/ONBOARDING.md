# Developer Onboarding Guide — Nike E-Commerce Platform

Welcome to the **Nike E-Commerce Platform** engineering team! This comprehensive guide is designed to accelerate your onboarding from cold start to your first production-ready contribution.

---

## 1. Project Overview & Architecture

### High-level Architecture
The application is structured as a **Package-by-Feature Modular Monolith** built on **Spring Boot 3.2.12** and **Java 17**. Rather than splitting by technical layers (e.g., all controllers in one folder, all models in another), code is organized around business domains.

```mermaid
flowchart TB
    subgraph Client["Client Tier"]
        StoreFront["Customer Storefront (JSP + Vanilla JS)"]
        AdminApp["Admin Control Center (Dashboard & Operations)"]
    end

    subgraph App["Application Tier (Spring Boot 3.2.12)"]
        Security["Spring Security (Form Login + JWT + Google OAuth2)"]
        Features["Feature Domains (admin, auth, catalog, checkout, coupon, order, user)"]
        Shared["Shared Tier (config, dto, exception, util)"]
        Infras["Infrastructure Tier (storage, payment, security)"]
    end

    subgraph Data["Data & External Tier"]
        MySQL[("MySQL 8.0 (Flyway V1..V11)")]
        VNPay["VNPay Sandbox Gateway"]
        Cloudinary["Cloudinary Image CDN"]
        SMTP["Mail Server (SMTP)"]
        Prometheus["Prometheus + Grafana (3001)"]
    end

    Client --> Security
    Security --> Features
    Features --> Shared
    Features --> Infras
    Infras --> VNPay
    Infras --> Cloudinary
    Infras --> SMTP
    Features --> MySQL
    App -.-> Prometheus
```

---

## 2. Architecture Layers & Directory Boundaries

| Layer / Directory | Scope & Responsibility | Primary Technologies |
|---|---|---|
| **`vn.demo.nike.features.admin`** | Operational back office: real-time dashboard telemetry, product inventory, category taxonomy inspector, order fulfillment inspector, and coupon administration. | Spring MVC, Spring Data JPA, CSS Design Tokens |
| **`vn.demo.nike.features.catalog`** | Product catalog discovery, category hierarchies, product variants (colors/sizes/SKUs), search indexing, and customer reviews. | JPA Projections, EntityGraph, Spring Data JPA |
| **`vn.demo.nike.features.checkout`** | Shopping cart lifecycle, multi-tier address management, shipping calculation, and order placement. | Session/DB Cart, Optimistic Locking, Transactions |
| **`vn.demo.nike.features.order`** | Order state machine (`PENDING_PAYMENT` -> `PROCESSING` -> `SHIPPING` -> `DELIVERED` / `CANCELLED`), fulfillment tracking. | JPA Lifecycle, Spring Service Transactions |
| **`vn.demo.nike.features.auth`** | Identity management, role-based access control (`ROLE_CUSTOMER`, `ROLE_ADMIN`), Google OAuth2 social login, email signup tokens. | Spring Security 6, Nimbus JWT, OAuth2 Client |
| **`vn.demo.nike.features.coupon`** | Promotional rules, discount computations (percentage / fixed amount), usage limits. | Domain Service, JPA Repositories |
| **`vn.demo.nike.infras`** | Third-party integrations: VNPay payment hashing/IPN, Cloudinary media storage, SMTP notification service. | Apache HttpClient, Cloudinary SDK, JavaMail |
| **`vn.demo.nike.shared`** | Cross-cutting concerns: Global exception handlers, security config, base entities, currency/image formatting utilities. | `@ControllerAdvice`, BaseEntity (`createDate`, `updateDate`) |

---

## 3. Key Concepts & Design Patterns

### 1. Package-by-Feature Isolation
Each business domain under `vn.demo.nike.features.<domain>` is self-contained:
```text
vn.demo.nike.features.category/
├── controller/       # Web & REST API endpoints
├── dto/
│   ├── request/      # Validated input records
│   └── response/     # Output projection records
├── entity/           # JPA entities (@Table, @ManyToOne)
├── repository/       # Spring Data JPA interfaces
└── service/          # Business rules & @Transactional boundaries
```

### 2. Strict Boundary DTOs
- **Rule:** Never leak JPA Entities directly to the View (JSP) or REST API consumers.
- Use Java 17 `record` classes (e.g. `AdminCategoryProductItemResponse`, `ProductListItemView`) to provide deterministic, decoupled, and immutable payloads.

### 3. Data Integrity & Invariants
- **`product.category_id` NOT NULL:** A product can never be orphaned without a valid category. Deleting or removing a product requires explicit reassignment through the Category Inspector.
- **Optimistic Concurrency:** Inventory variants (`ProductVariant`) use `@Version private Long version;` to prevent overselling race conditions during concurrent checkouts.

### 4. Admin UI Architecture (Focused Dialogs & Sheets)
- **Dialogs (`.av2-modal-backdrop`):** Used for single-purpose, focused interactions with 1–4 fields (e.g. Add Category, Reassign Product Category).
- **Sheets (`.av2-drawer-backdrop`):** Slide-in inspection panels (`max-w-2xl`) used for rich contextual drills without losing page state (e.g. Category Product Inspector, Quick Order Inspector).
- **Dedicated Pages:** Complex multi-step or dense data entry (e.g. Create Product, Create Coupon) lives on standalone dedicated pages rather than overcrowded drawers.

---

## 4. Guided Tour: Developer Learning Path

```mermaid
flowchart LR
    D1["Day 1: Setup & Run"] --> D2["Day 2: Customer Flow"]
    D2 --> D3["Day 3: Admin V2"]
    D3 --> D4["Day 4: Checkout & Payment"]
    D4 --> D5["Day 5: First PR"]
```

### Day 1: Environment Setup & Health Verification
1. Clone repository and set up environment:
   ```bash
   cp .env.example .env
   docker compose up -d
   ```
2. Check application logs and health:
   - App: [http://localhost:8080](http://localhost:8080)
   - Health check: [http://localhost:8080/actuator/health](http://localhost:8080/actuator/health)
   - Metrics: [http://localhost:8080/actuator/prometheus](http://localhost:8080/actuator/prometheus)
3. Log into Admin Control Center:
   - URL: [http://localhost:8080/admin](http://localhost:8080/admin)
   - Credentials: `admin@nike.com` / `admin123`

### Day 2: Trace Customer Journey
1. Open the storefront at `/` or `/products/list`.
2. Trace the pagination flow in `ProductController.java` -> `ProductRepository.findProductList()`.
3. Inspect how `ProductImageUrlResolverUtil` maps relative paths to Cloudinary or public asset URLs.
4. Add items to Bag (`/cart`) and inspect user-scoped cart session state.

### Day 3: Explore Admin V2 Back Office
1. Open `/admin` and observe the real-time telemetry:
   - 4 KPI Stat Cards with integrated SVG area sparklines.
   - 8-column Smooth Monotone Bezier Area Chart with hover tooltip (`dashboard.js`).
   - 4-column Fulfillment Status Mix progress indicators.
2. Open `/admin/category/list`:
   - Click any **"X sản phẩm →"** button to open the **Category Product Inspector Sheet** (`max-w-2xl`).
   - Trigger the **Reassign Modal** or **Assign Products Modal** to inspect live category re-balancing.

### Day 4: Deep Dive into Checkout & Payment
1. Trace `CheckoutController.java` and `CheckoutService.java`:
   - Delivery address selection and shipping method calculation.
   - COD order placement vs VNPay Sandbox redirection.
2. Review `VNPayConfig.java` and `VNPayPaymentService.java`:
   - HMAC SHA512 signature hashing.
   - IPN callback verification and order status transition from `PENDING_PAYMENT` to `PROCESSING`.

### Day 5: Making Your First Contribution
1. Create a feature branch:
   ```bash
   git checkout -b feature/your-feature-name
   ```
2. Verify local compilation and test suite:
   ```bash
   mvn clean verify -B
   ```
3. Commit with Conventional Commits format (e.g. `feat(catalog): add size guide modal`).

---

## 5. File Map: Key Files & Their Responsibilities

| File Path | Role | Description |
|---|---|---|
| `vn.demo.nike.features.admin.controller.AdminPageController` | Web Controller | Handles view routing for all admin pages (`/admin`, `/admin/category/list`, etc.) |
| `vn.demo.nike.features.admin.page.service.AdminPageDataService` | API Service | Aggregates operational metrics, 7-day revenue trend, fulfillment SLA, and inventory counts. |
| `vn.demo.nike.features.admin.category.service.AdminCategoryService` | Domain Service | Manages category CRUD, product reassignment, batch product assignment, and data integrity checks. |
| `vn.demo.nike.features.catalog.product.repository.ProductRepository` | Data Access | High-performance catalog queries, custom JPQL projections (`ProductListItemView`), and low-stock counters. |
| `vn.demo.nike.features.checkout.service.CheckoutService` | Core Service | Cart-to-order transformation, address binding, price snapshotting, and stock decrementing. |
| `vn.demo.nike.infras.payment.vnpay.VNPayPaymentService` | Integration | Generates secure payment URLs, computes SHA512 hashes, and processes payment return/IPN webhooks. |
| `src/main/resources/static/js/admin/pages/dashboard.js` | Frontend Controller | Renders real-time SVG sparklines, 8/12 Area Chart with cubic bezier math, and interactive hover tooltips. |
| `src/main/resources/static/js/admin/pages/categories.js` | Frontend Controller | Powers Category Inspector Sheet, product reassignment modal, and search filtering. |

---

## 6. Complexity Hotspots & Safety Guidelines

### 1. Catalog Sorting & 50,000+ SKU Performance
- **Risk:** Unindexed sorting on large catalogs can degrade database performance.
- **Rule:** Always leverage composite indexes (`idx_products_cat_created`, `idx_product_variants_color_size`). Always use JPA Projections (`SELECT new ...`) for catalog lists rather than fetching nested collections.

### 2. Stock Race Conditions & Versioning
- **Risk:** High concurrent checkouts could sell items past zero inventory.
- **Rule:** `ProductVariant` entities are versioned with `@Version`. When updating variant stock in `CheckoutService`, catch `OptimisticLockException` and inform the customer gracefully.

### 3. Payment Webhook Idempotency
- **Risk:** Duplicate IPN calls from payment providers causing multiple balance updates.
- **Rule:** Check payment transaction status before mutating order state. Ignore duplicate success notifications if the order has already moved past `PENDING_PAYMENT`.

### 4. Database Migrations (Flyway)
- **Risk:** Modifying already-executed migration scripts breaks CI/CD checksum validation.
- **Rule:** Never modify existing scripts (`V1__...` through `V11__...`). Always create a new sequential migration script (`V12__...sql`).

---

## 7. Troubleshooting & FAQs

### Q1: Tomcat fails with `Port 8080 is already in use`
- **Fix:** Stop existing Docker containers with `docker compose down` or change `PORT=9090` in your `.env` file when running locally with Maven.

### Q2: Flyway checksum mismatch error on startup
- **Fix:** If working locally in development, repair Flyway history using `mvn flyway:repair` or reset the test database with `docker compose down -v && docker compose up -d mysql-db`.

### Q3: How do I test VNPay sandbox transactions?
- **Fix:** Consult [docs/payment/vnpay-sandbox-test-cards.md](file:///C:/Users/aDMIN/Documents/02_DuAn/Nike%20Ecommerce%20Web%20Application/docs/payment/vnpay-sandbox-test-cards.md) for pre-configured NCB test card numbers and OTP codes.

---
*Questions or blocked? Reach out on GitHub Discussions or ping the core maintainers.*
