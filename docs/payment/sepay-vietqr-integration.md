# SePay VietQR & Webhook Integration

> Architectural rationale and rejected alternatives are recorded in [ADR-001](../decisions/001-sepay-vietqr-webhook-integration.md).

## 1. Overview

This feature adds domestic bank-transfer checkout using VietQR images and SePay webhooks, isolated from the existing VNPay integration.

### End-to-End Flow
1. Authenticated shopper selects **Chuyển khoản VietQR (SePay)** (`paymentMethod = SEPAY`) on `/checkout` and submits `POST /api/checkout`.
2. `CheckoutService` creates an `Order` in `PENDING_PAYMENT` with `paymentRequired = true` (stock is not deducted and cart is not cleared yet).
3. Frontend calls `GET /api/payments/sepay/orders/{orderId}/qr` to render the VietQR image and bank transfer details, then polls `GET /api/payments/sepay/orders/{orderId}/status` every 3 seconds.
4. Customer (or `sepay sandbox simulate` in dev mode) sends the transfer with payment code `DH000xxx`.
5. SePay sends `POST /api/webhooks/sepay` signed with HMAC-SHA256.
6. `SepayWebhookController` verifies the signature; `SepayWebhookService` deduplicates on `sepay_id`, matches the order by `code` and exact `transferAmount`, deducts variant stock, clears purchased cart items, updates the order to `PROCESSING`, records both `PaymentTransaction` and `SepayWebhookEvent`, and returns `200 {"success": true}`.
7. Next polling tick receives `paid: true` and redirects the shopper to `/orders/{orderId}`.

## 2. Module Layout

```text
vn.demo.nike.infras.payment
├── common
│   ├── entity/PaymentTransaction.java
│   ├── enums/{PaymentMethod, PaymentProvider, PaymentStatus}.java
│   ├── exception/InvalidPaymentMethodException.java
│   └── repository/PaymentTransactionRepository.java
├── vnpay
│   └── (VNPay-only config, controller, dto, exception, service)
└── sepay
    ├── config/SepayProperties.java
    ├── controller/{SepayPaymentController, SepayWebhookController}.java
    ├── dto/{SepayQrResponse, SepayStatusResponse, SepayWebhookPayload}.java
    ├── entity/SepayWebhookEvent.java
    ├── repository/SepayWebhookEventRepository.java
    └── service/{SepayPaymentService, SepayWebhookService}.java
```

Frontend touchpoints:
- `src/main/webapp/WEB-INF/views/user/checkout.jsp`
- `src/main/resources/static/js/customer/pages/checkout-page.js`
- `src/main/resources/static/css/customer/checkout/checkout.css`

## 3. Database Schema

Flyway migration: `src/main/resources/db/migration/V25__add_sepay_payment_method.sql`

Table `sepay_webhook_event`:
- `id` (`BIGINT PK AUTO_INCREMENT`)
- `sepay_id` (`BIGINT UNIQUE NOT NULL`): SePay transaction ID used for idempotency across retries and replays.
- `order_id` (`BIGINT NULL`): Matched order ID when identifiable.
- `code` (`VARCHAR(50) NULL`): Payment code extracted by SePay (e.g., `DH000042`).
- `reference_code` (`VARCHAR(100) NULL`): Bank reference string (may be alphanumeric or absent depending on bank).
- `transfer_amount` (`DECIMAL(15,2) NOT NULL`): Transfer amount in VND.
- `verdict` (`BOOLEAN NOT NULL`): Stored payment verification verdict returned on duplicate `sepay_id` replays.
- `raw_payload` (`LONGTEXT NULL`): Raw webhook body for audit/debugging (never written to application logs).
- `created_at` (`DATETIME(6) NOT NULL`)

## 4. API Contracts

### `GET /api/payments/sepay/orders/{orderId}/qr`
- **Auth**: Authenticated user session; verifies `order.user.id == currentUserId`, `paymentMethod == SEPAY`, and `orderStatus == PENDING_PAYMENT`.
- **Response (`200 OK`)**:
  ```json
  {
    "orderId": 42,
    "paymentCode": "DH000042",
    "amount": 2500000.00,
    "bankCode": "ACB",
    "accountNumber": "0000000002",
    "qrUrl": "https://vietqr.app/img?acc=0000000002&bank=ACB&amount=2500000&des=DH000042&template=compact",
    "orderStatus": "PENDING_PAYMENT"
  }
  ```

### `GET /api/payments/sepay/orders/{orderId}/status`
- **Auth**: Authenticated user session; verifies order ownership and `paymentMethod == SEPAY`. Returns no PII.
- **Response (`200 OK`)**:
  ```json
  {
    "orderId": 42,
    "orderStatus": "PROCESSING",
    "amount": 2500000.00,
    "paid": true
  }
  ```

### `POST /api/webhooks/sepay`
- **Security**: Public endpoint (`permitAll()`, CSRF ignored in `SecurityConfig`). Authenticated exclusively via HMAC-SHA256 headers:
  - `X-SePay-Timestamp`: Unix epoch seconds; rejected if drift exceeds `300` seconds.
  - `X-SePay-Signature`: `sha256=<lowercase_hex>` of HMAC-SHA256(`webhookSecret`, `"{timestamp}.{rawBody}"`), compared in constant time.
- **Responses**:
  - `401 Unauthorized`: Empty configured secret, missing/expired timestamp, or invalid signature.
  - `200 OK` `{"success": true}`: Transfer verified and order transitioned from `PENDING_PAYMENT` to `PROCESSING` (or duplicate `sepay_id` whose original verdict was `true`).
  - `200 OK` `{"success": false}`: Stored for review without triggering SePay retries (non-`in` transfer, wrong account, missing/unrecognized `code`, amount mismatch, or order not in `PENDING_PAYMENT`).
  - `500 Internal Server Error`: Unhandled database/infrastructure failure so SePay retries according to its retry schedule.

