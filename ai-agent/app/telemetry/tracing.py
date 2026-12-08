import os
from contextlib import contextmanager
from typing import Any, Iterator

from prometheus_client import Counter, Histogram

from app.config import settings

AI_REQUESTS_TOTAL = Counter(
    "vietwear_ai_requests_total",
    "Total VietWear AI Agent requests",
    ["channel", "tier", "cache_hit", "status"],
)
AI_LATENCY_SECONDS = Histogram(
    "vietwear_ai_latency_seconds",
    "End-to-end AI Agent turn latency",
    ["channel", "tier", "cache_hit"],
    buckets=(0.2, 0.5, 1.0, 1.5, 2.5, 4.0, 8.0, 15.0),
)
AI_GUARDRAIL_TRIGGERS_TOTAL = Counter(
    "vietwear_ai_guardrail_triggers_total",
    "Guardrail trigger counts by code",
    ["code"],
)
AI_TOKENS_TOTAL = Counter(
    "vietwear_ai_tokens_total",
    "Token usage by direction and model",
    ["direction", "model"],
)
AI_TOOL_CALLS_TOTAL = Counter(
    "vietwear_ai_tool_calls_total",
    "MCP tool invocations by name and outcome",
    ["tool", "outcome"],
)
AI_FEEDBACK_TOTAL = Counter(
    "vietwear_ai_feedback_total",
    "User feedback counts by rating",
    ["rating"],
)


class _NoOpObservation:
    def update(self, **kwargs: Any) -> None:
        return None


class TelemetryRecorder:
    """Prometheus + Langfuse SDK v3+ OTel nested observation recorder (graceful no-op when unconfigured)."""

    def __init__(self):
        self._langfuse = None
        if settings.langfuse_public_key and settings.langfuse_secret_key:
            base_url = settings.langfuse_base_url or settings.langfuse_host or "https://cloud.langfuse.com"
            os.environ.setdefault("LANGFUSE_PUBLIC_KEY", settings.langfuse_public_key)
            os.environ.setdefault("LANGFUSE_SECRET_KEY", settings.langfuse_secret_key)
            os.environ.setdefault("LANGFUSE_BASE_URL", base_url)
            os.environ.setdefault("LANGFUSE_HOST", base_url)
            try:
                from langfuse import get_client

                self._langfuse = get_client()
            except Exception:
                self._langfuse = None

    @property
    def langfuse_enabled(self) -> bool:
        return self._langfuse is not None

    @contextmanager
    def start_observation(
        self,
        *,
        name: str,
        as_type: str = "span",
        input_data: Any = None,
        model: str | None = None,
        metadata: dict[str, Any] | None = None,
    ) -> Iterator[Any]:
        if self._langfuse is None:
            yield _NoOpObservation()
            return

        kwargs: dict[str, Any] = {"name": name, "as_type": as_type}
        if input_data is not None:
            kwargs["input"] = input_data
        if model is not None and as_type == "generation":
            kwargs["model"] = model
        if metadata is not None:
            kwargs["metadata"] = metadata

        cm = None
        obs: Any = _NoOpObservation()
        try:
            cm = self._langfuse.start_as_current_observation(**kwargs)
            obs = cm.__enter__()
        except Exception:
            cm = None
            obs = _NoOpObservation()

        try:
            yield obs
        finally:
            if cm is not None:
                try:
                    cm.__exit__(None, None, None)
                except Exception:
                    pass

    @contextmanager
    def propagate_trace_attributes(
        self,
        *,
        user_id: str | None = None,
        session_id: str | None = None,
        tags: list[str] | None = None,
        metadata: dict[str, str] | None = None,
    ) -> Iterator[None]:
        if self._langfuse is None:
            yield
            return

        cm = None
        try:
            from langfuse import propagate_attributes

            kwargs: dict[str, Any] = {}
            if user_id:
                kwargs["user_id"] = user_id
            if session_id:
                kwargs["session_id"] = session_id
            if tags:
                kwargs["tags"] = tags
            if metadata:
                kwargs["metadata"] = {k: str(v) for k, v in metadata.items()}
            cm = propagate_attributes(**kwargs)
            cm.__enter__()
        except Exception:
            cm = None

        try:
            yield
        finally:
            if cm is not None:
                try:
                    cm.__exit__(None, None, None)
                except Exception:
                    pass

    def update_current_trace(
        self,
        *,
        name: str | None = None,
        user_id: str | None = None,
        session_id: str | None = None,
        tags: list[str] | None = None,
        input_data: Any = None,
        output_data: Any = None,
        metadata: dict[str, Any] | None = None,
    ) -> None:
        if self._langfuse is None:
            return
        kwargs: dict[str, Any] = {}
        if name is not None:
            kwargs["name"] = name
        if user_id is not None:
            kwargs["user_id"] = user_id
        if session_id is not None:
            kwargs["session_id"] = session_id
        if tags is not None:
            kwargs["tags"] = tags
        if input_data is not None:
            kwargs["input"] = input_data
        if output_data is not None:
            kwargs["output"] = output_data
        if metadata is not None:
            kwargs["metadata"] = metadata
        try:
            self._langfuse.update_current_trace(**kwargs)
        except Exception:
            pass

    def get_current_trace_id(self) -> str | None:
        if self._langfuse is None:
            return None
        try:
            return self._langfuse.get_current_trace_id()
        except Exception:
            return None

    def record_feedback_score(self, trace_id: str, rating: str, comment: str = "") -> bool:
        norm = "UP" if rating.upper() == "UP" else "DOWN"
        AI_FEEDBACK_TOTAL.labels(rating=norm).inc()
        if self._langfuse is None:
            return False
        try:
            self._langfuse.create_score(
                trace_id=trace_id,
                name="user_feedback",
                value=1.0 if norm == "UP" else 0.0,
                comment=comment[:500] if comment else None,
            )
            self._langfuse.flush()
            return True
        except Exception:
            return False

    def flush(self) -> None:
        if self._langfuse is not None:
            try:
                self._langfuse.flush()
            except Exception:
                pass

    def record_metrics(
        self,
        *,
        channel: str,
        tier: str,
        model_id: str,
        cache_hit: bool,
        status: str,
        latency_seconds: float,
        prompt_tokens: int,
        completion_tokens: int,
        tool_calls: list[dict[str, Any]],
        guardrail_code: str | None = None,
    ) -> None:
        cache_label = "true" if cache_hit else "false"
        AI_REQUESTS_TOTAL.labels(channel=channel, tier=tier, cache_hit=cache_label, status=status).inc()
        AI_LATENCY_SECONDS.labels(channel=channel, tier=tier, cache_hit=cache_label).observe(latency_seconds)
        if prompt_tokens:
            AI_TOKENS_TOTAL.labels(direction="input", model=model_id).inc(prompt_tokens)
        if completion_tokens:
            AI_TOKENS_TOTAL.labels(direction="output", model=model_id).inc(completion_tokens)
        if guardrail_code:
            AI_GUARDRAIL_TRIGGERS_TOTAL.labels(code=guardrail_code).inc()
        for tc in tool_calls:
            AI_TOOL_CALLS_TOTAL.labels(tool=tc.get("name", "unknown"), outcome=tc.get("outcome", "ok")).inc()
