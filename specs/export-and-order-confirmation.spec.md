# Feature Specification: Excel Exports & Customer Order Confirmation PDF

**Version:** 1.0.0  
**Status:** Draft (Pending Approval)  
**Target Stack:** Spring Boot 3.2.12 (Java 17), Apache POI (`poi-ooxml` SXSSF streaming), OpenPDF (`com.github.librepdf:openpdf`), JSP + Admin V2 (Shadcn Nova)  
**Production Envelope:** 4GB RAM / 50GB SSD VPS  

---

## 1. Overview & User Value

### Problem Statement
Live browser and codebase audits revealed four reporting and post-purchase gaps:
1. **Admin Product Inventory (`/admin/product/list`)** has no Excel/CSV export or bulk export capability for catalog/SKU reconciliation.
2. **Admin Dashboard (`/admin`)** only supports client-side `.csv` blobs (`Xuất báo cáo` and regional `Xuất`) with no styled multi-sheet `.xlsx` executive workbook synced to backend metrics.
3. **Admin Orders (`/admin/order/list`, `/admin/order/{id}`)** lacks list-level `.xlsx` export and downloadable invoice PDFs (currently `window.print()` HTML injection only).
4. **Customer Order Confirmation (`/orders/{id}`, `/profile?tab=orders`)** provides no downloadable receipt/invoice (`.pdf`) or print action.

### Business Value
- **Operations & Merchandising:** One-click, filter-aware, multi-sheet `.xlsx` exports for products (including variant SKU matrices), orders, and executive KPIs.
- **Customer Trust & Support:** Branded Vietnamese UTF-8 Nike Direct PDF receipts downloadable directly from order detail and order history pages, reducing support tickets.
- **Infrastructure Safety:** Streaming SXSSF generation (`rowAccessWindowSize = 100`) keeps peak JVM memory low enough for a 4GB RAM production server.

---

## 2. Functional Requirements (EARS Format)

### 2.1 Admin Product Excel Export (`/admin/product/list`)
- **FR-PROD-01:** When an authorized staff member (`ADMIN`, `MANAGER`, `SUPPORT`) clicks `Xuất Excel (.xlsx)` on `/admin/product/list`, the system shall call `GET /admin/api/export/products.xlsx` with the currently active status filter, category filter, search query, and optional comma-separated selected `ids` and return an `.xlsx` attachment (`Content-Type: application/vnd.openxmlformats-officedocument.spreadsheetml.sheet`).
- **FR-PROD-02:** The system shall generate a 2-sheet workbook named `nike-direct-products-YYYYMMDD-HHmm.xlsx`:
  - **Sheet 1 (`Tổng quan sản phẩm`):** Product ID, Product Name, Category, Type, Regular Price (VND), Sale Price (VND), Discount %, Total Stock, Status, Color Count, Variant Count.
  - **Sheet 2 (`Chi tiết biến thể SKU`):** Product ID, Product Name, Color Name, Hex Code, Size, SKU, Stock, Active (`Đang bán` / `Tạm ẩn`).
- **FR-PROD-03:** Where one or more row checkboxes are selected on `/admin/product/list`, the system shall export only the selected product IDs and display a badge/label indicating the selected count (e.g., `Xuất Excel (5)`).
- **FR-PROD-04:** The system shall style header rows with bold white text on `#111111` background, freeze the top header row (`createFreezePane(0, 1)`), apply VND integer number formatting (`#,##0 "₫"`), and set explicit column widths (avoiding costly `autoSizeColumn` over large SXSSF datasets).

### 2.2 Admin Dashboard Executive Excel Export (`/admin`)
- **FR-DASH-01:** When an authorized staff member clicks the `Xuất báo cáo` dropdown on `/admin`, the system shall offer `Xuất Excel (.xlsx)` (primary) and `Xuất CSV nhanh` (existing client-side fallback).
- **FR-DASH-02:** When `Xuất Excel (.xlsx)` is selected, the system shall call `GET /admin/api/export/dashboard.xlsx?range={7d|30d|12m}` (and optional `startDate`, `endDate`) and return a 4-sheet workbook named `nike-direct-dashboard-{range}-YYYYMMDD.xlsx`:
  - **Sheet 1 (`Tổng quan KPI`):** Reporting period, Net Revenue, Gross Revenue, AOV, Total Orders, Active/Completed/Cancelled/Pending counts, Fulfillment Rate %, and export timestamp.
  - **Sheet 2 (`Doanh thu theo thời gian`):** Date/bucket label, Order Count, Revenue (VND), AOV (VND).
  - **Sheet 3 (`Doanh thu theo khu vực`):** Province/City, Order Count, Revenue (VND), Revenue Share %.
  - **Sheet 4 (`Đơn hàng & Top sản phẩm`):** Recent/period orders table followed by Top-selling products table (Product ID, Name, Units Sold, Revenue).

