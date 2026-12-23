"""Deterministic Storefront Customer AI router (orders, cancel/refund HITL, focused policy FAQ).

Handles live customer transactional intents and focused bilingual policy queries
cleanly even when no external LLM API key is configured.
"""

from __future__ import annotations

import re
from dataclasses import dataclass
from typing import Any

from app.orchestrator.locale import fold_vi

ORDER_ID_RE = re.compile(
    r"(?:don(?:\s+hang)?|order|ma\s*don)\s*#?(?:nk-)?0*(\d{1,9})\b|#(?:nk-)?0*(\d{1,9})\b",
    re.IGNORECASE,
)

STATUS_LABELS_VI = {
    "PENDING_PAYMENT": "Chờ thanh toán",
    "PAID": "Đã thanh toán",
    "PROCESSING": "Đang xử lý",
    "SHIPPING": "Đang giao hàng",
    "DELIVERED": "Đã giao hàng",
    "CANCELLED": "Đã hủy",
    "PAYMENT_FAILED": "Thanh toán thất bại",
    "REFUNDED": "Đã hoàn tiền",
}


@dataclass(frozen=True)
class StorefrontIntent:
    kind: str  # "ORDER_CANCEL" | "ORDER_CANCEL_CONFIRM" | "ORDER_REFUND" | "ORDER_STATUS" | "LIST_MY_ORDERS" | "POLICY_FAQ"
    order_id: int | None = None
    policy_topic: str | None = None  # "returns" | "shipping" | "payment" | "warranty" | "all"


def _format_vnd(amount: Any) -> str:
    try:
        val = int(round(float(amount or 0)))
    except (TypeError, ValueError):
        val = 0
    return f"{val:,}".replace(",", ".") + "₫"


def detect_storefront_intent(message: str) -> StorefrontIntent | None:
    folded = fold_vi(message)
    if not folded:
        return None

    id_match = ORDER_ID_RE.search(folded)
    order_id = int(id_match.group(1) or id_match.group(2)) if id_match else None

    is_confirm_cancel = any(
        kw in folded for kw in ("xac nhan huy", "confirm cancel", "dong y huy")
    )
    is_cancel = any(
        kw in folded
        for kw in ("huy don", "cancel order", "cancel my order", "muon huy", "khong mua nua")
    )
    is_refund = any(
        kw in folded
        for kw in ("hoan tien don", "yeu cau hoan tien", "request refund", "refund order", "refund #")
    )
    is_policy_q = any(
        kw in folded
        for kw in (
            "chinh sach", "policy", "doi tra", "return", "bao hanh", "warranty",
            "phi ship", "phi giao hang", "giao hang nhanh", "nhan tai cua hang", "van chuyen", "giao hang mat bao lau", "shipping",
            "phuong thuc thanh toan", "thanh toan bang gi", "payment method",
            "sepay", "vietqr", "chuyen khoan", "qr",
        )
    )

    # 1. Explicit confirm cancel with order ID
    if is_confirm_cancel and order_id is not None:
        return StorefrontIntent(kind="ORDER_CANCEL_CONFIRM", order_id=order_id)

    # 2. Order cancel intent (must take priority over policy when user says "toi muon huy don #1" or "toi muon huy don hang")
    if is_cancel and not any(kw in folded for kw in ("chinh sach", "policy", "quy dinh")):
        return StorefrontIntent(kind="ORDER_CANCEL", order_id=order_id)

    # 3. Order refund intent with order ID
    if is_refund and order_id is not None:
        return StorefrontIntent(kind="ORDER_REFUND", order_id=order_id)

    # 4. Specific order status lookup
    if order_id is not None and any(
        kw in folded for kw in ("don", "order", "kiem tra", "tra cuu", "tinh trang", "trang thai", "check", "track", "status")
    ):
        return StorefrontIntent(kind="ORDER_STATUS", order_id=order_id)

    # 5. List my orders
    if any(
        kw in folded
        for kw in (
            "don hang cua toi", "kiem tra don hang", "tinh trang don hang",
            "tra cuu don hang", "my orders", "track my order", "check my order",
            "order status", "lich su don hang",
        )
    ):
        return StorefrontIntent(kind="LIST_MY_ORDERS")

    # 6. Focused policy FAQ (only requested topic, in detected locale)
    if is_policy_q:
        topics: list[str] = []
        if any(kw in folded for kw in ("doi tra", "return", "exchange", "hoan tien", "refund")):
            topics.append("returns")
        if any(kw in folded for kw in ("bao hanh", "warranty", "loi san xuat")):
            topics.append("warranty")
        if any(kw in folded for kw in ("giao hang", "van chuyen", "phi ship", "shipping", "delivery")):
            topics.append("shipping")
        if any(kw in folded for kw in ("thanh toan", "vnpay", "cod", "payment", "sepay", "vietqr", "chuyen khoan", "qr")):
            topics.append("payment")
        topic = topics[0] if len(topics) == 1 else ("returns" if "returns" in topics else "all")
        return StorefrontIntent(kind="POLICY_FAQ", policy_topic=topic)

    return None


