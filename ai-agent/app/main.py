import asyncio
import hmac
import logging
import time
from contextlib import asynccontextmanager
from typing import Any

import jwt
from fastapi import Depends, FastAPI, Header, HTTPException, Response
from fastapi.responses import StreamingResponse
from prometheus_client import CONTENT_TYPE_LATEST, generate_latest
from pydantic import BaseModel, Field

from app.cache.redis_cache import ResponseCache
from app.config import settings
from app.orchestrator.agent import CallerContext, VietWearAgentOrchestrator
from app.routing.router import build_litellm_target

orchestrator = VietWearAgentOrchestrator()
cache = ResponseCache()


logger = logging.getLogger("vietwear.ai.main")


def _warm_retriever_sync() -> None:
    try:
        orchestrator.retriever.retrieve("size", locale="vi", roles=["ROLE_GUEST"], top_k=1)
        logger.info("HybridRetriever embedding models pre-warmed successfully.")
    except Exception as exc:
        logger.warning("HybridRetriever pre-warm skipped: %s", exc)


@asynccontextmanager
async def lifespan(_app: FastAPI):
    warm_task = asyncio.create_task(asyncio.to_thread(_warm_retriever_sync))
    try:
        yield
    finally:
        if not warm_task.done():
            warm_task.cancel()
        orchestrator.telemetry.flush()


app = FastAPI(title="VietWear AI Agent Sidecar", version="1.0.0", lifespan=lifespan)


class ChatPayload(BaseModel):
    channel: str = Field(default="storefront", pattern="^(storefront|admin)$")
    message: str = Field(min_length=1, max_length=2000)
    conversation_id: str | None = None
    locale: str | None = None
    history: list[dict[str, str]] = Field(default_factory=list)


def verify_internal_service(
    x_internal_service_token: str | None = Header(default=None, alias="X-Internal-Service-Token"),
) -> None:
    if not x_internal_service_token or not hmac.compare_digest(
        x_internal_service_token, settings.ai_internal_service_token
    ):
        raise HTTPException(status_code=401, detail="Invalid internal service token")


def verify_caller_jwt(
    authorization: str | None = Header(default=None, alias="Authorization"),
    _: None = Depends(verify_internal_service),
) -> CallerContext:
    if not authorization or not authorization.startswith("Bearer "):
        raise HTTPException(status_code=401, detail="Missing caller JWT")
    token = authorization.removeprefix("Bearer ").strip()
    try:
        claims = jwt.decode(
            token,
            settings.ai_internal_jwt_secret,
            algorithms=["HS256"],
            audience=settings.internal_jwt_audience,
            issuer=settings.internal_jwt_issuer,
        )
    except Exception as ex:
        raise HTTPException(status_code=401, detail=f"Invalid caller JWT: {ex}") from ex

    return CallerContext(
        user_id=str(claims.get("sub", "guest")),
        roles=list(claims.get("roles", ["ROLE_GUEST"])),
        session_id=str(claims.get("session_id", "")),
        raw_jwt=token,
    )


class TestLlmPayload(BaseModel):
    provider: str = Field(default="openrouter", max_length=30)
    model: str = Field(default="meta-llama/llama-3.3-70b-instruct:free", max_length=120)
    apiBase: str = Field(default="https://openrouter.ai/api/v1", max_length=255)
    apiKey: str = Field(default="", max_length=500)


@app.post("/v1/test-llm")
async def test_llm(
    payload: TestLlmPayload,
    _: None = Depends(verify_internal_service),
) -> dict[str, Any]:
    import litellm

    orchestrator.router.invalidate_runtime_cache()
    litellm_model, extra = build_litellm_target(
        provider=payload.provider,
        model=payload.model,
        api_base=payload.apiBase,
        api_key=payload.apiKey,
    )
    started = time.perf_counter()
    try:
        resp = await litellm.acompletion(
            model=litellm_model,
            messages=[{"role": "user", "content": "Reply with just: OK"}],
            max_tokens=16,
            timeout=10.0,
            **extra,
        )
        ms = int((time.perf_counter() - started) * 1000)
        reply = (resp.choices[0].message.content or "OK").strip()[:80]
        return {"ok": True, "latency_ms": ms, "reply": reply, "error": ""}
    except Exception as exc:
        ms = int((time.perf_counter() - started) * 1000)
        err_msg = str(exc).splitlines()[0][:240]
        return {"ok": False, "latency_ms": ms, "reply": "", "error": err_msg}


@app.get("/healthz")
async def healthz() -> dict[str, str]:
    return {"status": "ok"}


@app.get("/metrics")
async def metrics() -> Response:
    return Response(content=generate_latest(), media_type=CONTENT_TYPE_LATEST)


ADMIN_CHANNEL_ROLES = {"ROLE_ADMIN", "ROLE_MANAGER", "ROLE_SUPPORT"}


@app.post("/v1/chat")
async def chat(payload: ChatPayload, caller: CallerContext = Depends(verify_caller_jwt)) -> dict[str, Any]:
    if payload.channel == "admin" and not ADMIN_CHANNEL_ROLES.intersection(caller.roles):
        raise HTTPException(status_code=403, detail="Staff role required")
    return await orchestrator.handle_turn(
        channel=payload.channel,
        message=payload.message,
        caller=caller,
        locale=payload.locale,
        history=payload.history,
    )


@app.post("/v1/chat/stream")
async def chat_stream(payload: ChatPayload, caller: CallerContext = Depends(verify_caller_jwt)) -> StreamingResponse:
    if payload.channel == "admin" and not ADMIN_CHANNEL_ROLES.intersection(caller.roles):
        raise HTTPException(status_code=403, detail="Staff role required")
    return StreamingResponse(
        orchestrator.stream_turn_sse(
            channel=payload.channel,
            message=payload.message,
            caller=caller,
            locale=payload.locale,
            history=payload.history,
        ),
        media_type="text/event-stream",
    )


class FeedbackPayload(BaseModel):
    trace_id: str = Field(min_length=1, max_length=100)
    rating: str = Field(pattern="^(?i)(UP|DOWN)$")
    comment: str = Field(default="", max_length=1000)


@app.post("/v1/feedback")
async def record_feedback(payload: FeedbackPayload, _: None = Depends(verify_internal_service)) -> dict[str, Any]:
    synced = orchestrator.telemetry.record_feedback_score(payload.trace_id, payload.rating, payload.comment)
    return {"recorded": True, "langfuse_synced": synced}


@app.post("/v1/cache/invalidate")
async def invalidate_cache(_: None = Depends(verify_internal_service)) -> dict[str, int]:
    deleted = await cache.invalidate_namespace()
    return {"deleted": deleted}
