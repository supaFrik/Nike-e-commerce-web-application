# Nike E-Commerce SOLID & Dead-Code Refactoring Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use `superpowers:subagent-driven-development` (recommended) or `superpowers:executing-plans` to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Refactor the Java backend and static JS frontend in `C:\Users\aDMIN\Documents\02_DuAn\Nike Ecommerce Web Application` to strengthen SOLID boundaries, eliminate cross-layer duplication and dead code, and remove 18 unreferenced JS/vendor assets without breaking existing behavior or routes.

**Architecture:** Pragmatic SOLID extraction—introducing cohesive domain/helper collaborators (`ProductInventoryService`, `ProductImageSelector`, `OrderDisplayFormatter`, `ProductFilterSpecificationBuilder`, `VNPayGatewayClient` / protocol helpers) while preserving existing public service method signatures, HTTP/JSP routes, and Flyway schema. Unreferenced JS/vendor bundles (`slick/` + superseded v1 scripts) are deleted, and active JS files loaded alongside `common/runtime.js` share common helpers via `window.NikeRuntime`.

**Tech Stack:** Java 17, Spring Boot 3.2.12, Spring Data JPA, JUnit 5 + Mockito, Maven (`mvn -B verify` with JaCoCo >= 14%), Vanilla JS + JSP.

**Spec:** Agreed via `/grill-me` interview in this session (baseline `mvn -B verify`: 99 tests, 0 failures, JaCoCo passing).

## Global Constraints

- Do NOT modify or revert uncommitted edits in `src/main/webapp/WEB-INF/views/user/cart.jsp`.
- Do NOT alter Flyway migrations (`src/main/resources/db/migration/**`) or DB schema.
- Do NOT change JSP `<script>` tags or DOM IDs/classes/data-attributes used by Playwright E2E or frontend scripts.
- Preserve existing REST/MVC URL mappings and public service method signatures unless explicitly noted.
- Every task must end with `mvn -B verify` passing (0 failures, JaCoCo check passing).

## Review Focus

- `ProductInventoryService` must sum **active** variants only when recalculating stock status, and must NEVER overwrite `DRAFT` or `DISCONTINUED` products to `FEW_LEFT` or `ACTIVE`.
- `CheckoutServiceTest` (`@InjectMocks`) and `CartServiceTest` must keep verifying real stock deduction (`8` remaining), `DISCONTINUED`/`OUT_OF_STOCK` rejection exceptions (`InvalidCheckoutRequestException` vs `InvalidProductStatusException`), and `codOnlyMaintenance` behavior.
- `ProductImageSelector` must preserve null-safe ordering (`isMainForColor == true` first, then `orderIndex` nulls-last) and call `ProductImageUrlResolverUtil.toPublicUrl(...)` consistently across customer and admin views.
- `ProductStylePostService.disapprovePost(...)` must transition to `StylePostStatus.REJECTED` (not `APPROVED`), be `@Transactional`, and inject `ProductImageStorageService` instead of concrete `CloudinaryImageStorageService`.
- `checkout-page.js` is loaded in `checkout.jsp` WITHOUT `layout/js.jsp` / `runtime.js`, so it must remain self-contained and not depend on `window.NikeRuntime`.

---

## File Structure

- **Delete (Java dead stubs/DTOs/exceptions/utils):**
  - `src/main/java/vn/demo/nike/features/auth/service/SignUpService.java`
  - `src/main/java/vn/demo/nike/features/catalog/product/dto/response/ProductCartResponse.java`
  - `src/main/java/vn/demo/nike/features/order/dto/OrderOverviewView.java`
  - `src/main/java/vn/demo/nike/features/user/request/UserCreateRequest.java`
  - `src/main/java/vn/demo/nike/features/checkout/exception/AddressNotFoundException.java`
  - `src/main/java/vn/demo/nike/features/checkout/exception/ShippingMethodNotFoundException.java`
  - `src/main/java/vn/demo/nike/shared/util/CurrencyUtils.java`