def format_policy_reply(topic: str, locale: str) -> tuple[str, list[str]]:
    if locale == "vi":
        if topic == "returns":
            msg = (
                "### Chính sách Đổi Trả & Hoàn Tiền VietWear\n"
                "- **Thời hạn đổi trả:** Trong vòng **30 ngày** kể từ ngày nhận hàng (`DELIVERED`).\n"
                "- **Điều kiện:** Sản phẩm chưa qua sử dụng, còn nguyên hộp, tem mác và hóa đơn.\n"
                "- **Lỗi nhà sản xuất:** Miễn phí vận chuyển 2 chiều khi đổi mới hoặc hoàn tiền.\n"
                "- **Hủy đơn & Hoàn tiền:** Đơn `PENDING_PAYMENT` có thể hủy trực tiếp. Đơn `PAID`, `PROCESSING` hoặc `SHIPPING` cần được kiểm tra và chuyển Quản lý duyệt nhanh qua hệ thống HITL; yêu cầu hoàn tiền từ **500.000₫** cũng cần duyệt.\n\n"
                "Cần hỗ trợ trực tiếp? Ghé trang [Liên hệ hỗ trợ](/contact) hoặc nhắn mã đơn (ví dụ `Kiểm tra đơn #1`) để mình kiểm tra ngay!"
            )
            return msg, ["Kiểm tra tình trạng đơn hàng", "Chính sách giao hàng", "Gợi ý giày chạy bộ nam"]
        if topic == "warranty":
            msg = (
                "### Chính sách Bảo Hành VietWear\n"
                "- **Bảo hành chính hãng:** Hỗ trợ đổi/bảo hành cho các lỗi kỹ thuật từ nhà sản xuất (bung keo, lỗi đường chỉ, lỗi đế) trong **30 ngày** kể từ ngày nhận hàng.\n"
                "- **Phí vận chuyển:** Miễn phí ship 2 chiều đối với lỗi xác nhận từ nhà sản xuất.\n\n"
                "Gửi ảnh sản phẩm và mã đơn tại [Liên hệ hỗ trợ](/contact) để đội ngũ CSKH xử lý ưu tiên nhé!"
            )
            return msg, ["Chính sách đổi trả 30 ngày", "Kiểm tra tình trạng đơn hàng"]
        if topic == "shipping":
            msg = (
                "### Chính sách Giao Hàng VietWear\n"
                "- **Nội thành TP.HCM & Hà Nội:** 1–2 ngày làm việc.\n"
                "- **Toàn quốc:** 2–5 ngày làm việc.\n"
                "- **Miễn phí vận chuyển tiêu chuẩn:** Áp dụng cho đơn hàng từ **1.500.000₫** trở lên.\n"
                "- **Dưới 1.500.000₫:** Standard **30.000₫** · Express **50.000₫** · In-Store Pickup **0₫**.\n\n"
                "Cần kiểm tra tiến độ giao hàng? Nhắn `Kiểm tra đơn #<mã>` hoặc ghé [Liên hệ hỗ trợ](/contact)."
            )
            return msg, ["Chính sách đổi trả 30 ngày", "Kiểm tra tình trạng đơn hàng"]
        if topic == "payment":
            msg = (
                "### Phương thức Thanh Toán VietWear\n"
                "- **COD:** Thanh toán tiền mặt khi nhận hàng.\n"
                "- **VNPay:** Thanh toán trực tuyến qua thẻ ATM nội địa, QR Pay và thẻ quốc tế.\n"
                "- **SePay:** Chuyển khoản ngân hàng qua **VietQR**.\n\n"
                "Cần hỗ trợ giao dịch? Liên hệ đội ngũ tại [Liên hệ hỗ trợ](/contact)."
            )
            return msg, ["Chính sách giao hàng", "Chính sách đổi trả 30 ngày"]
        msg = (
            "### Chính sách Mua Sắm VietWear\n"
            "- **Giao hàng:** 1–2 ngày (HCM/HN), 2–5 ngày toàn quốc. Miễn phí ship tiêu chuẩn từ **1.500.000₫**; dưới mức này Standard **30.000₫**, Express **50.000₫**, In-Store Pickup **0₫**.\n"
            "- **Đổi trả 30 ngày:** Miễn phí đổi trả lỗi nhà sản xuất; giữ nguyên hộp & tem mác.\n"
            "- **Thanh toán:** Hỗ trợ COD, VNPay và SePay (chuyển khoản ngân hàng VietQR).\n\n"
            "Cần hỗ trợ thêm? Ghé [Liên hệ hỗ trợ](/contact) nhé!"
        )
        return msg, ["Chính sách đổi trả 30 ngày", "Kiểm tra tình trạng đơn hàng", "Gợi ý giày chạy bộ nam"]

    # English
    if topic == "returns":
        msg = (
            "### VietWear Returns & Exchanges Policy\n"
            "- **Return window:** **30 days** from delivery (`DELIVERED`).\n"
            "- **Condition:** Unworn, original box and tags intact.\n"
            "- **Defects:** Free two-way shipping for verified manufacturing defects.\n"
            "- **Cancellations & Refunds:** Unpaid orders can be cancelled directly; `PAID`, `PROCESSING`, and `SHIPPING` orders are routed to Manager HITL approval, as are refunds >= **500,000₫**.\n\n"
            "Need help with a specific order? Share your order ID (e.g. `Check order #1`) or visit [Contact Support](/contact)."
        )
        return msg, ["Track my order status", "Shipping policy", "Recommend running shoes"]
    if topic == "shipping":
        msg = (
            "### VietWear Shipping Policy\n"
            "- **HCMC & Hanoi:** 1–2 business days.\n"
            "- **Nationwide:** 2–5 business days.\n"
            "- **Free standard shipping:** Orders of **1,500,000₫** or more.\n"
                "- **Below 1,500,000₫:** Standard **30,000₫** · Express **50,000₫** · In-Store Pickup **0₫**.\n\n"
            "Need delivery help? Visit [Contact Support](/contact)."
        )
        return msg, ["30-day return policy", "Track my order status"]
    if topic == "payment":
        msg = (
            "### VietWear Payment Methods\n"
            "- **COD:** Cash on delivery.\n"
            "- **VNPay:** Online banking, QR Pay, and cards.\n"
            "- **SePay:** **VietQR** bank transfer (chuyển khoản ngân hàng).\n\n"
            "Payment issue? Reach us at [Contact Support](/contact)."
        )
        return msg, ["30-day return policy", "Shipping policy"]
    msg = (
        "### VietWear Store Policies\n"
        "- **Shipping:** 1–2 days (HCMC/Hanoi), 2–5 days nationwide; free >= **1,500,000₫**.\n"
        "- **Returns:** 30-day return/exchange window (unworn with box & tags).\n"
        "- **Payment:** COD & VNPay.\n\n"
        "Questions? Visit [Contact Support](/contact)."
    )
    return msg, ["30-day return policy", "Track my order status"]


