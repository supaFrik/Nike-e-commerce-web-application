# User Journeys — Verified Source Flows

> These are repository-source traces, not claims about deployed behavior or a complete customer experience. Steps are marked by evidence; absent transitions and policy are explicitly unknown.

## 1. Browse and inspect products

1. **[Verified — source implementation]** A storefront request to `/products/list` accepts category, type, gender, segment, sale, price-range, size, color, sport, sort and page inputs, then calls filtered product-list service and populates the view. (`src/main/java/vn/demo/nike/features/catalog/product/controller/ProductListPageController.java:28-70`; `src/main/java/vn/demo/nike/features/catalog/product/repository/ProductRepository.java:25-59`)
2. **[Verified — source implementation]** Product detail routes resolve the requested product and load related items. (`src/main/java/vn/demo/nike/features/catalog/product/controller/ProductDetailPageController.java:23-40`; `src/main/java/vn/demo/nike/features/catalog/product/service/ProductDetailService.java:19-28`)
3. **[Unknown]** User-visible error/empty-state behavior, ranking semantics, and whether results reflect current production inventory.

## 2. Add and manage cart

1. **[Verified — source implementation]** An authenticated current user is resolved from the security context; form/OAuth/JWT principal shapes are handled. (`src/main/java/vn/demo/nike/features/user/service/SecurityCurrentUserProvider.java:13-59`; `src/main/java/vn/demo/nike/shared/config/SecurityConfig.java:96-110,134-165`)
2. **[Verified — source implementation]** Adding requires a non-null variant ID and positive quantity, current user, existing variant, active/purchasable product and sufficient stock; existing same-variant cart lines are incremented. (`src/main/java/vn/demo/nike/features/catalog/cart/service/CartService.java:37-67,112-157`)
3. **[Verified — source implementation]** Cart summary calculates line prices from sale price when present, otherwise base price, then sums line totals; quantity update and delete are scoped to the current user. (`src/main/java/vn/demo/nike/features/catalog/cart/service/CartService.java:69-102,160-218`)
4. **[Unknown]** Guest-cart persistence/merge, promotion behavior in cart, and client-side interaction outcomes.

## 3. Checkout and order initiation

1. **[Verified — source implementation]** `POST /api/checkout` delegates a validated request to checkout service. (`src/main/java/vn/demo/nike/features/checkout/controller/CheckoutController.java:14-23`)
2. **[Verified — source implementation]** Service requires an authenticated current user, resolves shipping method/address, loads cart lines, locks purchasable variants, snapshots item details/current price and calculates subtotal. Standard/express/pickup method source costs and ETA values are enumerated separately. (`src/main/java/vn/demo/nike/features/checkout/service/CheckoutService.java:51-82,135-141,143-179,181-225`; `src/main/java/vn/demo/nike/features/order/enums/ShippingMethod.java:12-21`)
3. **[Verified — source implementation]** Checkout creates an order and snapshots, deducting stock/clearing cart for COD/CARD/PAYPAL in the cited code, and identifies VNPAY/SEPAY as payment-required. Payment-method checks reject CARD/PAYPAL and may enforce COD-only maintenance. Although the request carries `couponCode`, the cited checkout service passes `BigDecimal.ZERO` as discount and does not call coupon validation. (`src/main/java/vn/demo/nike/features/checkout/service/CheckoutService.java:66-82,89-110,112-131,266-316,319-324`; `src/main/java/vn/demo/nike/features/checkout/dto/request/PlaceCheckoutRequest.java:15-27`)
4. **[Partially implemented — evidence conflict]** Checkout source has a 5,000,000 VND standard free-shipping threshold; Vietnamese KB states 1,500,000 VND and lists explicit costs. Resolve authoritative policy and actual behavior separately. (`src/main/java/vn/demo/nike/features/checkout/service/CheckoutService.java:39,287-290`; `docs/knowledge-base/vi/shipping-policy.md:10-17`)
5. **[Unknown]** End-to-end payment completion, gateway callbacks in a running environment, and any order/customer confirmation messages.

