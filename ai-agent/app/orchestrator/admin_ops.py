"""Deterministic live operational query router for Admin Copilot (VI + EN).

Ensures Admin operational prompts (COD orders, pending orders, revenue KPIs,
low-stock products, order lookup by ID) always query live Spring Boot MCP tools
accurately even when no external LLM API key is configured.
"""

from __future__ import annotations

import re
from dataclasses import dataclass
from typing import Any

ORDER_ID_RE = re.compile(
    r"(?:đơn(?:\s+hàng)?|order|mã\s*đơn)\s*#?(?:nk-)?0*(\d{1,9})\b|#(?:nk-)?0*(\d{1,9})\b",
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
class AdminOpsIntent:
    kind: str  # "ORDER_LOOKUP" | "ORDER_STATS" | "REVENUE_KPI" | "LOW_STOCK"
    tool_name: str
    tool_args: dict[str, Any]
    summary_label_vi: str
    summary_label_en: str


def _format_vnd(amount: Any) -> str:
    try:
        val = int(round(float(amount or 0)))
    except (TypeError, ValueError):
        val = 0
    return f"{val:,}".replace(",", ".") + "₫"


def detect_admin_ops_intent(message: str) -> AdminOpsIntent | None:
    text = (message or "").strip()
    if not text:
        return None
    low = text.lower()

    # 1. Explicit order lookup by ID (e.g. "Kiểm tra đơn #11", "order 2")
    id_match = ORDER_ID_RE.search(text)
    if id_match:
        order_id = int(id_match.group(1) or id_match.group(2))
        return AdminOpsIntent(
            kind="ORDER_LOOKUP",
            tool_name="get_order_status",
            tool_args={"orderId": order_id},
            summary_label_vi=f"Đơn hàng #{order_id}",
            summary_label_en=f"Order #{order_id}",
        )

    # 2. Low-stock / out-of-stock / inventory depletion alerts
    if any(
        kw in low
        for kw in (
            "sắp hết hàng",
            "hết hàng",
            "tồn kho thấp",
            "cảnh báo tồn kho",
            "low stock",
            "out of stock",
            "depletion",
            "sku sắp hết",
            "sản phẩm nào sắp hết",
        )
    ):
        return AdminOpsIntent(
            kind="LOW_STOCK",
            tool_name="get_low_stock_products",
            tool_args={"threshold": 10, "limit": 10},
            summary_label_vi="Cảnh báo tồn kho (<= 10 đôi)",
            summary_label_en="Low-stock inventory (<= 10 units)",
        )

    # 3. Revenue & Executive KPIs
    if any(
        kw in low
        for kw in (
            "doanh thu",
            "revenue",
            "net revenue",
            "aov",
            "kpi",
            "ai csat",
            "tổng quan kinh doanh",
            "tình hình kinh doanh",
            "hitl",
        )
    ):
        return AdminOpsIntent(
            kind="REVENUE_KPI",
            tool_name="get_sales_analytics",
            tool_args={},
            summary_label_vi="Tổng quan doanh thu & KPIs",
            summary_label_en="Revenue & Executive KPIs",
        )

    # 4. Order statistics filtered by payment method (COD / VNPay) or status
    has_order_kw = any(
        kw in low
        for kw in (
            "đơn",
            "order",
            "cod",
            "vnpay",
            "chờ xử lý",
            "chờ thanh toán",
            "đang xử lý",
            "đang giao",
            "đã giao",
            "đã hủy",
        )
    )
    is_policy_question = any(
        kw in low
        for kw in ("chính sách", "policy", "hoàn tiền trong bao lâu", "đổi trả", "return window")
    )
    if has_order_kw and not is_policy_question:
        args: dict[str, Any] = {"limit": 8}
        label_vi = "Tổng hợp đơn hàng"
        label_en = "Orders summary"

        if "cod" in low:
            args["paymentMethod"] = "COD"
            label_vi = "Đơn hàng COD"
            label_en = "COD orders"
        elif "vnpay" in low:
            args["paymentMethod"] = "VNPAY"
            label_vi = "Đơn hàng VNPay"
            label_en = "VNPay orders"

        if any(kw in low for kw in ("chờ thanh toán", "pending payment", "chưa thanh toán")):
            args["status"] = "PENDING_PAYMENT"
            label_vi += " chờ thanh toán"
            label_en += " pending payment"
        elif any(kw in low for kw in ("chờ xử lý", "đang xử lý", "pending", "processing")):
            args["status"] = "PENDING_OR_PROCESSING"
            label_vi += " đang chờ / xử lý"
            label_en += " pending/processing"
        elif any(kw in low for kw in ("đang giao", "shipping")):
            args["status"] = "SHIPPING"
            label_vi += " đang giao"
            label_en += " shipping"
        elif any(kw in low for kw in ("đã giao", "delivered")):
            args["status"] = "DELIVERED"
            label_vi += " đã giao"
            label_en += " delivered"
        elif any(kw in low for kw in ("đã hủy", "cancelled", "canceled")):
            args["status"] = "CANCELLED"
            label_vi += " đã hủy"
            label_en += " cancelled"
        elif any(kw in low for kw in ("còn bao nhiêu", "còn lại", "chưa hoàn tất", "remaining", "open", "active")):
            args["activeOnly"] = True
            label_vi += " đang mở (chưa hoàn tất)"
            label_en += " active (open)"

        return AdminOpsIntent(
            kind="ORDER_STATS",
            tool_name="query_admin_orders",
            tool_args=args,
            summary_label_vi=label_vi,
            summary_label_en=label_en,
        )

    return None


def format_admin_ops_reply(
    intent: AdminOpsIntent,
    data: Any,
    *,
    locale: str = "vi",
) -> tuple[str, list[str]]:
    if intent.kind == "ORDER_STATS":
        return _format_order_stats(intent, data or {}, locale)
    if intent.kind == "REVENUE_KPI":
        return _format_revenue_kpi(data or {}, locale)
    if intent.kind == "LOW_STOCK":
        return _format_low_stock(data or {}, locale)
    if intent.kind == "ORDER_LOOKUP":
        return _format_order_lookup(intent, data, locale)
    return ("Không có dữ liệu vận hành phù hợp.", [])


def _format_order_stats(
    intent: AdminOpsIntent,
    data: dict[str, Any],
    locale: str,
) -> tuple[str, list[str]]:
    total = int(data.get("totalMatching") or 0)
    amount = _format_vnd(data.get("totalAmountVnd"))
    breakdown = data.get("statusBreakdown") or {}
    orders = data.get("orders") or []

    if locale == "vi":
        lines = [
            f"**{intent.summary_label_vi}** (dữ liệu trực tiếp từ hệ thống):",
            f"- **Số lượng:** **{total} đơn hàng**",
            f"- **Tổng giá trị:** **{amount}**",
        ]
        if breakdown:
            parts = [
                f"{STATUS_LABELS_VI.get(st, st)}: **{cnt}**"
                for st, cnt in breakdown.items()
            ]
            lines.append("- **Phân bổ trạng thái:** " + " · ".join(parts))

        if orders:
            lines.append("\n**Danh sách đơn gần nhất:**")
            for o in orders[:5]:
                oid = o.get("orderId")
                code = o.get("orderCode") or f"#NK-{int(oid):06d}"
                recip = o.get("recipientName") or "Khách hàng"
                st = STATUS_LABELS_VI.get(str(o.get("status") or ""), str(o.get("status") or ""))
                pm = o.get("paymentMethod") or ""
                tot = _format_vnd(o.get("total"))
                lines.append(f"- [{code}](/admin/order/{oid}) — {recip} · {st} · {pm} · **{tot}**")
        else:
            lines.append("\nHiện không có đơn hàng nào khớp bộ lọc này.")

        lines.append("\nXem toàn bộ danh sách tại [Quản lý đơn hàng](/admin/order/list).")
        suggestions = [
            "Doanh thu hiện tại là bao nhiêu",
            "Sản phẩm nào sắp hết hàng",
            "Có bao nhiêu đơn đang chờ xử lý",
        ]
        return "\n".join(lines), suggestions

    lines = [
        f"**{intent.summary_label_en}** (live database snapshot):",
        f"- **Count:** **{total} orders**",
        f"- **Total value:** **{amount}**",
    ]
    if orders:
        lines.append("\n**Recent matching orders:**")
        for o in orders[:5]:
            oid = o.get("orderId")
            code = o.get("orderCode") or f"#NK-{int(oid):06d}"
            lines.append(
                f"- [{code}](/admin/order/{oid}) — {o.get('recipientName')} · {o.get('status')} · {o.get('paymentMethod')} · **{_format_vnd(o.get('total'))}**"
            )
    return "\n".join(lines), ["Current revenue KPIs", "Low stock products", "Pending orders"]


def _format_revenue_kpi(data: dict[str, Any], locale: str) -> tuple[str, list[str]]:
    net_rev = _format_vnd(data.get("netRevenueVnd"))
    total_orders = int(data.get("totalOrders") or 0)
    hitl_pending = int(data.get("pendingHitlCount") or 0)
    depletion = int(data.get("depletionWatchlistCount") or 0)
    csat = data.get("aiCsatPercent")
    csat_str = f"{float(csat):.1f}%" if csat is not None else "N/A"

    if locale == "vi":
        lines = [
            "**Tổng quan Doanh thu & Vận hành Nike Direct (dữ liệu trực tiếp):**",
            f"- **Doanh thu thuần (Net Revenue):** **{net_rev}**",
            f"- **Tổng số đơn hàng:** **{total_orders} đơn**",
            f"- **Sản phẩm cảnh báo tồn kho thấp:** **{depletion} SKU**",
            f"- **AI HITL chờ duyệt:** **{hitl_pending} yêu cầu**",
            f"- **AI CSAT:** **{csat_str}**",
            "\nMở chi tiết biểu đồ tại [Tổng quan E-Commerce](/admin) hoặc [AI KPIs & Eval](/admin/ai/kpis).",
        ]
        return "\n".join(lines), [
            "Còn bao nhiêu đơn cod",
            "Có bao nhiêu đơn đang chờ xử lý",
            "Sản phẩm nào sắp hết hàng",
        ]

    lines = [
        "**Nike Direct Live Revenue & Operations KPIs:**",
        f"- **Net Revenue:** **{net_rev}**",
        f"- **Total Orders:** **{total_orders}**",
        f"- **Low-Stock Watchlist:** **{depletion}**",
        f"- **Pending AI HITL:** **{hitl_pending}**",
        f"- **AI CSAT:** **{csat_str}**",
        "\nOpen full charts at [E-Commerce Dashboard](/admin).",
    ]
    return "\n".join(lines), ["How many COD orders remain?", "Low stock products"]


def _format_low_stock(data: dict[str, Any], locale: str) -> tuple[str, list[str]]:
    low_count = int(data.get("lowStockCount") or 0)
    oos_count = int(data.get("outOfStockCount") or 0)
    total_products = int(data.get("totalProducts") or 0)
    items = data.get("items") or []

    if locale == "vi":
        lines = [
            "**Tình trạng tồn kho & cảnh báo sắp hết hàng (ngưỡng <= 10 đôi):**",
            f"- **Sản phẩm sắp hết hàng (<= 10 đôi):** **{low_count}** / {total_products} sản phẩm",
            f"- **Sản phẩm đã hết hàng (0 đôi):** **{oos_count}**",
        ]
        if items:
            lines.append("\n**Danh sách cần ưu tiên nhập kho:**")
            for item in items[:8]:
                pid = item.get("productId")
                name = item.get("name") or f"Sản phẩm #{pid}"
                cat = item.get("category") or ""
                stock = int(item.get("totalStock") or 0)
                lines.append(f"- [{name}](/admin/product/edit/{pid}) ({cat}) — còn **{stock} đôi**")
        else:
            lines.append("\nTất cả sản phẩm hiện đều có tồn kho ổn định (> 10 đôi).")

        lines.append("\nKiểm tra chi tiết tại [Kho Hàng & Sản Phẩm](/admin/product/list).")
        return "\n".join(lines), [
            "Còn bao nhiêu đơn cod",
            "Doanh thu hiện tại là bao nhiêu",
            "List available football shoes",
        ]

    lines = [
        "**Live Inventory & Low-Stock Watchlist (<= 10 units):**",
        f"- **Low stock (<= 10 units):** **{low_count}** / {total_products} products",
        f"- **Out of stock (0 units):** **{oos_count}**",
    ]
    if items:
        for item in items[:8]:
            lines.append(
                f"- [{item.get('name')}](/admin/product/edit/{item.get('productId')}) — **{item.get('totalStock')} left**"
            )
    else:
        lines.append("\nAll products currently have healthy stock (> 10 units).")
    return "\n".join(lines), ["How many COD orders remain?", "Current revenue KPIs"]


def _format_order_lookup(
    intent: AdminOpsIntent,
    data: Any,
    locale: str,
) -> tuple[str, list[str]]:
    if not isinstance(data, dict) or not data.get("orderId"):
        oid = intent.tool_args.get("orderId")
        msg = (
            f"Không tìm thấy đơn hàng #{oid} trong hệ thống. Xem danh sách tại [Quản lý đơn hàng](/admin/order/list)."
            if locale == "vi"
            else f"Order #{oid} was not found. View all orders at [Order Management](/admin/order/list)."
        )
        return msg, ["Có bao nhiêu đơn đang chờ xử lý", "Còn bao nhiêu đơn cod"]

    oid = data.get("orderId")
    st_raw = str(data.get("status") or "")
    st_vi = STATUS_LABELS_VI.get(st_raw, st_raw)
    pm = data.get("paymentMethod") or ""
    total = _format_vnd(data.get("total"))
    items = int(data.get("itemCount") or 0)

    if locale == "vi":
        lines = [
            f"**Chi tiết đơn hàng [#NK-{int(oid):06d}](/admin/order/{oid}):**",
            f"- **Trạng thái:** **{st_vi}** (`{st_raw}`)",
            f"- **Thanh toán:** **{pm}**",
            f"- **Số lượng dòng sản phẩm:** **{items}**",
            f"- **Tổng thanh toán:** **{total}**",
            f"\nMở trang xử lý chi tiết tại [Đơn hàng #{oid}](/admin/order/{oid}).",
        ]
        return "\n".join(lines), ["Còn bao nhiêu đơn cod", "Doanh thu hiện tại là bao nhiêu"]

    lines = [
        f"**Order [#NK-{int(oid):06d}](/admin/order/{oid}):**",
        f"- **Status:** **{st_raw}**",
        f"- **Payment:** **{pm}**",
        f"- **Items:** **{items}**",
        f"- **Total:** **{total}**",
    ]
    return "\n".join(lines), ["How many COD orders remain?", "Current revenue KPIs"]