def format_guest_auth_required(action: str, locale: str) -> tuple[str, list[str]]:
    if locale == "vi":
        return (
            f"Để {action}, bạn vui lòng [Đăng nhập](/login) vào tài khoản VietWear trước nhé.\n\n"
            "Sau khi đăng nhập, bạn có thể nhắn lại ngay (ví dụ `Kiểm tra đơn #1` hoặc `Hủy đơn #1`) để mình hỗ trợ trực tiếp!"
        ), ["Chính sách đổi trả 30 ngày", "Gợi ý giày chạy bộ nam"]
    return (
        f"Please [Sign in](/login) to your VietWear account first so I can {action} securely.\n\n"
        "Once signed in, send your order number again and I'll take care of it right away."
    ), ["30-day return policy", "Recommend running shoes"]


def format_order_cancel_preview(order: dict[str, Any] | None, order_id: int | None, locale: str) -> tuple[str, list[str]]:
    if order_id is None:
        if locale == "vi":
            return (
                "Mình sẵn sàng hỗ trợ hủy đơn cho bạn! Bạn vui lòng cung cấp **mã đơn hàng** (ví dụ: `Tôi muốn hủy đơn #1`) "
                "hoặc xem danh sách đơn tại [Đơn hàng của tôi](/profile?tab=orders)."
            ), ["Kiểm tra tình trạng đơn hàng", "Chính sách đổi trả 30 ngày"]
        return (
            "I can help cancel your order. Please share your **order number** (for example, `Cancel order #1`) "
            "or check [My Orders](/profile?tab=orders)."
        ), ["Track my order status", "30-day return policy"]

    if not isinstance(order, dict) or not order.get("orderId"):
        if locale == "vi":
            return (
                f"Mình không tìm thấy đơn hàng **#{order_id}** thuộc tài khoản hiện tại của bạn.\n\n"
                "Vui lòng kiểm tra lại mã đơn tại [Đơn hàng của tôi](/profile?tab=orders) hoặc liên hệ [Hỗ trợ](/contact)."
            ), ["Kiểm tra tình trạng đơn hàng", "Chính sách đổi trả 30 ngày"]
        return (
            f"I couldn't find order **#{order_id}** under your current account.\n\n"
            "Please verify the order ID in [My Orders](/profile?tab=orders) or reach [Contact Support](/contact)."
        ), ["Track my order status", "30-day return policy"]

    oid = int(order["orderId"])
    st = str(order.get("status") or "")
    st_vi = STATUS_LABELS_VI.get(st, st)
    total = _format_vnd(order.get("total"))
    pm = order.get("paymentMethod") or ""

    if st in ("CANCELLED", "REFUNDED"):
        if locale == "vi":
            return (
                f"Đơn hàng **[#NK-{oid:06d}](/orders/{oid})** hiện đã ở trạng thái **{st_vi}**, không cần hủy thêm."
            ), ["Kiểm tra tình trạng đơn hàng", "Gợi ý giày chạy bộ nam"]
        return (
            f"Order **[#NK-{oid:06d}](/orders/{oid})** is already **{st}**."
        ), ["Track my order status"]

    if st == "DELIVERED":
        if locale == "vi":
            return (
                f"Đơn hàng **[#NK-{oid:06d}](/orders/{oid})** đã được giao (**{st_vi}**, tổng **{total}**), nên không thể hủy trực tiếp.\n\n"
                "Bạn có thể gửi yêu cầu **đổi trả / hoàn tiền trong 30 ngày** tại [Liên hệ hỗ trợ](/contact)."
            ), ["Chính sách đổi trả 30 ngày", "Kiểm tra tình trạng đơn hàng"]
        return (
            f"Order **[#NK-{oid:06d}](/orders/{oid})** has already been **DELIVERED** (**{total}**), so it can no longer be cancelled.\n\n"
            "You can request a 30-day return/refund via [Contact Support](/contact)."
        ), ["30-day return policy"]

    will_hitl = st != "PENDING_PAYMENT"
    if locale == "vi":
        note = (
            "Vì đơn đang ở trạng thái **" + st_vi + "**, yêu cầu hủy sẽ được gửi tới **Quản lý duyệt nhanh (HITL)**."
            if will_hitl
            else "Đơn đang ở trạng thái **Chờ thanh toán**, có thể **hủy ngay lập tức** sau khi bạn xác nhận."
        )
        msg = (
            f"**Xác nhận hủy đơn hàng [#NK-{oid:06d}](/orders/{oid})**\n"
            f"- **Trạng thái hiện tại:** {st_vi} (`{st}`)\n"
            f"- **Thanh toán:** {pm} · **Tổng tiền:** **{total}**\n\n"
            f"{note}\n"
            f"Bấm nút bên dưới hoặc nhắn `Xác nhận hủy đơn #{oid}` để tiến hành."
        )
        return msg, [f"Xác nhận hủy đơn #{oid}", "Kiểm tra tình trạng đơn hàng"]

    note = (
        f"Because this order is **{st}**, cancelling will create a **Manager HITL approval ticket**."
        if will_hitl
        else "This order is **PENDING_PAYMENT** and can be **cancelled immediately** once confirmed."
    )
    msg = (
        f"**Confirm Cancellation for Order [#NK-{oid:06d}](/orders/{oid})**\n"
        f"- **Current status:** {st}\n"
        f"- **Payment:** {pm} · **Total:** **{total}**\n\n"
        f"{note}\n"
        f"Click below or reply `Confirm cancel order #{oid}` to proceed."
    )
    return msg, [f"Confirm cancel order #{oid}", "Track my order status"]