## 4. Customer order lookup and cancellation/refund request through AI

1. **[Verified — source implementation]** AI chat requires internal service token plus caller JWT, and storefront channel is routed to storefront intent handling for order/policy paths. (`ai-agent/app/main.py:56-88,143-154`; `ai-agent/app/orchestrator/agent.py:242-282,611-697`)
2. **[Verified — source implementation]** Authenticated order listing calls `list_my_orders`; status lookup calls `get_order_status` with order ID and forwards caller JWT/roles. Guest order lookup/cancel is met with an authentication-required response. (`ai-agent/app/orchestrator/agent.py:618-647`; `ai-agent/app/mcp_client/client.py:55-85`)
3. **[Verified — source implementation]** Cancellation intent first previews status; confirmation invokes `cancel_order` with confirmed=true. Spring-side service executes pending-payment cancellations with stock restoration; later listed states enter HITL. (`ai-agent/app/orchestrator/agent.py:649-677`; `src/main/java/vn/demo/nike/features/ai/hitl/AiHitlService.java:60-111`)
4. **[Verified — source implementation]** Refund intent invokes `request_refund`, which creates a HITL ticket in cited service. (`ai-agent/app/orchestrator/agent.py:679-693`; `src/main/java/vn/demo/nike/features/ai/hitl/AiHitlService.java:113-155`)
5. **[Partially implemented — source boundary]** Refund approval falls through to setting the ticket APPROVED, rather than a refund-provider execution branch in this method. Refund settlement and customer notification remain unknown. (`src/main/java/vn/demo/nike/features/ai/hitl/AiHitlService.java:245-277`)

## 5. Staff support contact and HITL review

- **[Verified — source implementation]** Contact form submissions save name, email, topic, optional order code, message and NEW status; staff can list/filter, update status/note or delete using guarded admin endpoints. (`src/main/java/vn/demo/nike/features/user/controller/ContactController.java:40-79,81-152`; `src/main/java/vn/demo/nike/shared/config/SecurityConfig.java:129-131`)
- **[Verified — source implementation]** SUPPORT/MANAGER/ADMIN can list HITL tickets; MANAGER/ADMIN can approve or reject. (`src/main/java/vn/demo/nike/features/ai/hitl/AdminAiHitlController.java:23-66`)
- **[Unknown]** Response-time SLA, notification routing, contact-to-HITL linkage, and operator procedures.

## 6. Staff order fulfillment update

1. **[Verified — source implementation]** Admin order update loads an order, checks optimistic expected version when provided, blocks transitions away from CANCELLED/DELIVERED and restricts pending VNPay state; tracking/carrier/note/cancel reason may be updated. (`src/main/java/vn/demo/nike/features/admin/order/service/AdminOrderService.java:116-161`)
2. **[Verified — documentation only; implementation unverified]** Internal SOP describes PENDING -> CONFIRMED -> SHIPPING -> DELIVERED or CANCELLED and says never skip states. Source method excerpt does not enforce all those transitions; policy/source reconciliation is open. (`docs/knowledge-base/en/internal-sop.md:8-13`; `src/main/java/vn/demo/nike/features/admin/order/service/AdminOrderService.java:124-155`)
3. **[Unknown]** Carrier integration, delivery confirmation source, customer tracking notifications and complete lifecycle transition validation.

## Journey gaps for later documents

- **[Unknown]** Returns/exchanges lifecycle and operational refund settlement, despite knowledge-base policy text. (`docs/knowledge-base/vi/return-exchange-policy.md:8-17`; `src/main/java/vn/demo/nike/features/ai/hitl/AiHitlService.java:113-155`)
- **[Unknown]** Deployed service status and whether any cited flow is enabled/available in production. All citations establish source/document evidence only.
- **[Unknown]** Full identity lifecycle, account recovery, contact escalation and business-specific authorization decisions beyond cited controller/security methods.