## 5. Configuration

Mapped in `src/main/resources/application.properties` (`SepayProperties`, prefix `payment.sepay`):

```properties
payment.sepay.bank-code=${SEPAY_BANK_CODE:}
payment.sepay.account-number=${SEPAY_ACCOUNT_NUMBER:}
payment.sepay.payment-prefix=${SEPAY_PAYMENT_PREFIX:DH}
payment.sepay.webhook-secret=${SEPAY_WEBHOOK_SECRET:}
```

Notes:
- Keep `SEPAY_WEBHOOK_SECRET` in `.env` / secret manager only; never commit or log it.
- To enable online payment methods in checkout UI and `CheckoutService`, set `app.payment.cod-only-maintenance=false`.
- Default application port in `application.properties` is `${PORT:9090}`.

## 6. Local Sandbox Testing Runbook (Todo 7)

### Prerequisites
1. Logged into `sepay` CLI (`sepay auth status`), sandbox bank account created (`sepay bank-account list`), paycode structure `DH` with `NumberOnly` length `6..6` active (`sepay paycode list`), and sandbox HMAC webhook created with `--listen-only --event-type in --auth-type hmac --verify-payment`.
2. `.env` populated with `SEPAY_BANK_CODE`, `SEPAY_ACCOUNT_NUMBER`, `SEPAY_PAYMENT_PREFIX=DH`, `SEPAY_WEBHOOK_SECRET`.
3. `app.payment.cod-only-maintenance=false` while testing checkout.

### Step-by-Step Test
1. Start the Spring Boot app (check actual port, default `9090`):
   ```powershell
   mvn spring-boot:run "-Dspring-boot.run.profiles=local"
   ```
2. In a second terminal, forward sandbox webhooks to localhost (replace `9090` if running on a different port):
   ```powershell
   sepay webhook listen --forward localhost:9090/api/webhooks/sepay --print
   ```
   Confirm `Listening for ...` appears and the sandbox account is not skipped by filters.
3. On the website, add a product to cart, go to `/checkout`, select **Chuyển khoản VietQR (SePay)**, and click **Thanh toán chuyển khoản VietQR**. Note the displayed `paymentCode` (e.g. `DH000042`) and exact integer `amount`.
4. Trigger a simulated payment (use your ACB bank account xid from `sepay bank-account list`):
   ```powershell
   sepay sandbox simulate payment_in --bank-account <ACB_BANK_ACCOUNT_XID> --amount <ORDER_TOTAL_INT> --code DH000042
   ```
5. Verify expected results:
   - `sepay webhook listen` logs HTTP `200` with `{"success":true}`.
   - Checkout page redirects automatically to `/orders/42` within ~3 seconds.
   - Database shows `orders.order_status = 'PROCESSING'`, one `sepay_webhook_event` row with `verdict = 1`, and one `payment_transaction` row with `provider = 'SEPAY'`, `status = 'SUCCESS'`.

### Negative / Edge-Case Tests
- **Wrong amount**: Create another `SEPAY` order, run `sepay sandbox simulate payment_in --bank-account <XID> --amount 1000 --code <CODE>`. Expect `200 {"success":false}`, order stays `PENDING_PAYMENT`, event stored with `verdict = 0`.
- **Duplicate replay**: Replay a previously verified transaction via `sepay webhook replay <transaction-id> --webhook <webhook-xid>`. Expect `200 {"success":true}`, no duplicate stock deduction, no second `sepay_webhook_event` row.
- **Invalid HMAC signature**: Send a manual `POST http://localhost:9090/api/webhooks/sepay` with dummy `X-SePay-Timestamp` and `X-SePay-Signature`. Expect `401 Unauthorized`.

## 7. Go-Live Checklist (Future)
1. Link the real receiving bank account in `my.sepay.vn` (Test mode resources do not carry over).
2. Re-create the payment code structure on Live (**Công ty → Cấu hình chung → Cấu trúc mã thanh toán**: prefix `DH`, `NumberOnly`, length `6..6`).
3. Deploy the application behind HTTPS with a valid certificate and update production environment variables (`SEPAY_BANK_CODE`, `SEPAY_ACCOUNT_NUMBER`, `SEPAY_PAYMENT_PREFIX`, `SEPAY_WEBHOOK_SECRET`).
4. Create the Live webhook with money-in only, **Dùng để xác thực thanh toán** enabled, HMAC-SHA256 auth, and code filters off.
5. Perform one small real bank transfer end-to-end and verify `Xác thực tự động = Thành công` in `my.sepay.vn`.
6. Enable **Tự động gửi lại khi server trả lỗi** and **Bật cảnh báo khi webhook gặp lỗi liên tiếp** in `my.sepay.vn` → Webhooks.
7. Add a scheduled reconciliation job (`GET /v2/transactions?since_id=`) every 15–30 minutes as a safety net for server downtime.

## References
- SePay Webhooks integration: https://developer.sepay.vn/vi/sepay-webhooks/tich-hop-webhook
- SePay HMAC-SHA256 authentication: https://developer.sepay.vn/vi/sepay-webhooks/xac-thuc
- SePay VietQR embed URL: https://developer.sepay.vn/vi/tien-ich-khac/tao-qr-code
- SePay Test mode quickstart: https://developer.sepay.vn/vi/sepay-webhooks/test-mode/bat-dau-nhanh