def format_order_cancel_result(outcome: dict[str, Any] | None, order_id: int, locale: str) -> tuple[str, list[str]]:
    if not isinstance(outcome, dict):
        if locale == "vi":
            return (
                f"Không thể gửi yêu cầu hủy đơn **#{order_id}** lúc này. Vui lòng thử lại hoặc liên hệ [Hỗ trợ](/contact)."
            ), ["Kiểm tra tình trạng đơn hàng"]
        return (
            f"Could not process cancellation for order **#{order_id}** right now. Please try again or visit [Contact Support](/contact)."
        ), ["Track my order status"]

    status = str(outcome.get("status") or "")
    ticket_id = outcome.get("hitlRequestId") or outcome.get("requestId")
    if status == "HITL_REQUIRED":
        if locale == "vi":
            ticket_str = f" (Mã yêu cầu **#{ticket_id}**)" if ticket_id else ""
            return (
                f"Đã gửi yêu cầu hủy đơn **[#NK-{order_id:06d}](/orders/{order_id})** tới hàng đợi duyệt Quản lý (HITL){ticket_str}.\n\n"
                "Đội ngũ vận hành sẽ xem xét và phản hồi sớm nhất. Bạn có thể theo dõi trạng thái tại [Đơn hàng của tôi](/profile?tab=orders)."
            ), ["Kiểm tra tình trạng đơn hàng", "Gợi ý giày chạy bộ nam"]
        ticket_str = f" (Ticket **#{ticket_id}**)" if ticket_id else ""
        return (
            f"Your cancellation request for order **[#NK-{order_id:06d}](/orders/{order_id})** has been submitted for Manager HITL approval{ticket_str}.\n\n"
            "Track updates anytime in [My Orders](/profile?tab=orders)."
        ), ["Track my order status"]

    if locale == "vi":
        return (
            f"Đơn hàng **[#NK-{order_id:06d}](/orders/{order_id})** đã được hủy thành công.\n\n"
            "Xem chi tiết tại [Đơn hàng của tôi](/profile?tab=orders)."
        ), ["Gợi ý giày chạy bộ nam", "Chính sách đổi trả 30 ngày"]
    return (
        f"Order **[#NK-{order_id:06d}](/orders/{order_id})** has been cancelled.\n\n"
        "View details in [My Orders](/profile?tab=orders)."
    ), ["Recommend running shoes"]


