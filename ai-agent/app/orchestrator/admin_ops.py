"""Deterministic live operational query router for Admin Copilot (VI + EN, diacritic-insensitive).

Ensures Admin operational prompts (COD/VNPay orders, pending/processing/cancelled orders,
revenue KPIs, best-selling products, customer summary, low-stock inventory, order lookup)
always query live Spring Boot MCP tools accurately even when no external LLM API key is configured.
Supports multi-intent prompts (e.g. "doanh thu va don huy").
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
class AdminOpsIntent:
    kind: str  # "ORDER_LOOKUP" | "ORDER_STATS" | "REVENUE_KPI" | "LOW_STOCK" | "BEST_SELLERS" | "CUSTOMER_STATS"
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


def _format_dt(raw: Any) -> str:
    if not raw:
        return ""
    s = str(raw).replace("T", " ")
    return s[:16]


def detect_admin_ops_intents(message: str) -> list[AdminOpsIntent]:
    text = (message or "").strip()
    if not text:
        return []
    folded = fold_vi(text)
    intents: list[AdminOpsIntent] = []

    # 1. Explicit order lookup by ID (e.g. "Kiểm tra đơn #11", "tra cuu don #1")
    id_match = ORDER_ID_RE.search(folded)
    if id_match:
        order_id = int(id_match.group(1) or id_match.group(2))
        intents.append(
            AdminOpsIntent(
                kind="ORDER_LOOKUP",
                tool_name="get_order_status",
                tool_args={"orderId": order_id},
                summary_label_vi=f"Đơn hàng #{order_id}",
                summary_label_en=f"Order #{order_id}",
            )
        )
        return intents

    # 2. Best-selling products
    if any(
        kw in folded
        for kw in (
            "ban chay",
            "top san pham",
            "san pham ban chay",
            "best seller",
            "bestseller",
            "top selling",
            "top product",
        )
    ):
        intents.append(
            AdminOpsIntent(
                kind="BEST_SELLERS",
                tool_name="get_best_selling_products",
                tool_args={"limit": 8},
                summary_label_vi="Top sản phẩm bán chạy nhất",
                summary_label_en="Top Best-Selling Products",
            )
        )

    # 3. Customer stats / summary
    if any(
        kw in folded
        for kw in (
            "khach hang",
            "bao nhieu khach",
            "so khach",
            "top khach",
            "nguoi dung",
            "customer count",
            "how many customer",
            "top buyer",
            "new customer",
            "total customer",
            "total user",
        )
    ) and not any(kw in folded for kw in ("chinh sach", "policy")):
        intents.append(
            AdminOpsIntent(
                kind="CUSTOMER_STATS",
                tool_name="get_customer_summary",
                tool_args={"limit": 5},
                summary_label_vi="Tổng quan Khách hàng",
                summary_label_en="Customer Summary",
            )
        )

    # 4. Low-stock / out-of-stock / inventory depletion alerts
    if any(
        kw in folded
        for kw in (
            "sap het hang",
            "het hang",
            "ton kho thap",
            "canh bao ton kho",
            "low stock",
            "out of stock",
            "depletion",
            "sku sap het",
            "san pham nao sap het",
        )
    ):
        intents.append(
            AdminOpsIntent(
                kind="LOW_STOCK",
                tool_name="get_low_stock_products",
                tool_args={"threshold": 10, "limit": 10},
                summary_label_vi="Cảnh báo tồn kho (<= 10 đôi)",
                summary_label_en="Low-stock inventory (<= 10 units)",
            )
        )

    is_sop_or_policy = any(
        kw in folded
        for kw in (
            "sop",
            "quy trinh",
            "chinh sach",
            "policy",
            "escalation",
            "state machine",
            "hoan tien trong bao lau",
            "doi tra",
            "return window",
        )
    )

    # 5. Revenue & Executive KPIs
    has_explicit_kpi = any(
        kw in folded
        for kw in (
            "doanh thu",
            "revenue",
            "net revenue",
            "aov",
            "kpi",
            "ai csat",
            "tong quan kinh doanh",
            "tinh hinh kinh doanh",
        )
    )
    has_revenue = has_explicit_kpi or ("hitl" in folded and not is_sop_or_policy)
    if has_revenue:
        intents.append(
            AdminOpsIntent(
                kind="REVENUE_KPI",
                tool_name="get_sales_analytics",
                tool_args={},
                summary_label_vi="Tổng quan doanh thu & KPIs",
                summary_label_en="Revenue & Executive KPIs",
            )
        )

    # 6. Order statistics filtered by payment method (COD / VNPay) or status
    has_order_kw = any(
        kw in folded
        for kw in (
            "don ",
            "don?",
            "order",
            "cod",
            "vnpay",
            "cho xu ly",
            "cho thanh toan",
            "dang xu ly",
            "dang giao",
            "da giao",
            "da huy",
            "don huy",
            "bi huy",
        )
    ) or folded.endswith("don")
    if has_order_kw and not is_sop_or_policy:
        args: dict[str, Any] = {"limit": 8}
        label_vi = "Tổng hợp đơn hàng"
        label_en = "Orders summary"
        has_specific_filter = False

        if "cod" in folded:
            args["paymentMethod"] = "COD"
            label_vi = "Đơn hàng COD"
            label_en = "COD orders"
            has_specific_filter = True
        elif "vnpay" in folded:
            args["paymentMethod"] = "VNPAY"
            label_vi = "Đơn hàng VNPay"
            label_en = "VNPay orders"
            has_specific_filter = True

        if any(kw in folded for kw in ("cho thanh toan", "pending payment", "chua thanh toan")):
            args["status"] = "PENDING_PAYMENT"
            label_vi += " chờ thanh toán"
            label_en += " pending payment"
            has_specific_filter = True
        elif any(kw in folded for kw in ("don huy", "bi huy", "da huy", "cancelled", "canceled")):
            args["status"] = "CANCELLED"
            label_vi += " đã hủy"
            label_en += " cancelled"
            has_specific_filter = True
        elif any(kw in folded for kw in ("cho xu ly", "dang xu ly", "pending", "processing")):
            args["status"] = "PENDING_OR_PROCESSING"
            label_vi += " đang chờ / xử lý"
            label_en += " pending/processing"
            has_specific_filter = True
        elif any(kw in folded for kw in ("dang giao", "shipping")):
            args["status"] = "SHIPPING"
            label_vi += " đang giao"
            label_en += " shipping"
            has_specific_filter = True
        elif any(kw in folded for kw in ("da giao", "delivered")):
            args["status"] = "DELIVERED"
            label_vi += " đã giao"
            label_en += " delivered"
            has_specific_filter = True
        elif any(kw in folded for kw in ("con bao nhieu", "con lai", "chua hoan tat", "remaining", "open", "active")):
            args["activeOnly"] = True
            label_vi += " đang mở (chưa hoàn tất)"
            label_en += " active (open)"
            has_specific_filter = True

        # Avoid adding generic ORDER_STATS when REVENUE_KPI already answered "doanh thu" without a specific order filter
        if not has_revenue or has_specific_filter:
            intents.append(
                AdminOpsIntent(
                    kind="ORDER_STATS",
                    tool_name="query_admin_orders",
                    tool_args=args,
                    summary_label_vi=label_vi,
                    summary_label_en=label_en,
                )
            )

    return intents


def detect_admin_ops_intent(message: str) -> AdminOpsIntent | None:
    """Backward-compatible single-intent accessor."""
    intents = detect_admin_ops_intents(message)
    return intents[0] if intents else None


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
    if intent.kind == "BEST_SELLERS":
        return _format_best_sellers(data or {}, locale)
    if intent.kind == "CUSTOMER_STATS":
        return _format_customer_stats(data or {}, locale)
    return ("Không có dữ liệu vận hành phù hợp.", [])


def format_multi_admin_ops_reply(
    pairs: list[tuple[AdminOpsIntent, Any]],
    *,
    locale: str = "vi",
) -> tuple[str, list[str]]:
    if len(pairs) == 1:
        return format_admin_ops_reply(pairs[0][0], pairs[0][1], locale=locale)
    sections: list[str] = []
    suggestions: list[str] = []
    for intent, data in pairs:
        part, sugg = format_admin_ops_reply(intent, data, locale=locale)
        sections.append(part)
        for s in sugg:
            if s not in suggestions:
                suggestions.append(s)
    return "\n\n---\n\n".join(sections), suggestions[:4]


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
                f"{STATUS_LABELS_VI.get(st, st)} (`{st}`): **{cnt}**"
                for st, cnt in breakdown.items()
            ]
            lines.append("- **Phân bổ trạng thái:** " + " · ".join(parts))

        if orders:
            lines.append("\n**Danh sách đơn gần nhất:**")
            for o in orders[:5]:
                oid = o.get("orderId")
                code = o.get("orderCode") or f"#NK-{int(oid):06d}"
                recip = o.get("recipientName") or "Khách hàng"
                st_raw = str(o.get("status") or "")
                st = STATUS_LABELS_VI.get(st_raw, st_raw)
                pm = o.get("paymentMethod") or ""
                tot = _format_vnd(o.get("total"))
                lines.append(f"- [{code}](/admin/order/{oid}) — {recip} · {st} · {pm} · **{tot}**")
        else:
            lines.append("\nHiện không có đơn hàng nào khớp bộ lọc này.")

        lines.append("\nXem toàn bộ danh sách tại [Quản lý đơn hàng](/admin/order/list).")
        return "\n".join(lines), [
            "Doanh thu và đơn hủy",
            "Top sản phẩm bán chạy nhất",
            "Có bao nhiêu khách hàng?",
        ]

    lines = [
        f"**{intent.summary_label_en}** (live database snapshot):",
        f"- **Count:** **{total} orders**",
        f"- **Total value:** **{amount}**",
    ]
    if breakdown:
        parts = [f"{st}: **{cnt}**" for st, cnt in breakdown.items()]
        lines.append("- **Status breakdown:** " + " · ".join(parts))
    if orders:
        lines.append("\n**Recent matching orders:**")
        for o in orders[:5]:
            oid = o.get("orderId")
            code = o.get("orderCode") or f"#NK-{int(oid):06d}"
            lines.append(
                f"- [{code}](/admin/order/{oid}) — {o.get('recipientName')} · {o.get('status')} · {o.get('paymentMethod')} · **{_format_vnd(o.get('total'))}**"
            )
    else:
        lines.append("\nNo orders currently match this filter.")
    lines.append("\nOpen all orders at [Order Management](/admin/order/list).")
    return "\n".join(lines), ["Current revenue KPIs", "Top selling products", "How many customers?"]


def _format_revenue_kpi(data: dict[str, Any], locale: str) -> tuple[str, list[str]]:
    net_rev = _format_vnd(data.get("netRevenueVnd"))
    total_orders = int(data.get("totalOrders") or 0)
    raw_hitl = data.get("hitlPending") if data.get("hitlPending") is not None else data.get("pendingHitlCount")
    hitl_pending = int(raw_hitl or 0)
    if "fewLeftProducts" in data or "outOfStockProducts" in data:
        depletion = int(data.get("fewLeftProducts") or 0) + int(data.get("outOfStockProducts") or 0)
    else:
        depletion = int(data.get("depletionWatchlistCount") or 0)
    csat = data.get("csatPercent") if data.get("csatPercent") is not None else data.get("aiCsatPercent")
    if csat is not None and data.get("totalFeedback") == 0:
        csat = None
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
            "Đơn COD nào đang chờ xử lý?",
            "Top sản phẩm bán chạy nhất",
            "Có bao nhiêu khách hàng?",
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
    return "\n".join(lines), ["How many COD orders remain?", "Top selling products", "How many customers?"]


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
            "Top sản phẩm bán chạy nhất",
            "Đơn COD nào đang chờ xử lý?",
            "Doanh thu và đơn hủy",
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
    return "\n".join(lines), ["Top selling products", "Current revenue KPIs"]


def _format_best_sellers(data: dict[str, Any], locale: str) -> tuple[str, list[str]]:
    counted = int(data.get("totalOrdersCounted") or 0)
    items = data.get("items") or []

    if locale == "vi":
        lines = [
            f"**Top sản phẩm bán chạy nhất** (tổng hợp từ **{counted} đơn** hợp lệ):",
        ]
        if items:
            for idx, it in enumerate(items[:8], 1):
                pid = it.get("productId")
                name = it.get("name") or f"Sản phẩm #{pid}"
                cat = it.get("category") or ""
                units = int(it.get("unitsSold") or 0)
                rev = _format_vnd(it.get("revenueVnd"))
                stock = int(it.get("currentStock") or 0)
                lines.append(
                    f"{idx}. [{name}](/admin/product/edit/{pid}) ({cat}) — **{units} đôi** · Doanh thu **{rev}** · Tồn kho: {stock}"
                )
        else:
            lines.append("- Chưa có dữ liệu đơn hàng hoàn tất để xếp hạng.")
        lines.append("\nQuản lý sản phẩm tại [Kho Hàng & Sản Phẩm](/admin/product/list).")
        return "\n".join(lines), ["Sản phẩm nào sắp hết hàng?", "Doanh thu và đơn hủy", "Có bao nhiêu khách hàng?"]

    lines = [f"**Top Best-Selling Products** (across **{counted}** valid orders):"]
    if items:
        for idx, it in enumerate(items[:8], 1):
            pid = it.get("productId")
            lines.append(
                f"{idx}. [{it.get('name')}](/admin/product/edit/{pid}) ({it.get('category')}) — **{it.get('unitsSold')} units** · **{_format_vnd(it.get('revenueVnd'))}** · Stock: {it.get('currentStock')}"
            )
    else:
        lines.append("- No completed order items yet.")
    lines.append("\nManage catalog at [Products](/admin/product/list).")
    return "\n".join(lines), ["Low stock products", "Current revenue KPIs", "How many customers?"]


def _format_customer_stats(data: dict[str, Any], locale: str) -> tuple[str, list[str]]:
    total = int(data.get("totalCustomers") or 0)
    new30 = int(data.get("newCustomersLast30Days") or 0)
    locked = int(data.get("lockedCustomers") or 0)
    staff = int(data.get("totalStaff") or 0)
    top_buyers = data.get("topBuyers") or []

    if locale == "vi":
        lines = [
            "**Tổng quan Khách hàng Nike Direct (dữ liệu trực tiếp):**",
            f"- **Tổng số khách hàng:** **{total} tài khoản**",
            f"- **Khách mới (30 ngày qua):** **{new30}**",
            f"- **Tài khoản bị khóa:** **{locked}** · **Nhân sự/Admin:** **{staff}**",
        ]
        if top_buyers:
            lines.append("\n**Top khách hàng chi tiêu cao nhất:**")
            for b in top_buyers[:5]:
                lines.append(
                    f"- **{b.get('fullName')}** (`{b.get('email')}`) — **{b.get('orderCount')} đơn** · **{_format_vnd(b.get('totalSpentVnd'))}**"
                )
        lines.append("\nXem chi tiết tại [Quản lý người dùng](/admin/users).")
        return "\n".join(lines), ["Top sản phẩm bán chạy nhất", "Doanh thu và đơn hủy", "Đơn COD nào đang chờ xử lý?"]

    lines = [
        "**Nike Direct Live Customer Summary:**",
        f"- **Total Customers:** **{total}**",
        f"- **New (Last 30 Days):** **{new30}**",
        f"- **Locked Accounts:** **{locked}** · **Staff/Admin:** **{staff}**",
    ]
    if top_buyers:
        lines.append("\n**Top Buyers:**")
        for b in top_buyers[:5]:
            lines.append(
                f"- **{b.get('fullName')}** (`{b.get('email')}`) — **{b.get('orderCount')} orders** · **{_format_vnd(b.get('totalSpentVnd'))}**"
            )
    lines.append("\nManage users at [User Management](/admin/users).")
    return "\n".join(lines), ["Top selling products", "Current revenue KPIs"]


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
        return msg, ["Đơn COD nào đang chờ xử lý?", "Doanh thu và đơn hủy"]

    oid = int(data["orderId"])
    st_raw = str(data.get("status") or "")
    st_vi = STATUS_LABELS_VI.get(st_raw, st_raw)
    pm = data.get("paymentMethod") or ""
    sm = data.get("shippingMethod") or ""
    total = _format_vnd(data.get("total"))
    recip = data.get("recipientName") or ""
    created = _format_dt(data.get("createdAt"))
    items = data.get("items") or []
    item_count = int(data.get("itemCount") or len(items))

    if locale == "vi":
        lines = [
            f"**Chi tiết đơn hàng [#NK-{oid:06d}](/admin/order/{oid}):**",
        ]
        if recip:
            lines.append(f"- **Người nhận:** **{recip}**")
        lines.append(f"- **Trạng thái:** **{st_vi}** (`{st_raw}`)")
        lines.append(f"- **Thanh toán / Vận chuyển:** **{pm}** · {sm}")
        lines.append(f"- **Tổng thanh toán:** **{total}** ({item_count} dòng sản phẩm)")
        if created:
            lines.append(f"- **Ngày tạo:** `{created}`")
        if items:
            lines.append("\n**Sản phẩm trong đơn:**")
            for it in items[:5]:
                meta = " / ".join(p for p in (it.get("color"), it.get("size")) if p)
                meta_str = f" ({meta})" if meta else ""
                lines.append(
                    f"- {it.get('productName')}{meta_str} × **{it.get('quantity')}** — {_format_vnd(it.get('lineTotal'))}"
                )
        lines.append(f"\nMở trang xử lý chi tiết tại [Đơn hàng #{oid}](/admin/order/{oid}).")
        return "\n".join(lines), ["Đơn COD nào đang chờ xử lý?", "Doanh thu và đơn hủy", "Top sản phẩm bán chạy nhất"]

    lines = [f"**Order [#NK-{oid:06d}](/admin/order/{oid}):**"]
    if recip:
        lines.append(f"- **Recipient:** **{recip}**")
    lines.append(f"- **Status:** **{st_raw}**")
    lines.append(f"- **Payment / Shipping:** **{pm}** · {sm}")
    lines.append(f"- **Total:** **{total}** ({item_count} line items)")
    if created:
        lines.append(f"- **Created:** `{created}`")
    if items:
        lines.append("\n**Items:**")
        for it in items[:5]:
            lines.append(f"- {it.get('productName')} × **{it.get('quantity')}** — {_format_vnd(it.get('lineTotal'))}")
    lines.append(f"\nOpen detail page at [Order #{oid}](/admin/order/{oid}).")
    return "\n".join(lines), ["How many COD orders remain?", "Current revenue KPIs"]
