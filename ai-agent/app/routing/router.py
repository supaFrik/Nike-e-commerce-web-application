import time
from dataclasses import dataclass
from pathlib import Path
from typing import Any

import httpx
import yaml

from app.config import settings

STATIC_FAQ_HINTS = (
    "size guide", "size chart", "chọn size", "chon size", "bảng size",
    "bang size", "đo chân", "do chan", "chính sách đổi trả", "return policy",
    "bảo hành", "warranty",
)
LIVE_TRANSACTIONAL_HINTS = (
    "stock", "còn hàng", "giá", "price", "order", "đơn hàng",
    "coupon", "mã giảm", "vnpay", "payment", "thanh toán", "cart", "giỏ hàng",
    "customer 360", "khách hàng", "tồn kho",
    "recommend", "suggest", "gợi ý", "tư vấn", "football", "soccer", "đá bóng",
    "bóng đá", "running", "chạy bộ", "basketball", "bóng rổ", "tennis", "golf",
    "workout", "gym", "sneaker", "giày",
)
COMPLEX_HINTS = (
    "refund", "hoàn tiền", "complaint", "khiếu nại", "dispute", "tranh chấp",
    "cancel", "hủy đơn", "broken", "lỗi", "manager", "quản lý", "escalat",
)


@dataclass(frozen=True)
class RouteDecision:
    tier: str
    primary_model: str
    fallback_model: str
    allow_tools: bool
    is_live_transactional: bool
    full_buffer_guardrail: bool


def build_litellm_target(
    provider: str,
    model: str,
    api_base: str | None = None,
    api_key: str | None = None,
) -> tuple[str, dict[str, Any]]:
    """Normalize provider/model/base/key into LiteLLM model string + extra kwargs."""
    prov = (provider or "openrouter").strip().lower()
    raw_model = (model or "").strip()
    extra: dict[str, Any] = {}

    if prov == "openrouter":
        m = raw_model or "meta-llama/llama-3.3-70b-instruct:free"
        if not m.startswith("openai/"):
            m = f"openai/{m}"
        extra["api_base"] = (api_base or "https://openrouter.ai/api/v1").strip()
        if api_key and api_key.strip():
            extra["api_key"] = api_key.strip()
        extra["extra_headers"] = {
            "HTTP-Referer": "https://vietwear.pro.vn",
            "X-Title": "VietWear AI",
        }
        return m, extra

    if prov == "groq":
        m = raw_model or "llama-3.3-70b-versatile"
        if not m.startswith("openai/"):
            m = f"openai/{m}"
        extra["api_base"] = (api_base or "https://api.groq.com/openai/v1").strip()
        if api_key and api_key.strip():
            extra["api_key"] = api_key.strip()
        return m, extra

    if prov == "openai":
        m = raw_model or "gpt-4o-mini"
        if not m.startswith("openai/"):
            m = f"openai/{m}"
        if api_key and api_key.strip():
            extra["api_key"] = api_key.strip()
        if api_base and api_base.strip():
            extra["api_base"] = api_base.strip()
        return m, extra

    if prov == "gemini":
        m = raw_model or "gemini-2.5-flash"
        if not m.startswith("gemini/"):
            m = f"gemini/{m}"
        if api_key and api_key.strip():
            extra["api_key"] = api_key.strip()
        return m, extra

    # openai_compatible (GitHub Models, Cerebras, Together, custom proxy)
    m = raw_model or "gpt-4o-mini"
    if not m.startswith("openai/"):
        m = f"openai/{m}"
    if api_base and api_base.strip():
        extra["api_base"] = api_base.strip()
    if api_key and api_key.strip():
        extra["api_key"] = api_key.strip()
    return m, extra