def format_customer_order_status(order: dict[str, Any] | None, order_id: int, locale: str) -> tuple[str, list[str]]:
    if not isinstance(order, dict) or not order.get("orderId"):
        if locale == "vi":
            return (
                f"Không tìm thấy đơn hàng **#{order_id}** trong tài khoản của bạn. "
                "Xem danh sách đơn tại [Đơn hàng của tôi](/profile?tab=orders)."
            ), ["Kiểm tra tình trạng đơn hàng", "Chính sách đổi trả 30 ngày"]
        return (
            f"Order **#{order_id}** was not found in your account. Check [My Orders](/profile?tab=orders)."
        ), ["Track my order status"]

    oid = int(order["orderId"])
    st = str(order.get("status") or "")
    st_vi = STATUS_LABELS_VI.get(st, st)
    total = _format_vnd(order.get("total"))
    pm = order.get("paymentMethod") or ""
    items = order.get("items") or []

    if locale == "vi":
        lines = [
            f"**Trạng thái đơn hàng [#NK-{oid:06d}](/orders/{oid})**",
            f"- **Trạng thái:** **{st_vi}** (`{st}`)",
            f"- **Thanh toán:** {pm} · **Tổng tiền:** **{total}**",
        ]
        if items:
            item_str = ", ".join(
                f"{it.get('productName')} × {it.get('quantity')}" for it in items[:4]
            )
            lines.append(f"- **Sản phẩm:** {item_str}")
        lines.append(f"\nXem chi tiết & tải hóa đơn PDF tại [Đơn hàng #{oid}](/orders/{oid}).")
        sugg = [f"Tôi muốn hủy đơn #{oid}", "Chính sách đổi trả 30 ngày"] if st not in ("DELIVERED", "CANCELLED", "REFUNDED") else ["Chính sách đổi trả 30 ngày", "Gợi ý giày chạy bộ nam"]
        return "\n".join(lines), sugg

    lines = [
        f"**Order [#NK-{oid:06d}](/orders/{oid}) Status**",
        f"- **Status:** **{st}**",
        f"- **Payment:** {pm} · **Total:** **{total}**",
    ]
    if items:
        item_str = ", ".join(f"{it.get('productName')} × {it.get('quantity')}" for it in items[:4])
        lines.append(f"- **Items:** {item_str}")
    lines.append(f"\nView full details & PDF receipt at [Order #{oid}](/orders/{oid}).")
    return "\n".join(lines), [f"Cancel order #{oid}", "30-day return policy"]


