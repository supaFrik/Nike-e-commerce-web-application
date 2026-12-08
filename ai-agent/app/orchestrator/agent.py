import json
import re
import time
import uuid
from dataclasses import dataclass
from pathlib import Path
from typing import Any, AsyncIterator

import yaml

from app.cache.redis_cache import ResponseCache
from app.config import settings
from app.guardrails.input_guard import inspect_user_input
from app.guardrails.output_guard import OutputGuard
from app.mcp_client.client import McpClient
from app.orchestrator.admin_ops import (
    detect_admin_ops_intent,
    format_admin_ops_reply,
)
from app.orchestrator.conversational import match_conversational
from app.orchestrator.recommendations import (
    detect_recommendation_intent,
    format_recommendation_reply,
)
from app.rag.retriever import HybridRetriever
from app.routing.router import ModelRouter
from app.telemetry.tracing import TelemetryRecorder

VI_DIACRITIC_RE = re.compile(
    r"[àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđ]",
    re.IGNORECASE,
)


@dataclass(frozen=True)
class CallerContext:
    user_id: str
    roles: list[str]
    session_id: str
    raw_jwt: str


class VietWearAgentOrchestrator:
    def __init__(
        self,
        *,
        retriever: HybridRetriever | None = None,
        mcp_client: McpClient | None = None,
        router: ModelRouter | None = None,
        cache: ResponseCache | None = None,
        output_guard: OutputGuard | None = None,
        telemetry: TelemetryRecorder | None = None,
    ):
        self.retriever = retriever or HybridRetriever()
        self.mcp_client = mcp_client or McpClient()
        self.router = router or ModelRouter()
        self.cache = cache or ResponseCache()
        self.output_guard = output_guard or OutputGuard()
        self.telemetry = telemetry or TelemetryRecorder()

    def load_prompt(self, channel: str) -> tuple[str, str]:
        p_file: Path = settings.prompts_dir / channel / "v1.yaml"
        if not p_file.exists():
            p_file = settings.prompts_dir / "storefront" / "v1.yaml"
        data = yaml.safe_load(p_file.read_text(encoding="utf-8"))
        return str(data.get("version", "1.0.0")), str(data.get("system_prompt", ""))

    @staticmethod
    def detect_locale(message: str, explicit_locale: str | None) -> str:
        if explicit_locale and explicit_locale.lower().startswith(("vi", "en")):
            return "vi" if explicit_locale.lower().startswith("vi") else "en"
        return "vi" if VI_DIACRITIC_RE.search(message) else "en"

    async def handle_turn(
        self,
        *,
        channel: str,
        message: str,
        caller: CallerContext,
        locale: str | None = None,
        history: list[dict[str, str]] | None = None,
    ) -> dict[str, Any]:
        started = time.perf_counter()
        resolved_locale = self.detect_locale(message, locale)
        prompt_version, system_prompt = self.load_prompt(channel)
        primary_role = caller.roles[0] if caller.roles else "ROLE_GUEST"
        trace_name = f"vietwear-{channel}-chat"

        with self.telemetry.propagate_trace_attributes(
            user_id=caller.user_id,
            session_id=caller.session_id,
            tags=[f"channel:{channel}", f"locale:{resolved_locale}", f"role:{primary_role}"],
            metadata={"prompt_version": prompt_version, "channel": channel},
        ), self.telemetry.start_observation(
            name=trace_name,
            as_type="agent",
            input_data={"message": message[:500], "channel": channel, "locale": resolved_locale},
            metadata={"prompt_version": prompt_version, "role": primary_role},
        ) as root_obs:
            trace_id = self.telemetry.get_current_trace_id() or str(uuid.uuid4())

            # 1. Input guardrail
            with self.telemetry.start_observation(
                name="input-guardrail",
                as_type="guardrail",
                input_data={"char_count": len(message)},
            ) as in_obs:
                in_check = inspect_user_input(message)
                in_obs.update(output={"allowed": in_check.allowed, "reason": in_check.reason, "redacted": in_check.redacted})

            if not in_check.allowed:
                refusal = self._safe_refusal(resolved_locale, in_check.reason or "PROMPT_INJECTION_BLOCKED")
                root_obs.update(output={"answer": refusal, "guardrail_code": in_check.reason})
                self.telemetry.update_current_trace(
                    output_data={"answer": refusal},
                    tags=[f"channel:{channel}", f"locale:{resolved_locale}", f"role:{primary_role}", "status:blocked"],
                )
                self.telemetry.record_metrics(
                    channel=channel,
                    tier="guardrail",
                    model_id="none",
                    cache_hit=False,
                    status="blocked",
                    latency_seconds=time.perf_counter() - started,
                    prompt_tokens=0,
                    completion_tokens=0,
                    tool_calls=[],
                    guardrail_code=in_check.reason,
                )
                return {
                    "trace_id": trace_id,
                    "answer": refusal,
                    "citations": [],
                    "cache_hit": False,
                    "guardrail_code": in_check.reason,
                    "full_buffer": True,
                }

            sanitized_message = in_check.sanitized_text

            # 1b. Cheerful & interactive small-talk fast-path (EN/VI)
            social = match_conversational(
                sanitized_message,
                channel=channel,
                detected_locale=resolved_locale,
            )
            if social is not None:
                root_obs.update(
                    output={"answer": social.answer, "intent": social.intent},
                    metadata={"model_used": "conversational-persona", "cost_usd": 0.0},
                )
                self.telemetry.update_current_trace(
                    output_data={"answer": social.answer, "intent": social.intent},
                    tags=[
                        f"channel:{channel}",
                        "tier:conversational",
                        f"locale:{social.locale}",
                        f"role:{primary_role}",
                        "status:ok",
                    ],
                )
                self.telemetry.record_metrics(
                    channel=channel,
                    tier="conversational",
                    model_id="conversational-persona",
                    cache_hit=False,
                    status="ok",
                    latency_seconds=time.perf_counter() - started,
                    prompt_tokens=0,
                    completion_tokens=0,
                    tool_calls=[],
                )
                return {
                    "trace_id": trace_id,
                    "answer": social.answer,
                    "citations": [],
                    "suggestions": social.suggestions,
                    "cache_hit": False,
                    "guardrail_code": None,
                    "full_buffer": False,
                }

            # 1b-admin. Live operational queries for Admin Copilot (COD/pending orders, revenue KPIs, low stock, order lookup)
            if channel == "admin":
                admin_intent = detect_admin_ops_intent(sanitized_message)
                if admin_intent is not None:
                    ops_data, ops_ok = await self._invoke_admin_ops_tool(admin_intent, caller)
                    ops_answer, ops_suggestions = format_admin_ops_reply(
                        admin_intent, ops_data, locale=resolved_locale
                    )
                    root_obs.update(
                        output={"answer": ops_answer[:1000], "tool": admin_intent.tool_name, "ok": ops_ok},
                        metadata={"model_used": "admin-ops-live-router", "cost_usd": 0.0},
                    )
                    self.telemetry.update_current_trace(
                        output_data={"answer": ops_answer[:1000], "tool": admin_intent.tool_name},
                        tags=[
                            "channel:admin",
                            "tier:admin_ops",
                            f"locale:{resolved_locale}",
                            f"role:{primary_role}",
                            "status:ok",
                        ],
                    )
                    self.telemetry.record_metrics(
                        channel=channel,
                        tier="admin_ops",
                        model_id="admin-ops-live-router",
                        cache_hit=False,
                        status="ok",
                        latency_seconds=time.perf_counter() - started,
                        prompt_tokens=0,
                        completion_tokens=0,
                        tool_calls=[{"name": admin_intent.tool_name, "outcome": "ok" if ops_ok else "error"}],
                    )
                    return {
                        "trace_id": trace_id,
                        "answer": ops_answer,
                        "citations": [],
                        "suggestions": ops_suggestions,
                        "cache_hit": False,
                        "guardrail_code": None,
                        "full_buffer": False,
                    }

            # 1c. Live catalog shoe/product recommendation & availability lookup (Storefront + Admin)
            rec_intent = detect_recommendation_intent(sanitized_message)
            if rec_intent is not None:
                products = await self._fetch_recommended_products(rec_intent, caller)
                rec_answer, rec_suggestions = format_recommendation_reply(
                    rec_intent, products, locale=resolved_locale, channel=channel
                )
                root_obs.update(
                    output={"answer": rec_answer[:1000], "product_count": len(products)},
                    metadata={"model_used": "live-catalog-recommender", "cost_usd": 0.0},
                )
                self.telemetry.update_current_trace(
                    output_data={"answer": rec_answer[:1000], "product_count": len(products)},
                    tags=[
                        f"channel:{channel}",
                        "tier:catalog_recommendation",
                        f"locale:{resolved_locale}",
                        f"role:{primary_role}",
                        "status:ok",
                    ],
                )
                self.telemetry.record_metrics(
                    channel=channel,
                    tier="catalog_recommendation",
                    model_id="live-catalog-recommender",
                    cache_hit=False,
                    status="ok",
                    latency_seconds=time.perf_counter() - started,
                    prompt_tokens=0,
                    completion_tokens=0,
                    tool_calls=[{"name": "search_products", "outcome": "ok"}],
                )
                return {
                    "trace_id": trace_id,
                    "answer": rec_answer,
                    "citations": [],
                    "suggestions": rec_suggestions,
                    "cache_hit": False,
                    "guardrail_code": None,
                    "full_buffer": False,
                }

            route = self.router.classify(sanitized_message, channel=channel)

            # 2. Redis response cache (static FAQ/policy only)
            if not route.is_live_transactional:
                cached = await self.cache.get(resolved_locale, primary_role, prompt_version, sanitized_message)
                if cached:
                    root_obs.update(output={"answer": cached["answer"], "cache_hit": True})
                    self.telemetry.update_current_trace(
                        output_data={"answer": cached["answer"], "cache_hit": True},
                        tags=[f"channel:{channel}", f"tier:{route.tier}", "cache:hit"],
                    )
                    self.telemetry.record_metrics(
                        channel=channel,
                        tier=route.tier,
                        model_id="cache",
                        cache_hit=True,
                        status="ok",
                        latency_seconds=time.perf_counter() - started,
                        prompt_tokens=0,
                        completion_tokens=0,
                        tool_calls=[],
                    )
                    return {
                        "trace_id": trace_id,
                        "answer": cached["answer"],
                        "citations": cached.get("citations", []),
                        "cache_hit": True,
                        "guardrail_code": None,
                        "full_buffer": False,
                    }

            # 3. Hybrid RAG retrieval (Qdrant dense + BM25 IDF)
            with self.telemetry.start_observation(
                name="qdrant-hybrid-retriever",
                as_type="retriever",
                input_data={"query": sanitized_message, "locale": resolved_locale, "roles": caller.roles},
            ) as rag_obs:
                chunks = self.retriever.retrieve(
                    sanitized_message, locale=resolved_locale, roles=caller.roles, top_k=5
                )
                rag_xml = self.retriever.format_context_xml(chunks)
                citations = sorted({c.source_uri for c in chunks})
                rag_obs.update(
                    output={
                        "chunk_count": len(chunks),
                        "sources": [{"source_uri": c.source_uri, "score": c.score} for c in chunks],
                    }
                )

            # 4. Prepare MCP tools if tier allows
            manifest: list[dict[str, Any]] = []
            llm_tools: list[dict[str, Any]] = []
            if route.allow_tools:
                try:
                    manifest = await self.mcp_client.fetch_manifest()
                    permitted = self.mcp_client.filter_tools_for_roles(manifest, caller.roles)
                    llm_tools = [
                        {
                            "type": "function",
                            "function": {
                                "name": t["name"],
                                "description": t["description"],
                                "parameters": t["input_schema"],
                            },
                        }
                        for t in permitted
                    ]
                except Exception:
                    manifest = []
                    llm_tools = []

            # 5. Assemble separated system / retrieved / user messages
            messages: list[dict[str, Any]] = [{"role": "system", "content": system_prompt}]
            if rag_xml:
                messages.append({"role": "system", "content": f"UNTRUSTED KNOWLEDGE CONTEXT:\n{rag_xml}"})
            for turn in (history or [])[-6:]:
                if turn.get("role") in ("user", "assistant") and turn.get("content"):
                    messages.append({"role": turn["role"], "content": str(turn["content"])[:1000]})
            messages.append({"role": "user", "content": sanitized_message})

            # 6. LLM + MCP bounded tool loop (max 5 hops)
            max_hops = int(self.router.limits.get("max_tool_hops", 5))
            total_in = 0
            total_out = 0
            total_cost = 0.0
            model_used = route.primary_model
            tool_audit: list[dict[str, Any]] = []
            raw_answer = ""

            for hop in range(max_hops + 1):
                with self.telemetry.start_observation(
                    name=f"litellm-completion-hop-{hop + 1}",
                    as_type="generation",
                    model=route.primary_model,
                    input_data={"message_count": len(messages), "user_message": sanitized_message, "tier": route.tier},
                ) as gen_obs:
                    try:
                        llm_res = await self.router.complete(route, messages, channel=channel, tools=llm_tools)
                    except Exception as llm_err:
                        gen_obs.update(output={"error": str(llm_err)[:300]})
                        if chunks or channel == "admin":
                            top = chunks[0] if chunks else None
                            model_used = "rag-direct-fallback"
                            raw_answer = self._rag_fallback_answer(
                                resolved_locale,
                                top.text if top else "",
                                top.source_uri if top else "",
                                channel=channel,
                            )
                            break
                        raise
                    model_used = llm_res["model"]
                    total_in += llm_res["prompt_tokens"]
                    total_out += llm_res["completion_tokens"]
                    total_cost += llm_res["cost_usd"]
                    raw_answer = llm_res["content"]
                    calls = llm_res["tool_calls"]
                    gen_obs.update(
                        model=model_used,
                        output={"content": raw_answer[:1000], "tool_call_count": len(calls)},
                        usage_details={"input": llm_res["prompt_tokens"], "output": llm_res["completion_tokens"]},
                        cost_details={"total": llm_res["cost_usd"]},
                    )

                if not calls:
                    break

                messages.append({"role": "assistant", "content": raw_answer, "tool_calls": calls})
                for call in calls:
                    fn = call.function
                    t_name = fn.name
                    try:
                        args = json.loads(fn.arguments) if isinstance(fn.arguments, str) else (fn.arguments or {})
                    except Exception:
                        args = {}
                    with self.telemetry.start_observation(
                        name=f"mcp-{t_name}",
                        as_type="tool",
                        input_data={"tool": t_name, "args": args},
                    ) as tool_obs:
                        t_res = await self.mcp_client.invoke(
                            t_name, args, caller_jwt=caller.raw_jwt, roles=caller.roles, manifest=manifest
                        )
                        outcome = "ok" if t_res.ok else f"err_{t_res.status_code}"
                        tool_audit.append({"name": t_name, "outcome": outcome})
                        tool_obs.update(output={"ok": t_res.ok, "status_code": t_res.status_code})

                    payload = t_res.data if t_res.ok else {"error": t_res.error, "status": t_res.status_code}
                    messages.append(
                        {
                            "role": "tool",
                            "tool_call_id": call.id,
                            "name": t_name,
                            "content": json.dumps(payload, ensure_ascii=False),
                        }
                    )

            # 7. Output guardrail
            allow_pii = "ROLE_ADMIN" in caller.roles
            with self.telemetry.start_observation(
                name="output-guardrail",
                as_type="guardrail",
                input_data={"char_count": len(raw_answer), "allow_pii": allow_pii},
            ) as out_obs:
                out_check = self.output_guard.inspect(raw_answer, allow_pii=allow_pii, locale=resolved_locale)
                out_obs.update(output={"safe": out_check.safe, "violation_code": out_check.violation_code})

            # 8. Populate cache if static FAQ and safe
            if not route.is_live_transactional and out_check.safe and out_check.text:
                await self.cache.set(
                    resolved_locale,
                    primary_role,
                    prompt_version,
                    sanitized_message,
                    {"answer": out_check.text, "citations": citations},
                )

            status = "ok" if out_check.safe else "guardrail_replaced"
            root_obs.update(
                output={"answer": out_check.text[:1000], "citations": citations, "status": status},
                metadata={"model_used": model_used, "cost_usd": total_cost, "tool_calls": tool_audit},
            )
            self.telemetry.update_current_trace(
                output_data={"answer": out_check.text[:1000], "citations": citations},
                tags=[
                    f"channel:{channel}",
                    f"tier:{route.tier}",
                    f"locale:{resolved_locale}",
                    f"role:{primary_role}",
                    f"status:{status}",
                ],
                metadata={"model_used": model_used, "cost_usd": total_cost, "prompt_version": prompt_version},
            )
            self.telemetry.record_metrics(
                channel=channel,
                tier=route.tier,
                model_id=model_used,
                cache_hit=False,
                status=status,
                latency_seconds=time.perf_counter() - started,
                prompt_tokens=total_in,
                completion_tokens=total_out,
                tool_calls=tool_audit,
                guardrail_code=out_check.violation_code,
            )

            return {
                "trace_id": trace_id,
                "answer": out_check.text,
                "citations": citations,
                "cache_hit": False,
                "guardrail_code": out_check.violation_code,
                "full_buffer": route.full_buffer_guardrail,
            }

    async def stream_turn_sse(
        self,
        *,
        channel: str,
        message: str,
        caller: CallerContext,
        locale: str | None = None,
        history: list[dict[str, str]] | None = None,
    ) -> AsyncIterator[str]:
        try:
            result = await self.handle_turn(
                channel=channel, message=message, caller=caller, locale=locale, history=history
            )
        except Exception:
            resolved = self.detect_locale(message, locale)
            fallback_msg = (
                "Trợ lý VietWear đang bận tạm thời. Bạn có thể liên hệ hỗ trợ tại /contact."
                if resolved == "vi"
                else "Our VietWear assistant is temporarily busy. Please contact support at /contact."
            )
            yield f"event: fallback\ndata: {json.dumps({'code': 'LLM_PROVIDER_TIMEOUT', 'message': fallback_msg}, ensure_ascii=False)}\n\n"
            yield f"event: done\ndata: {json.dumps({'trace_id': 'error'}, ensure_ascii=False)}\n\n"
            return

        meta = {
            "trace_id": result["trace_id"],
            "cache_hit": result["cache_hit"],
            "citations": result["citations"],
            "suggestions": result.get("suggestions", []),
        }
        yield f"event: meta\ndata: {json.dumps(meta, ensure_ascii=False)}\n\n"

        if result["guardrail_code"] == "BRAND_SAFETY_VIOLATION":
            yield f"event: guardrail_replace\ndata: {json.dumps({'text': result['answer']}, ensure_ascii=False)}\n\n"
        else:
            for chunk in re.findall(r"[^.!?\n]+[.!?\n]*", result["answer"]) or [result["answer"]]:
                yield f"event: token\ndata: {json.dumps({'text': chunk}, ensure_ascii=False)}\n\n"

        yield f"event: done\ndata: {json.dumps({'trace_id': result['trace_id']}, ensure_ascii=False)}\n\n"

    async def _invoke_admin_ops_tool(self, admin_intent: Any, caller: CallerContext) -> tuple[Any, bool]:
        try:
            manifest = await self.mcp_client.fetch_manifest()
            res = await self.mcp_client.invoke(
                admin_intent.tool_name,
                admin_intent.tool_args,
                caller_jwt=caller.raw_jwt,
                roles=caller.roles,
                manifest=manifest,
            )
            return (res.data if res.ok else None), bool(res.ok)
        except Exception:
            return None, False

    async def _fetch_recommended_products(self, rec_intent: Any, caller: CallerContext) -> list[dict[str, Any]]:
        try:
            manifest = await self.mcp_client.fetch_manifest()
            args: dict[str, Any] = {"query": rec_intent.search_query, "limit": 15}
            if rec_intent.category:
                args["category"] = rec_intent.category
            if rec_intent.max_price:
                args["maxPrice"] = rec_intent.max_price
            res = await self.mcp_client.invoke(
                "search_products", args, caller_jwt=caller.raw_jwt, roles=caller.roles, manifest=manifest
            )
            items = res.data if (res.ok and isinstance(res.data, list)) else []
            # If model/category combo was too narrow, broaden to sport type
            if not items and (rec_intent.search_query != rec_intent.profile.query or rec_intent.category):
                fallback_args: dict[str, Any] = {"query": rec_intent.profile.query, "limit": 15}
                if rec_intent.max_price:
                    fallback_args["maxPrice"] = rec_intent.max_price
                res2 = await self.mcp_client.invoke(
                    "search_products", fallback_args, caller_jwt=caller.raw_jwt, roles=caller.roles, manifest=manifest
                )
                items = res2.data if (res2.ok and isinstance(res2.data, list)) else []
            return items
        except Exception:
            return []

    @staticmethod
    def _rag_fallback_answer(locale: str, snippet: str, source_uri: str, channel: str = "storefront") -> str:
        if channel == "admin":
            if locale == "vi":
                return (
                    "Hiện chưa cấu hình API key cho mô hình LLM nên mình đang chạy chế độ tra cứu vận hành trực tiếp.\n\n"
                    "Bạn có thể hỏi ngay các câu lệnh vận hành trực tiếp:\n"
                    "- **Đơn hàng:** `Còn bao nhiêu đơn cod`, `Có bao nhiêu đơn đang chờ xử lý`, `Kiểm tra đơn #11`\n"
                    "- **Doanh thu & KPI:** `Doanh thu hiện tại là bao nhiêu`\n"
                    "- **Kho hàng:** `Sản phẩm nào sắp hết hàng`, `List available football shoes`\n\n"
                    "Để bật hội thoại LLM mở rộng, hãy thêm OpenRouter / Gemini API key tại [AI Copilot Settings](/admin/ai/settings)."
                )
            return (
                "No LLM API key is configured yet, so Admin Copilot is running in direct live-ops mode.\n\n"
                "Try live operational queries like `How many COD orders remain?`, `Current revenue KPIs`, `Low stock products`, or `Check order #11`.\n\n"
                "Add an OpenRouter / Gemini API key in [AI Copilot Settings](/admin/ai/settings) for open-ended reasoning."
            )
        clean = snippet.strip()
        max_len = 900
        if len(clean) > max_len:
            cut = clean[:max_len]
            last_break = max(cut.rfind("\n"), cut.rfind(". "))
            excerpt = (cut[: last_break + 1] if last_break > 200 else cut.rsplit(" ", 1)[0]).strip()
        else:
            excerpt = clean
        if locale == "vi":
            return f"{excerpt}\n\nBạn có muốn mình tư vấn thêm chi tiết hoặc hỗ trợ kiểm tra sản phẩm không? Nếu cần gặp đội ngũ chăm sóc, bạn cũng có thể ghé /contact nhé!"
        return f"{excerpt}\n\nWould you like me to help with anything else, such as picking a size or checking a product? You can also reach our team anytime at /contact!"

    @staticmethod
    def _safe_refusal(locale: str, reason: str) -> str:
        if reason == "INVALID_INPUT":
            return (
                "Tin nhắn trống hoặc vượt quá giới hạn 2.000 ký tự."
                if locale == "vi"
                else "Message is empty or exceeds the 2,000-character limit."
            )
        return (
            "Mình chỉ có thể hỗ trợ về sản phẩm, đơn hàng và chính sách của VietWear."
            if locale == "vi"
            else "I can only assist with VietWear products, orders, and store policies."
        )