- **Create (Java SOLID collaborators + tests):**
  - `src/main/java/vn/demo/nike/features/catalog/product/service/ProductImageSelector.java`
  - `src/main/java/vn/demo/nike/features/order/service/OrderDisplayFormatter.java`
  - `src/main/java/vn/demo/nike/features/catalog/product/service/ProductInventoryService.java`
  - `src/main/java/vn/demo/nike/features/catalog/product/service/ProductFilterSpecificationBuilder.java`
  - `src/test/java/vn/demo/nike/features/catalog/product/service/ProductImageSelectorTest.java`
  - `src/test/java/vn/demo/nike/features/order/service/OrderDisplayFormatterTest.java`
  - `src/test/java/vn/demo/nike/features/catalog/product/service/ProductInventoryServiceTest.java`
  - `src/test/java/vn/demo/nike/features/catalog/product/service/ProductFilterSpecificationBuilderTest.java`
  - `src/test/java/vn/demo/nike/infras/payment/vnpay/service/VNPayPaymentServiceTest.java`
  - `src/test/java/vn/demo/nike/features/catalog/review/service/ProductStylePostServiceTest.java`
- **Modify (Java):**
  - `ProductRepository.java`, `ProductQueryResponseMapper.java`, `ProductListService.java`, `ProductListPageController.java`
  - `CartService.java`, `CheckoutService.java`, `CheckoutPageViewService.java`, `OrderPageViewService.java`
  - `VNPayPaymentService.java`, `AdminProductService.java`, `AdminPageDataService.java`, `AdminOrderService.java`, `AdminCategoryService.java`
  - `HomeService.java`, `ProductStylePostService.java`, `SecurityConfig.java`
  - Existing tests updated for new `@InjectMocks` wiring / `HomeService`: `CheckoutServiceTest.java`, `ProductListServiceTest.java`, `HomeServiceTest.java`, `CheckoutPageViewServiceTest.java`
- **Delete (18 unreferenced JS/vendor files):**
  - `src/main/resources/static/js/admin/components/{sidebarmenu.js,update-button.js}`
  - `src/main/resources/static/js/admin/pages/{admin-product-list.js,edit-product.js,order-management.js,product-add.js}`
  - `src/main/resources/static/js/admin/shell.js`
  - `src/main/resources/static/js/common/url-utils.js`
  - `src/main/resources/static/js/customer/components/{color-options.js,sort-btn.js}`
  - `src/main/resources/static/js/customer/pages/{checkout-payment.js,checkout-shipping.js,checkout-validation.js,product-detail-carousel.js,product.js,section-expand.js}`
  - `src/main/resources/static/slick/{jquery-3.7.1.js,slick.min.js}`
- **Modify (active JS):**
  - `src/main/resources/static/js/common/runtime.js`
  - `src/main/resources/static/js/customer/pages/{cart.js,product-detail-page.js,product-list-filters.js,product-list-infinite.js}`
  - `src/main/resources/static/js/customer/components/wishlist.js`, `src/main/resources/static/js/common/toast.js`
  - `src/main/resources/static/js/admin/pages/product-form.js`

---

### Task 1: Remove Dead Java Stubs, Unused DTOs/Exceptions/Utils & Unused Repository Methods

**Files:**
- Delete:
  - `src/main/java/vn/demo/nike/features/auth/service/SignUpService.java`
  - `src/main/java/vn/demo/nike/features/catalog/product/dto/response/ProductCartResponse.java`
  - `src/main/java/vn/demo/nike/features/order/dto/OrderOverviewView.java`
  - `src/main/java/vn/demo/nike/features/user/request/UserCreateRequest.java`
  - `src/main/java/vn/demo/nike/features/checkout/exception/AddressNotFoundException.java`
  - `src/main/java/vn/demo/nike/features/checkout/exception/ShippingMethodNotFoundException.java`
  - `src/main/java/vn/demo/nike/shared/util/CurrencyUtils.java`
- Modify: `src/main/java/vn/demo/nike/features/catalog/product/repository/ProductRepository.java:121-124`

- [ ] **Step 1: Verify zero remaining references in `src/` before deleting**
  Run `Select-String` across `src/` for all 7 class names and `findAllByCategoryIdOrderByNameAsc` / `findAllByCategoryIdNotOrderByNameAsc`.
- [ ] **Step 2: Delete the 7 dead Java files and remove the 2 unused methods from `ProductRepository.java`**
- [ ] **Step 3: Run `mvn -B verify`**
  Expected: `Tests run: 99, Failures: 0, Errors: 0`, `BUILD SUCCESS`.

---

### Task 2: Extract `ProductImageSelector` & `OrderDisplayFormatter` (DRY + SRP)

