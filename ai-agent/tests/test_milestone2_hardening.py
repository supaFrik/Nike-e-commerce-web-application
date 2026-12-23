from dataclasses import dataclass

import pytest

from app.orchestrator.agent import CallerContext, VietWearAgentOrchestrator
from app.orchestrator.recommendations import detect_recommendation_intent
from app.routing.router import RouteDecision
from app.orchestrator.storefront_ops import (
    detect_storefront_intent,
    format_policy_reply,
)


@dataclass
class FakeResult:
    ok: bool
    status_code: int
    data: object = None
    error: str | None = None


class FakeMcp:
    def __init__(self, *, manifest=None, manifest_error=None, results=None, invoke_error=None):
        self.manifest = manifest or []
        self.manifest_error = manifest_error
        self.results = results or {}
        self.invoke_error = invoke_error
        self.calls = []

    async def fetch_manifest(self):
        if self.manifest_error:
            raise self.manifest_error
        return self.manifest

    async def invoke(self, name, args, **kwargs):
        self.calls.append((name, args))
        if self.invoke_error:
            raise self.invoke_error
        return self.results.get(name, FakeResult(False, 500, error="upstream failure"))


@pytest.fixture
def caller():
    return CallerContext("42", ["ROLE_USER"], "session-1", "jwt")


def test_payment_policy_detects_sepay_vietqr_and_mentions_all_methods():
    intent = detect_storefront_intent("Thanh toán bằng SePay VietQR chuyển khoản ngân hàng thế nào?")
    assert intent is not None and intent.policy_topic == "payment"
    vi, _ = format_policy_reply("payment", "vi")
    en, _ = format_policy_reply("payment", "en")
    for text in (vi, en):
        assert "COD" in text
        assert "VNPay" in text
        assert "SePay" in text
        assert "VietQR" in text


def test_shipping_policy_states_threshold_and_all_below_threshold_fees():
    for locale, expected in (
        ("vi", ("1.500.000₫", "30.000₫", "50.000₫", "In-Store Pickup", "0₫")),
        ("en", ("1,500,000₫", "30,000₫", "50,000₫", "In-Store Pickup", "0₫")),
    ):
        message, _ = format_policy_reply("shipping", locale)
        assert all(part in message for part in expected)


def test_returns_policy_uses_real_processing_status_terms():
    vi, _ = format_policy_reply("returns", "vi")
    en, _ = format_policy_reply("returns", "en")
    for text in (vi, en):
        assert "PAID" in text
        assert "PROCESSING" in text
        assert "SHIPPING" in text
        assert "CONFIRMED" not in text


@pytest.mark.asyncio
async def test_list_orders_manifest_failure_is_honest(caller):
    agent = VietWearAgentOrchestrator(mcp_client=FakeMcp(manifest_error=TimeoutError()))
    intent = detect_storefront_intent("my orders")
    answer, _, calls = await agent._handle_storefront_intent(intent, "my orders", caller, "en")
    assert "/contact" in answer
    assert "temporarily unavailable" in answer.lower()
    assert calls and calls[0]["outcome"] == "err"


@pytest.mark.asyncio
async def test_order_status_404_is_non_enumerating_but_500_is_unavailable(caller):
    intent = detect_storefront_intent("check order #12")
    not_found = VietWearAgentOrchestrator(
        mcp_client=FakeMcp(results={"get_order_status": FakeResult(False, 404)})
    )
    answer_404, _, calls_404 = await not_found._handle_storefront_intent(intent, "check order #12", caller, "en")
    assert "not found in your account" in answer_404
    assert "/contact" not in answer_404
    assert calls_404[0]["outcome"] == "err"

    unavailable = VietWearAgentOrchestrator(
        mcp_client=FakeMcp(results={"get_order_status": FakeResult(False, 500)})
    )
    answer_500, _, calls_500 = await unavailable._handle_storefront_intent(intent, "check order #12", caller, "en")
    assert "temporarily unavailable" in answer_500.lower()
    assert "/contact" in answer_500
    assert calls_500[0]["outcome"] == "err"


@pytest.mark.asyncio
async def test_cancel_and_refund_transport_failures_are_unavailable(caller):
    agent = VietWearAgentOrchestrator(mcp_client=FakeMcp(invoke_error=ConnectionError()))
    for message in ("confirm cancel order #12", "request refund order #12"):
        intent = detect_storefront_intent(message)
        answer, _, calls = await agent._handle_storefront_intent(intent, message, caller, "en")
        assert "temporarily unavailable" in answer.lower()
        assert "/contact" in answer
        assert calls and calls[0]["outcome"] == "err"


@pytest.mark.asyncio
async def test_cancel_preview_and_vi_unavailable_messages_are_localized(caller):
    agent = VietWearAgentOrchestrator(mcp_client=FakeMcp(invoke_error=ConnectionError()))
    intent = detect_storefront_intent("hủy đơn #12")
    answer, _, calls = await agent._handle_storefront_intent(intent, "hủy đơn #12", caller, "vi")
    assert "tra cứu đơn hàng" in answer
    assert "look up" not in answer.lower()
    assert "/contact" in answer
    assert calls and calls[0]["outcome"] == "err"


def test_recommendation_extracts_size():
    intent = detect_recommendation_intent("gợi ý giày chạy bộ nam size 42")
    assert intent is not None
    assert intent.size == "42"


def test_shared_cache_policy_bypasses_private_admin_live_tool_and_guardrail_turns():
    route = RouteDecision("tier1_faq", "m", "m", False, False, False)
    allowed = VietWearAgentOrchestrator.should_use_shared_cache("storefront", route, [], None, "What is your return policy?")
    assert allowed is True
    assert VietWearAgentOrchestrator.should_use_shared_cache("admin", route, [], None, "policy") is False
    assert VietWearAgentOrchestrator.should_use_shared_cache("storefront", route, [{"name": "x"}], None, "policy") is False
    assert VietWearAgentOrchestrator.should_use_shared_cache("storefront", route, [], None, "my payment history") is False
    assert VietWearAgentOrchestrator.should_use_shared_cache("storefront", route, [], "PROMPT_INJECTION_BLOCKED", "policy") is False
    live = RouteDecision("tier2_standard", "m", "m", True, True, False)
    assert VietWearAgentOrchestrator.should_use_shared_cache("storefront", live, [], None, "stock") is False
