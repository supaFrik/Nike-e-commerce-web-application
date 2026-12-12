"""Unit tests for custom AI chat upgrades: no-diacritics VN locale, multi-intent Admin ops,
Storefront order/cancel/policy router, and greeting+capabilities conversational matching.
"""

from app.orchestrator.admin_ops import (
    detect_admin_ops_intents,
    format_multi_admin_ops_reply,
)
from app.orchestrator.conversational import match_conversational
from app.orchestrator.locale import detect_locale
from app.orchestrator.storefront_ops import (
    detect_storefront_intent,
    format_order_cancel_preview,
    format_policy_reply,
)


def test_unaccented_vietnamese_locale_detection():
    assert detect_locale("don cod nao dang cho xu ly?") == "vi"
    assert detect_locale("top san pham ban chay nhat") == "vi"
    assert detect_locale("co bao nhieu khach hang?") == "vi"
    assert detect_locale("doanh thu va don huy") == "vi"
    assert detect_locale("tu van giay chay bo nam duoi 3 trieu") == "vi"
    assert detect_locale("chinh sach doi tra nhu the nao?") == "vi"
    assert detect_locale("toi muon huy don hang #1") == "vi"
    assert detect_locale("tra cuu don #1") == "vi"
    assert detect_locale("How many COD orders remain?") == "en"
    assert detect_locale("Recommend running shoes under 3m") == "en"


def test_conversational_greeting_plus_capabilities_unaccented():
    rep = match_conversational("chao ban, ban lam duoc gi?", channel="admin", detected_locale="vi")
    assert rep is not None
    assert rep.intent == "capabilities"
    assert rep.locale == "vi"
    assert "Top sản phẩm bán chạy" in rep.answer


def test_admin_multi_intent_revenue_and_cancelled():
    intents = detect_admin_ops_intents("doanh thu va don huy")
    kinds = [i.kind for i in intents]
    assert "REVENUE_KPI" in kinds
    assert "ORDER_STATS" in kinds
    cancel_intent = [i for i in intents if i.kind == "ORDER_STATS"][0]
    assert cancel_intent.tool_args.get("status") == "CANCELLED"

    reply, _sugg = format_multi_admin_ops_reply(
        [
            (intents[0], {"netRevenueVnd": 24500000, "totalOrders": 11}),
            (cancel_intent, {"totalMatching": 2, "totalAmountVnd": 1500000, "statusBreakdown": {"CANCELLED": 2}, "orders": []}),
        ],
        locale="vi",
    )
    assert "24.500.000₫" in reply
    assert "2 đơn hàng" in reply


def test_admin_best_sellers_and_customer_stats_intents():
    bs = detect_admin_ops_intents("top san pham ban chay nhat")
    assert len(bs) == 1 and bs[0].tool_name == "get_best_selling_products"

    cs = detect_admin_ops_intents("co bao nhieu khach hang?")
    assert len(cs) == 1 and cs[0].tool_name == "get_customer_summary"

    cod = detect_admin_ops_intents("don cod nao dang cho xu ly?")
    assert len(cod) == 1
    assert cod[0].tool_args.get("paymentMethod") == "COD"
    assert cod[0].tool_args.get("status") == "PENDING_OR_PROCESSING"


def test_storefront_cancel_and_policy_intents():
    c = detect_storefront_intent("toi muon huy don hang #1")
    assert c is not None
    assert c.kind == "ORDER_CANCEL"
    assert c.order_id == 1

    cc = detect_storefront_intent("Xác nhận hủy đơn #1")
    assert cc is not None
    assert cc.kind == "ORDER_CANCEL_CONFIRM"
    assert cc.order_id == 1

    p = detect_storefront_intent("chinh sach doi tra nhu the nao?")
    assert p is not None
    assert p.kind == "POLICY_FAQ"
    assert p.policy_topic == "returns"

    pol_msg, _ = format_policy_reply("returns", "vi")
    assert "[Liên hệ hỗ trợ](/contact)" in pol_msg
    assert "30 ngày" in pol_msg

    prev_msg, prev_sugg = format_order_cancel_preview(
        {"orderId": 1, "status": "PROCESSING", "paymentMethod": "COD", "total": 1004572},
        1,
        "vi",
    )
    assert "#NK-000001" in prev_msg
    assert "HITL" in prev_msg
    assert "Xác nhận hủy đơn #1" in prev_sugg