**Files:**
- Create: `src/main/java/vn/demo/nike/features/catalog/product/service/ProductImageSelector.java`
- Create: `src/main/java/vn/demo/nike/features/order/service/OrderDisplayFormatter.java`
- Modify:
  - `src/main/java/vn/demo/nike/features/catalog/product/dto/response/ProductQueryResponseMapper.java`
  - `src/main/java/vn/demo/nike/features/catalog/product/service/ProductListService.java`
  - `src/main/java/vn/demo/nike/features/catalog/cart/service/CartService.java`
  - `src/main/java/vn/demo/nike/features/checkout/service/CheckoutPageViewService.java`
  - `src/main/java/vn/demo/nike/features/order/service/OrderPageViewService.java`
  - `src/main/java/vn/demo/nike/features/admin/page/service/AdminPageDataService.java`
  - `src/main/java/vn/demo/nike/features/admin/order/service/AdminOrderService.java`
  - `src/main/java/vn/demo/nike/features/admin/category/service/AdminCategoryService.java`
- Test:
  - `src/test/java/vn/demo/nike/features/catalog/product/service/ProductImageSelectorTest.java`
  - `src/test/java/vn/demo/nike/features/order/service/OrderDisplayFormatterTest.java`

**Interfaces:**
- `ProductImageSelector` (stateless helper class with package/public static methods, zero constructor injection needed so existing `@InjectMocks` unit tests stay intact):
  - `public static List<ProductColor> sortColors(Product product)`
  - `public static String resolveColorMainImage(ProductColor color)`
  - `public static String resolveProductMainImage(Product product)`
  - `public static String resolveProductImageForColorName(Product product, String colorName)`
  - `public static List<String> extractColorHexes(Product product)`
- `OrderDisplayFormatter` (stateless utility class preserving exact customer vs admin Vietnamese display labels):
  - `public static String formatCustomerOrderStatus(OrderStatus status)`
  - `public static String formatAdminOrderStatus(OrderStatus status)`
  - `public static String formatCustomerPaymentMethod(PaymentMethod method)`
  - `public static String formatAdminPaymentMethod(PaymentMethod method)`
  - `public static String formatAdminShippingMethod(ShippingMethod method)`
  - `public static String formatPaymentTransactionStatus(PaymentTransaction tx)`
  - `public static String formatProductStatus(ProductStatus status)`

- [ ] **Step 1: Write unit tests `ProductImageSelectorTest` and `OrderDisplayFormatterTest`**
  Cover: null product/colors/images, `isMainForColor` prioritization over `orderIndex`, fallback to first image ordered by `orderIndex`, matching color name (case-insensitive) with fallback to first color, hex extraction, and all enum/null branches on `OrderDisplayFormatter`.
- [ ] **Step 2: Run targeted tests to confirm red state before implementation**
  Run: `mvn -B -Dtest=ProductImageSelectorTest,OrderDisplayFormatterTest test`
- [ ] **Step 3: Implement `ProductImageSelector` and `OrderDisplayFormatter`**
- [ ] **Step 4: Replace duplicated private image/label helpers in the 8 service/mapper classes**
  Also note in `AdminOrderService.getOrderDetail`: avoid N+1 `productRepository.findById` inside loop by batch-loading `productRepository.findWithColorsAndImagesByIdIn(productIds)` once (matching `OrderPageViewService.buildItems`).
- [ ] **Step 5: Run `mvn -B verify`**
  Expected: All existing 99 tests + new tests pass, `BUILD SUCCESS`.

---

### Task 3: Extract `ProductInventoryService` & Separate `VNPayPaymentService` / `CheckoutService` Concerns (SRP + DIP)

**Files:**
- Create: `src/main/java/vn/demo/nike/features/catalog/product/service/ProductInventoryService.java`
- Modify:
  - `src/main/java/vn/demo/nike/features/catalog/cart/service/CartService.java`
  - `src/main/java/vn/demo/nike/features/checkout/service/CheckoutService.java`
  - `src/main/java/vn/demo/nike/infras/payment/vnpay/service/VNPayPaymentService.java`
  - `src/main/java/vn/demo/nike/features/admin/product/service/AdminProductService.java`
- Test:
  - Create: `src/test/java/vn/demo/nike/features/catalog/product/service/ProductInventoryServiceTest.java`
  - Create: `src/test/java/vn/demo/nike/infras/payment/vnpay/service/VNPayPaymentServiceTest.java`
  - Modify: `src/test/java/vn/demo/nike/features/checkout/CheckoutServiceTest.java` (wire `ProductInventoryService` in `@BeforeEach` using `@Mock ProductVariantRepository` so all 31 checkout tests continue exercising real stock validation/deduction)