### 2.3 Admin Orders Export & Invoice PDF (`/admin/order/list`, `/admin/order/{id}`)
- **FR-ORD-01:** When an authorized staff member clicks `Xuất Excel (.xlsx)` on `/admin/order/list`, the system shall call `GET /admin/api/export/orders.xlsx` with active status filter, search query, and optional selected `ids`, returning a 2-sheet workbook `nike-direct-orders-YYYYMMDD-HHmm.xlsx`:
  - **Sheet 1 (`Danh sách đơn hàng`):** Order Code (`#NK-xxxxxx`), Order Date, Customer Name, Email, Phone, Shipping Address, Payment Method, Payment Status, Order Status, Subtotal, Discount, Shipping Fee, Total (VND).
  - **Sheet 2 (`Chi tiết dòng sản phẩm`):** Order Code, Product ID, Product Name, Color, Size, SKU, Quantity, Unit Price, Line Total.
- **FR-ORD-02:** When an authorized staff member clicks `Tải hóa đơn PDF` on `/admin/order/{id}` (placed beside the existing `In hóa đơn` button), the system shall download a branded PDF invoice from `GET /api/orders/{id}/receipt.pdf` without triggering `window.print()`.

### 2.4 Customer Order Confirmation PDF & Print (`/orders/{id}`, `/profile?tab=orders`)
- **FR-CUST-01:** When an authenticated customer views their own order on `/orders/{id}`, the system shall display a `Tải biên nhận PDF` button (calling `GET /api/orders/{id}/receipt.pdf`) and an `In biên nhận` button (`window.print()` with clean `@media print` stylesheet).
- **FR-CUST-02:** When an authenticated customer views `/profile?tab=orders`, the system shall render a compact `PDF` download action alongside `Xem chi tiết` for each order row.
- **FR-CUST-03:** The system shall generate the receipt PDF using OpenPDF with embedded Vietnamese UTF-8 TrueType fonts (`BeVietnamPro-Regular.ttf` and `BeVietnamPro-Bold.ttf` under `src/main/resources/fonts/`), containing:
  - Header: `NIKE DIRECT VIETNAM` branding, document title (`XÁC NHẬN ĐƠN HÀNG / BIÊN NHẬN ĐIỆN TỬ`), Order Code (`#NK-xxxxxx`), Created Timestamp, Order Status badge text.
  - Customer & Shipping Block: Recipient name, phone, email, full Vietnamese shipping address, payment method (`COD` / `VNPay`) & payment status.
  - Itemized Table: Product Name, Color / Size, SKU, Quantity, Unit Price, Line Total.
  - Totals Block: Subtotal, Coupon/Discount (if applied), Shipping Fee, Grand Total (VND).
  - Footer: Official Nike Direct support note and return policy reminder.

### 2.5 Security, Sanitization & Resource Guardrails
- **FR-SEC-01:** Before writing any string cell to `.xlsx` or `.csv`, the system shall sanitize spreadsheet formula injection by prefixing a single quote (`'`) to any value whose trimmed content starts with `=`, `+`, `-`, `@`, `\t`, or `\r`.
- **FR-SEC-02:** If a non-staff user requests `GET /api/orders/{id}/receipt.pdf` for an order whose `user.id` does not match the authenticated user's ID, then the system shall deny access with HTTP `403 Forbidden` (IDOR protection).
- **FR-SEC-03:** The system shall protect all `/admin/api/export/**` endpoints with `@PreAuthorize("hasAnyRole('ADMIN', 'MANAGER', 'SUPPORT')")`.
- **FR-SEC-04:** If a synchronous `.xlsx` export query exceeds `10,000` primary rows, then the system shall reject the request with HTTP `400 Bad Request` (`EXPORT_LIMIT_EXCEEDED`) and instruct the user to narrow filters.
- **FR-SEC-05:** After streaming any `SXSSFWorkbook` to the HTTP response, the system shall invoke `workbook.dispose()` in a `finally` block to delete temporary POI XML spill files on disk.

---

## 3. Non-Functional Requirements

