---
doc_type: sop
locale: en
audience_role: ADMIN
effective_date: 2026-01-01
version: "1.0"
---
# VietWear Internal Operations SOP (Admin Only)

- **Order State Machine:** `PENDING_PAYMENT` -> `PAID` -> `PROCESSING` -> `SHIPPING` -> `DELIVERED` (or `CANCELLED`). Payment failures use `PAYMENT_FAILED`; never use `CONFIRMED`.
- **Inventory Watchlist:** Products with <= 5 units across active variants automatically enter `FEW_LEFT` status; 0 units enter `OUT_OF_STOCK`. All stock updates require JPA `@Version` optimistic locking.
- **Escalation Thresholds:** Refunds >= 500,000 VND, disputed VNPay or SePay transactions, and `PAID` / `PROCESSING` / `SHIPPING` cancellations require `MANAGER` or `ADMIN` review before execution.
- **Payment Methods:** `COD`, `VNPay`, and `SePay` (VietQR bank transfer).