**Interfaces:**
- `ProductInventoryService` (`@Service`, `@RequiredArgsConstructor`):
  - `private final ProductVariantRepository productVariantRepository;`
  - `@Value("${app.inventory.low-stock-threshold:10}") private int lowStockThreshold = 10;` (default `10` in field initializer so `new ProductInventoryService(repo)` without Spring injection works cleanly)
  - `public ProductVariant lockAndDeductStock(Long variantId, int quantity, Supplier<? extends RuntimeException> missingOrInvalidException)` — locks variant via `findByIdForUpdate`, validates active/purchasable/stock, deducts stock, and calls `syncProductStatus(product)`
  - `public void validateVariantPurchasable(ProductVariant variant, int requestedQuantity, ...)` — or explicit domain methods:
    - `public ProductVariant deductVariantStockForOrder(Long variantId, int requestedQuantity, Long orderId, OrderStatus currentOrderStatus)` (throws `InvalidOrderStateException` for VNPay IPN settlement)
    - `public ProductVariant deductVariantStockForCheckout(Long variantId, int requestedQuantity)` (throws `InvalidCheckoutRequestException` for Checkout)
    - `public void syncProductStatus(Product product)` (sums active variants' non-null stock; skips `DRAFT` and `DISCONTINUED`; sets `OUT_OF_STOCK` if `<= 0`, `FEW_LEFT` if `<= lowStockThreshold`, `ACTIVE` if currently `OUT_OF_STOCK`/`FEW_LEFT` and `> lowStockThreshold`)
    - `public void updateVariantStock(Product product, ProductVariant variant, int newStock)`

- [ ] **Step 1: Write `ProductInventoryServiceTest` and `VNPayPaymentServiceTest`**
  Cover: active-only stock summation, `OUT_OF_STOCK` at `0`, `FEW_LEFT` at `<= 10`, recovery from `OUT_OF_STOCK`/`FEW_LEFT` to `ACTIVE` when restocked `> 10`, `DRAFT`/`DISCONTINUED` protection, VNPay signature/IPN idempotency/amount validation/success stock deduction delegation.
- [ ] **Step 2: Implement `ProductInventoryService`**
- [ ] **Step 3: Refactor `CheckoutService`, `VNPayPaymentService`, `AdminProductService`, and `CartService`**
  - `CartService`: remove unreachable `OUT_OF_STOCK`/`DISCONTINUED`/`DRAFT` `if` block after `!status.isPurchasable()` (already verified dead by `CartServiceTest`).
  - `CheckoutService`: delegate `deductStock` to `productInventoryService.deductVariantStockForCheckout(...)`, extract cohesive helpers (`calculateShippingCost`, `calculateTotal`), remove unused duplicated product-status logic.
  - `VNPayPaymentService`: reuse shared `VNPAY_DATE_FORMATTER`, delegate `deductStock` to `productInventoryService.deductVariantStockForOrder(...)`, keep protocol/signature/payload helpers crisp and avoid redundant `applyGatewayResult` + setter duplication in `handleIpn`.
  - `AdminProductService`: inject `ProductInventoryService` and delegate stock mutation + `syncProductStatus(product)`.
- [ ] **Step 4: Update `CheckoutServiceTest` `@BeforeEach` to inject `new ProductInventoryService(productVariantRepository)` into `CheckoutService` (and test `AdminProductService` if helpful)**
- [ ] **Step 5: Run `mvn -B verify`**
  Expected: All existing 99 tests + new `ProductInventoryServiceTest` + `VNPayPaymentServiceTest` pass, `BUILD SUCCESS`.

---

### Task 4: Decompose `ProductListService`, Fix `HomeService` Mutable Static, & Fix `ProductStylePostService`

**Files:**
- Create: `src/main/java/vn/demo/nike/features/catalog/product/service/ProductFilterSpecificationBuilder.java`
- Modify:
  - `src/main/java/vn/demo/nike/features/catalog/product/dto/response/ProductQueryResponseMapper.java` (add `toProductListItemView(Product product)` reusing `ProductImageSelector`)
  - `src/main/java/vn/demo/nike/features/catalog/product/service/ProductListService.java`
  - `src/main/java/vn/demo/nike/features/home/service/HomeService.java`
  - `src/main/java/vn/demo/nike/features/catalog/review/service/ProductStylePostService.java`
- Test:
  - Create: `src/test/java/vn/demo/nike/features/catalog/product/service/ProductFilterSpecificationBuilderTest.java`
  - Create: `src/test/java/vn/demo/nike/features/catalog/review/service/ProductStylePostServiceTest.java`
  - Modify: `src/test/java/vn/demo/nike/features/catalog/product/service/ProductListServiceTest.java` (if constructor dependencies change)
  - Modify: `src/test/java/vn/demo/nike/features/home/service/HomeServiceTest.java` (update `HomeService.runningSectionType` static reference)

**Interfaces:**
- `ProductFilterSpecificationBuilder` (`@Component`):
  - `public Specification<Product> build(ProductListService.ProductListFilter filter)`
- `HomeService`:
  - Replace `public static volatile String runningSectionType = "Running Shoes";` with `@Value("${app.home.running-section-type:Running Shoes}") private String runningSectionType = "Running Shoes";`
- `ProductStylePostService`:
  - Remove unused mutable `private Product product;` field
  - Inject `ProductImageStorageService` instead of concrete `CloudinaryImageStorageService`
  - Mark `uploadImg` and `disapprovePost` `@Transactional`; fix `disapprovePost` to set `StylePostStatus.REJECTED` and persist via `productStylePostRepository.save(...)`.

- [ ] **Step 1: Write `ProductFilterSpecificationBuilderTest` and `ProductStylePostServiceTest`**
- [ ] **Step 2: Implement `ProductFilterSpecificationBuilder`, update `ProductQueryResponseMapper` + `ProductListService`, fix `HomeService`, fix `ProductStylePostService`**
- [ ] **Step 3: Update `ProductListServiceTest` and `HomeServiceTest` if needed**
- [ ] **Step 4: Run `mvn -B verify`**
  Expected: All tests pass, `BUILD SUCCESS`.

---

### Task 5: Controller & Exception Cleanup (`ProductListPageController`, `SecurityConfig`, Unused Imports)

**Files:**
- Modify:
  - `src/main/java/vn/demo/nike/features/catalog/product/controller/ProductListPageController.java` (extract shared `buildFilter(...)` method used by both `list` and `listData`)
  - `src/main/java/vn/demo/nike/shared/config/SecurityConfig.java` (remove `/slick/**` matcher once slick bundle is removed in Task 6, or keep paired cleanly)
  - Clean unused imports across modified Java files (`AdminPageDataService.java`, `AdminCategoryService.java`, etc.).

- [ ] **Step 1: Extract `buildFilter(...)` in `ProductListPageController.java` and remove unused imports in touched Java classes**
- [ ] **Step 2: Run `mvn -B verify`**
  Expected: All tests pass, `BUILD SUCCESS`.

---

### Task 6: Delete 18 Unreferenced JS/Vendor Files & Clean Active JS Duplication

**Files:**
- Delete: all 18 unreferenced JS/vendor files listed in File Structure (including `src/main/resources/static/slick/`).
- Modify:
  - `src/main/java/vn/demo/nike/shared/config/SecurityConfig.java` (remove `/slick/**` from permitAll list)
  - `src/main/resources/static/js/common/runtime.js` (expose `window.NikeRuntime = { ctx, csrfHeaders, escapeHtml, resolveImagePath, formatVnd }`)
  - `src/main/resources/static/js/customer/pages/product-detail-page.js` (reuse `window.NikeRuntime`, replace 3 duplicated accordion listeners with `bindAccordionToggle(toggleId, panelId)`)
  - `src/main/resources/static/js/customer/pages/cart.js` (reuse `window.NikeRuntime`, extract shared `isItemUnavailable(item)` helper used in both `applyCartSummary` and `renderCartItems`)
  - `src/main/resources/static/js/customer/pages/product-list-infinite.js`, `src/main/resources/static/js/customer/components/wishlist.js`, `src/main/resources/static/js/common/toast.js`, `src/main/resources/static/js/admin/pages/product-form.js` (reuse `window.NikeRuntime` helpers with safe fallback)
  - `src/main/resources/static/js/customer/pages/checkout-page.js` (keep self-contained since `checkout.jsp` does not load `runtime.js`; remove debug `console.info`)

- [ ] **Step 1: Delete the 18 unreferenced JS/vendor files and remove `/slick/**` from `SecurityConfig.java`**
- [ ] **Step 2: Refactor `runtime.js` and deduplicate active JS modules**
- [ ] **Step 3: Verify no JSP/JS/CSS references broken files (`Select-String` check)**
- [ ] **Step 4: Run `mvn -B verify`**

---

### Task 7: Final Full Verification & Working Tree Audit

- [ ] **Step 1: Confirm `git diff src/main/webapp/WEB-INF/views/user/cart.jsp` matches the original uncommitted deletions untouched**
- [ ] **Step 2: Run full `mvn -B clean verify` and check test count + JaCoCo coverage result**
- [ ] **Step 3: Review `git status` and `git diff --stat` to confirm no stray artifacts or accidental edits**