| Category | Requirement |
|---|---|
| **Performance** | Product export (200 products / ~2,000 variants) shall complete in `< 2.5s`; Dashboard 4-sheet `.xlsx` in `< 2.0s`; Customer PDF receipt in `< 800ms`. |
| **Memory (4GB VPS)** | `SXSSFWorkbook(100)` streaming window shall keep per-export heap overhead `< 32MB`; no full-DOM `XSSFWorkbook` for bulk lists. |
| **Encoding & Locale** | 100% Vietnamese diacritics (`Tiếng Việt có dấu`) verified in both Excel (`.xlsx` UTF-8 XML) and OpenPDF (`BaseFont.IDENTITY_H`, embedded TTF). Zero mojibake (`?` or `Ã`). |
| **Security** | CSRF-safe `GET` downloads with `Cache-Control: no-store, no-cache, must-revalidate`, `X-Content-Type-Options: nosniff`, `Content-Disposition: attachment; filename="..."`, strict RBAC and IDOR checks, and formula-injection sanitization. |
| **Browser UX** | Loading state on export buttons while fetching/downloading; error toast on HTTP `>= 400` without navigating away from the current page. |

---

## 4. Acceptance Criteria (Given / When / Then)

### AC-1: Admin Product 2-Sheet Excel Export with Filters
- **Given** an authenticated `ADMIN` is on `/admin/product/list` with category filter `Nam` and search `"Pegasus"` active (6 matching products),
- **When** they click `Xuất Excel (.xlsx)`,
- **Then** `GET /admin/api/export/products.xlsx?category=Nam&q=Pegasus` returns HTTP `200` with `Content-Type: application/vnd.openxmlformats-officedocument.spreadsheetml.sheet`,
- **And** the downloaded `.xlsx` contains exactly 2 sheets (`Tổng quan sản phẩm` with 6 data rows and `Chi tiết biến thể SKU` with only those 6 products' variants).

### AC-2: Admin Product Selected-Rows Export
- **Given** an authenticated `ADMIN` selects 2 product checkboxes on `/admin/product/list`,
- **When** they click `Xuất Excel (2)`,
- **Then** the downloaded `.xlsx` contains only those 2 products and their variants.

### AC-3: Admin Dashboard 4-Sheet Excel Export
- **Given** an authenticated `ADMIN` is on `/admin` with period `30 ngày` selected,
- **When** they open `Xuất báo cáo` and click `Xuất Excel (.xlsx)`,
- **Then** `GET /admin/api/export/dashboard.xlsx?range=30d` returns HTTP `200` and downloads a valid 4-sheet workbook (`Tổng quan KPI`, `Doanh thu theo thời gian`, `Doanh thu theo khu vực`, `Đơn hàng & Top sản phẩm`) matching on-screen KPI totals.

### AC-4: Admin Order List Excel Export
- **Given** an authenticated `ADMIN` is on `/admin/order/list` with status filter `Chờ thanh toán`,
- **When** they click `Xuất Excel (.xlsx)`,
- **Then** `GET /admin/api/export/orders.xlsx?status=PENDING` returns HTTP `200` with a 2-sheet `.xlsx` (`Danh sách đơn hàng`, `Chi tiết dòng sản phẩm`).

### AC-5: Customer Order Confirmation PDF & IDOR Enforcement
- **Given** an authenticated customer (`customer@nike.com`) views their own order `/orders/2`,
- **When** they click `Tải biên nhận PDF`,
- **Then** `GET /api/orders/2/receipt.pdf` returns HTTP `200` with `Content-Type: application/pdf`, valid `%PDF-` header, and legible Vietnamese characters.
- **And** when another customer requests `GET /api/orders/2/receipt.pdf`, the system returns HTTP `403 Forbidden`.

### AC-6: Formula Injection Neutralization
- **Given** a product or customer shipping address begins with `=HYPERLINK("http://evil")` or `+cmd|' /C calc'!A0`,
- **When** exported to `.xlsx`,
- **Then** the stored cell string is prefixed with `'` and stored as a string cell type (`CellType.STRING`), never a formula cell.

---

## 5. Error Handling Table

| Scenario | HTTP Status | Error Code | System & UI Behavior |
|---|---|---|---|
| Unauthenticated request to `/admin/api/export/**` or `/api/orders/{id}/receipt.pdf` | `401` / `302` | `UNAUTHORIZED` | Redirect to `/login` or JSON 401; UI shows session-expired toast. |
| Customer requests another user's order PDF | `403` | `FORBIDDEN` | Reject with `ErrorResponse(403, "Bạn không có quyền truy cập đơn hàng này.")`. |
| Non-staff requests `/admin/api/export/**` | `403` | `FORBIDDEN` | Blocked by Spring Security `@PreAuthorize`. |
| Order ID not found for PDF receipt | `404` | `ORDER_NOT_FOUND` | Handled by `GlobalExceptionHandler`; UI displays error toast. |
| Export matches `0` rows | `200` | N/A | Returns valid `.xlsx` with styled header rows only (no crash). |
| Export exceeds `10,000` primary rows | `400` | `EXPORT_LIMIT_EXCEEDED` | Returns JSON error; UI toast advises narrowing filters/date range. |
| Font/IO error during PDF/Excel generation | `500` | `EXPORT_GENERATION_FAILED` | Logged with stack trace; temp SXSSF file disposed; UI displays friendly toast. |

---

## 6. Implementation TODO Checklist

### Phase 1: Dependencies & Fonts
- [ ] Add `org.apache.poi:poi-ooxml` (5.3.0) and `com.github.librepdf:openpdf` (2.0.3) to `pom.xml`.
- [ ] Bundle `BeVietnamPro-Regular.ttf` and `BeVietnamPro-Bold.ttf` under `src/main/resources/fonts/` for OpenPDF Vietnamese UTF-8 rendering.

### Phase 2: Shared Export Core (`features/export/`)
- [ ] Create `SpreadsheetSanitizer.java` (formula-injection neutralization + unit tests).
- [ ] Create `ExcelWorkbookFactory.java` (SXSSFWorkbook(100) builder, Nike header/currency/date styles, safe column widths, `dispose()` helper).
- [ ] Create `OrderReceiptPdfService.java` (OpenPDF branded Nike Direct receipt generator with Vietnamese TTF embedding).

### Phase 3: Backend Export Services & Controllers
- [ ] Implement `AdminProductExportService.java` (2-sheet `.xlsx`, filter/search/selected-IDs support, 10k cap).
- [ ] Implement `AdminDashboardExportService.java` (4-sheet `.xlsx` reusing existing dashboard analytics queries).
- [ ] Implement `AdminOrderExportService.java` (2-sheet `.xlsx`, status/search/selected-IDs support, 10k cap).
- [ ] Create `AdminExportController.java` (`GET /admin/api/export/products.xlsx`, `/dashboard.xlsx`, `/orders.xlsx`) with `@PreAuthorize("hasAnyRole('ADMIN','MANAGER','SUPPORT')")`.
- [ ] Create `OrderReceiptController.java` (`GET /api/orders/{id}/receipt.pdf`) with owner/staff IDOR check.
- [ ] Update `SecurityConfig.java` if any path rules need explicit alignment.

### Phase 4: Frontend UI Integration
- [ ] `/admin/product/list` (`product/list.jsp` + `product-list.js`): Add `Xuất Excel (.xlsx)` button (shows selected count when checkboxes checked, respects active filters/search).
- [ ] `/admin` (`dashboard.jsp` + dashboard JS): Upgrade `Xuất báo cáo` to dropdown (`Xuất Excel (.xlsx)` + `Xuất CSV nhanh`) synced to active period.
- [ ] `/admin/order/list` & `/admin/order/{id}` (`order/list.jsp`, `order-list.js`, `order/detail.jsp`): Add `Xuất Excel (.xlsx)` on list and `Tải hóa đơn PDF` beside `In hóa đơn` on detail.
- [ ] `/orders/{id}` & `/profile?tab=orders` (customer JSPs + `@media print` CSS): Add `Tải biên nhận PDF` & `In biên nhận` buttons on `/orders/{id}` and quick PDF icon in order history.

### Phase 5: Automated & Live Browser Verification
- [ ] Add unit tests: `SpreadsheetSanitizerTest`, `AdminProductExportServiceTest`, `OrderReceiptPdfServiceTest` (verify `.xlsx` sheet names/counts, formula neutralization, valid `%PDF-` bytes, IDOR 403).
- [ ] Rebuild `app` container via `docker-compose.local.yml`.
- [ ] Run `/browser` E2E verification across `/admin/product/list`, `/admin`, `/admin/order/list`, `/admin/order/11`, `/orders/2`, and `/profile?tab=orders` (confirm real `.xlsx` and `.pdf` downloads, Vietnamese UTF-8 text, 0 console/500 errors, and IDOR 403).