def format_tool_unavailable(action: str, locale: str) -> tuple[str, list[str]]:
    if locale == "vi":
        return (
            f"Hiện không thể {action} do dịch vụ tra cứu đang tạm thời không khả dụng. "
            "Vui lòng thử lại sau hoặc liên hệ [Hỗ trợ](/contact)."
        ), ["Kiểm tra tình trạng đơn hàng", "Chính sách đổi trả 30 ngày"]
    return (
        f"The {action} service is temporarily unavailable. Please try again later or visit [Contact Support](/contact)."
    ), ["Track my order status", "30-day return policy"]

def format_customer_order_list(orders: list[dict[str, Any]] | None, locale: str) -> tuple[str, list[str]]:
    if not orders:
        if locale == "vi":
            return "Bạn chưa có đơn hàng nào gần đây. Khám phá bộ sưu tập mới tại [Danh sách sản phẩm](/products/list) nhé!", ["Gợi ý giày chạy bộ nam", "Hướng dẫn chọn size giày Nike"]
        return "You don't have any recent orders yet. Browse our collection at [All Products](/products/list)!", ["Recommend running shoes", "Nike shoe size guide"]
    if locale == "vi":
        lines = ["**Đơn hàng gần đây của bạn:**"]
        for order in orders[:5]:
            oid = int(order.get("orderId") or 0)
            status = STATUS_LABELS_VI.get(str(order.get("status") or ""), str(order.get("status") or ""))
            lines.append(f"- [#NK-{oid:06d}](/orders/{oid}) — {status} · {order.get('paymentMethod')} · **{_format_vnd(order.get('total'))}**")
        lines.append("\nXem tất cả tại [Đơn hàng của tôi](/profile?tab=orders).")
        first_id = int(orders[0].get("orderId") or 0)
        return "\n".join(lines), [f"Kiểm tra đơn #{first_id}", "Chính sách đổi trả 30 ngày"]
    lines = ["**Your recent orders:**"]
    for order in orders[:5]:
        oid = int(order.get("orderId") or 0)
        lines.append(f"- [#NK-{oid:06d}](/orders/{oid}) — {order.get('status')} · {order.get('paymentMethod')} · **{_format_vnd(order.get('total'))}**")
    lines.append("\nView all at [My Orders](/profile?tab=orders).")
    first_id = int(orders[0].get("orderId") or 0)
    return "\n".join(lines), [f"Check order #{first_id}", "30-day return policy"]
