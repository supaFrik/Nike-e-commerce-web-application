# ADR-001: Integrate SePay VietQR Bank Transfers via Isolated Payment Module and HMAC Webhooks

## Status
Accepted

## Date
2026-12-16

## Context
The application previously supported `COD` and `VNPAY`, with shared payment domain classes (`PaymentMethod`, `PaymentProvider`, `PaymentStatus`, `PaymentTransaction`, `PaymentTransactionRepository`, `InvalidPaymentMethodException`) living inside `vn.demo.nike.infras.payment.vnpay`.

We needed to add domestic bank-transfer checkout via SePay (starting in sandbox/dev mode without real transfers) while:
- Avoiding coupling SePay code into the existing VNPay package.
- Keeping implementation lightweight for local hand-coded development without introducing unnecessary abstraction layers.
- Preserving safe payment verification guarantees: authenticated callbacks, idempotent event handling, exact amount verification, and atomic order/inventory finalization.

## Decision

1. **Separate shared payment primitives into `infras.payment.common`**
   - Moved `PaymentMethod`, `PaymentProvider`, `PaymentStatus`, `PaymentTransaction`, `PaymentTransactionRepository`, and `InvalidPaymentMethodException` out of `infras.payment.vnpay` into `infras.payment.common`.
   - Placed all SePay-specific configuration, controllers, DTOs, entity/repository, and services under `vn.demo.nike.infras.payment.sepay`.
   - Added a dedicated `sepay_webhook_event` table (`V25__add_sepay_payment_method.sql`) to record raw webhook deliveries, `sepay_id` uniqueness, and payment verdicts independently of VNPay's `payment_transaction` columns, while still writing a `PaymentTransaction` record (`provider = SEPAY`, `status = SUCCESS`) when an order is paid so existing order payment history views continue to work.

2. **Use VietQR + SePay Webhooks instead of SePay Payment Gateway**
   - Server generates VietQR image URLs (`https://vietqr.app/img?...`) with a fixed-length 6-digit payment code (`DH000001`..`DH999999`) matching the configured SePay paycode structure.
   - SePay pushes inbound transfer notifications to `POST /api/webhooks/sepay`.

3. **Verify Webhooks with HMAC-SHA256, `sepay_id` Idempotency, and Exact Amount Matching**
   - `POST /api/webhooks/sepay` reads the raw request body (`@RequestBody String rawBody`) without re-serializing JSON, rejects missing/empty secrets, rejects `X-SePay-Timestamp` drift over 300 seconds, and compares `sha256=<hex>` over `{timestamp}.{rawBody}` using constant-time `MessageDigest.isEqual`.
   - Duplicate deliveries on `sepay_id` (`UNIQUE`) return HTTP `200` with the originally stored `verdict` so replays never flip a verified payment to failed.
   - Order lookup uses only SePay's extracted `code` field (never regex on free-text `content`).
   - Because standard VietQR transfers allow users to edit the amount inside banking apps, the webhook strictly requires `transferAmount.compareTo(order.getTotal()) == 0` and `orderStatus == PENDING_PAYMENT`.
   - Response body returns `{"success": true}` only when the transfer actually transitions the order to `PROCESSING` (deducting stock and clearing purchased cart items); unmatched/mismatched transfers are stored with `verdict = false` and return `200 {"success": false}` so SePay flags them for review without retrying.

4. **Poll Backend Order Status Every 3 Seconds on Checkout JSP**
   - Frontend polls `GET /api/payments/sepay/orders/{orderId}/status` every 3 seconds, skips ticks while `document.hidden` is true, and redirects to `/orders/{orderId}` once `paid === true`.

5. **Use `sepay` CLI for Local Sandbox Testing**
   - Local development forwards sandbox events with `sepay webhook listen` and triggers test transfers with `sepay sandbox simulate`, avoiding third-party tunnels.

## Alternatives Considered

### Keep SePay inside `infras.payment.vnpay`
- Pros: Zero file moves.
- Cons: Mixes unrelated providers and forces SePay classes to depend on VNPay-scoped packages.
- Rejected: Poor module boundaries as additional providers are added.

### Separate `sepay_payment` table completely without writing `PaymentTransaction`
- Pros: Complete database isolation.
- Cons: Order detail and admin payment history views read from `PaymentTransaction`; skipping it would hide SePay payments from existing views.
- Rejected: Keeping `sepay_webhook_event` for webhook audit/idempotency plus writing a `PaymentTransaction` on confirmed payment gives clean isolation without breaking existing views.

### SePay API Key Webhook Auth instead of HMAC-SHA256
- Pros: Slightly less verification code (simple header check).
- Cons: No payload integrity check and no built-in replay timestamp window.
- Rejected: HMAC-SHA256 is production-ready and only adds ~25 lines in `SepayWebhookService`.

### SSE / WebSocket Push Instead of 3-Second Polling
- Pros: Sub-second UI update after webhook arrival.
- Cons: Adds connection/session lifecycle complexity on a JSP monolith for minimal UX gain over 3-second polling.
- Rejected: Polling is simple, stateless, and stops automatically on paid, cancelled, or hidden tab.

## Consequences
- `infras.payment.vnpay` and `infras.payment.sepay` are strictly separated and share only `infras.payment.common`.
- `SecurityConfig` explicitly permits and disables CSRF only for `/api/webhooks/sepay`, while keeping `/api/payments/sepay/orders/**` authenticated and ownership-checked.
- Because `code` uses a 6-digit fixed suffix (`%06d`), the SePay paycode structure in both Test mode and Live must be configured as `NumberOnly` with length `6..6` and matching prefix (`DH`).
- Before going live, a periodic reconciliation job (`GET /v2/transactions?since_id=`) should be added to catch any transfers missed during server downtime.