class ModelRouter:
    """Tiered LiteLLM router with dynamic /admin/ai/settings hot-swap, fallback, and daily spend cap."""

    RUNTIME_CACHE_TTL_SECONDS = 15.0

    def __init__(self, routing_config_path: Path | None = None):
        cfg_path = routing_config_path or (settings.config_dir / "routing.yaml")
        self.cfg: dict[str, Any] = yaml.safe_load(cfg_path.read_text(encoding="utf-8")) if cfg_path.exists() else {}
        self.daily_spend_usd: float = 0.0
        self._runtime_cfg: dict[str, Any] | None = None
        self._runtime_fetched_at: float = 0.0

    @property
    def limits(self) -> dict[str, Any]:
        return self.cfg.get("limits", {})

    def invalidate_runtime_cache(self) -> None:
        self._runtime_cfg = None
        self._runtime_fetched_at = 0.0

    async def fetch_runtime_config(self) -> dict[str, Any] | None:
        now = time.monotonic()
        if self._runtime_cfg is not None and (now - self._runtime_fetched_at) < self.RUNTIME_CACHE_TTL_SECONDS:
            return self._runtime_cfg
        try:
            url = f"{settings.spring_internal_url.rstrip('/')}/internal/ai/runtime-llm-config"
            async with httpx.AsyncClient(timeout=2.0) as client:
                resp = await client.get(
                    url,
                    headers={"X-Internal-Service-Token": settings.ai_internal_service_token},
                )
                if resp.status_code == 200:
                    data = resp.json()
                    if isinstance(data, dict) and data.get("provider"):
                        self._runtime_cfg = data
                        self._runtime_fetched_at = now
                        return data
        except Exception:
            pass
        return self._runtime_cfg

    def classify(self, message: str, *, channel: str) -> RouteDecision:
        lowered = message.lower()
        tiers = self.cfg.get("tiers", {})
        is_complex = channel == "admin" or any(k in lowered for k in COMPLEX_HINTS)
        is_static_faq = (not is_complex) and any(k in lowered for k in STATIC_FAQ_HINTS)
        is_live = (not is_static_faq) and any(k in lowered for k in LIVE_TRANSACTIONAL_HINTS)

        if is_complex:
            t = tiers.get("tier3_complex", {})
            return RouteDecision(
                tier="tier3_complex",
                primary_model=t.get("primary", "gemini/gemini-2.5-pro"),
                fallback_model=t.get("fallback", "openai/gpt-4o"),
                allow_tools=True,
                is_live_transactional=True,
                full_buffer_guardrail=True,
            )
        if is_live:
            t = tiers.get("tier2_standard", {})
            return RouteDecision(
                tier="tier2_standard",
                primary_model=t.get("primary", "gemini/gemini-2.5-flash"),
                fallback_model=t.get("fallback", "openai/gpt-4o-mini"),
                allow_tools=True,
                is_live_transactional=True,
                full_buffer_guardrail=False,
            )
        t = tiers.get("tier1_faq", {})
        return RouteDecision(
            tier="tier1_faq",
            primary_model=t.get("primary", "gemini/gemini-2.5-flash-lite"),
            fallback_model=t.get("fallback", "openai/gpt-4o-mini"),
            allow_tools=False,
            is_live_transactional=False,
            full_buffer_guardrail=False,
        )

    def check_budget(self) -> bool:
        cap = float(self.limits.get("daily_budget_usd", 25.0))
        return self.daily_spend_usd < cap

    async def complete(
        self,
        route: RouteDecision,
        messages: list[dict[str, Any]],
        *,
        channel: str,
        tools: list[dict[str, Any]] | None = None,
    ) -> dict[str, Any]:
        if not self.check_budget():
            raise RuntimeError("DAILY_BUDGET_EXCEEDED")

        import litellm

        max_tokens = int(
            self.limits.get("max_output_tokens_admin", 1500)
            if channel == "admin"
            else self.limits.get("max_output_tokens_storefront", 800)
        )
        timeout = float(self.limits.get("provider_timeout_seconds", 8.0))

        base_kwargs: dict[str, Any] = {
            "messages": messages,
            "max_tokens": max_tokens,
            "timeout": timeout,
        }
        if route.allow_tools and tools:
            base_kwargs["tools"] = tools

        candidates: list[tuple[str, dict[str, Any]]] = []
        runtime_cfg = await self.fetch_runtime_config()
        if runtime_cfg:
            dyn_model, dyn_extra = build_litellm_target(
                provider=str(runtime_cfg.get("provider", "openrouter")),
                model=str(runtime_cfg.get("model", "")),
                api_base=runtime_cfg.get("apiBase"),
                api_key=runtime_cfg.get("apiKey"),
            )
            if isinstance(runtime_cfg.get("temperature"), (int, float)):
                dyn_extra["temperature"] = float(runtime_cfg["temperature"])
            candidates.append((dyn_model, dyn_extra))

        candidates.append((route.primary_model, {}))
        candidates.append((route.fallback_model, {}))

        last_err: Exception | None = None
        for model, extra in candidates:
            try:
                call_kwargs = {**base_kwargs, **extra}
                resp = await litellm.acompletion(model=model, **call_kwargs)
                usage = getattr(resp, "usage", None)
                prompt_tokens = getattr(usage, "prompt_tokens", 0) or 0
                completion_tokens = getattr(usage, "completion_tokens", 0) or 0
                cost_usd = self._estimate_cost(model, prompt_tokens, completion_tokens)
                self.daily_spend_usd += cost_usd
                choice = resp.choices[0].message
                return {
                    "model": model,
                    "content": choice.content or "",
                    "tool_calls": getattr(choice, "tool_calls", None) or [],
                    "prompt_tokens": prompt_tokens,
                    "completion_tokens": completion_tokens,
                    "cost_usd": cost_usd,
                }
            except Exception as ex:
                last_err = ex
                continue
        raise RuntimeError(f"All LLM providers failed: {last_err}")

    @staticmethod
    def _estimate_cost(model: str, in_tok: int, out_tok: int) -> float:
        m = model.lower()
        if m.endswith(":free") or ":free" in m:
            return 0.0
        if "flash-lite" in m:
            return (in_tok * 0.0000001) + (out_tok * 0.0000004)
        if "flash" in m or "mini" in m:
            return (in_tok * 0.00000015) + (out_tok * 0.0000006)
        return (in_tok * 0.0000025) + (out_tok * 0.00001)
