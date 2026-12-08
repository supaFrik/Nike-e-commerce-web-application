import re
from dataclasses import dataclass
from pathlib import Path
from typing import Iterable

import yaml

from app.config import settings

EMAIL_PATTERN = re.compile(r"\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}\b")
VN_PHONE_PATTERN = re.compile(r"\b(?:\+84|0)(?:3|5|7|8|9)\d{8}\b")
SECRET_LEAK_PATTERN = re.compile(r"\b(sk-[A-Za-z0-9]{16,}|AIza[0-9A-Za-z\-_]{20,}|eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,})\b")


@dataclass(frozen=True)
class OutputGuardResult:
    safe: bool
    text: str
    violation_code: str | None = None


class OutputGuard:
    def __init__(self, routing_config_path: Path | None = None):
        cfg_path = routing_config_path or (settings.config_dir / "routing.yaml")
        data = yaml.safe_load(cfg_path.read_text(encoding="utf-8")) if cfg_path.exists() else {}
        brand = data.get("brand_safety", {})
        self.competitors: list[str] = [c.lower() for c in brand.get("competitor_denylist", [])]
        self.promise_patterns: list[str] = [p.lower() for p in brand.get("unauthorized_promise_patterns", [])]

    def inspect(self, text: str, *, allow_pii: bool = False, locale: str = "vi") -> OutputGuardResult:
        lowered = text.lower()
        for competitor in self.competitors:
            if competitor in lowered:
                return OutputGuardResult(
                    safe=False,
                    text=self._brand_fallback(locale),
                    violation_code="BRAND_SAFETY_VIOLATION",
                )
        for promise in self.promise_patterns:
            if promise in lowered:
                return OutputGuardResult(
                    safe=False,
                    text=self._brand_fallback(locale),
                    violation_code="BRAND_SAFETY_VIOLATION",
                )

        cleaned = SECRET_LEAK_PATTERN.sub("[REDACTED_SECRET]", text)
        if not allow_pii:
            cleaned = EMAIL_PATTERN.sub("[REDACTED_EMAIL]", cleaned)
            cleaned = VN_PHONE_PATTERN.sub("[REDACTED_PHONE]", cleaned)

        return OutputGuardResult(safe=True, text=cleaned)

    def stream_sentence_buffered(
        self, token_stream: Iterable[str], *, allow_pii: bool = False, locale: str = "vi"
    ) -> Iterable[tuple[str, str]]:
        """Yield ('token', chunk) at sentence boundaries; emit ('guardrail_replace', fallback) on violation."""
        buffer = ""
        accumulated = ""
        for piece in token_stream:
            buffer += piece
            if any(buffer.endswith(end) for end in (".", "!", "?", "\n")) or len(buffer) >= 120:
                accumulated += buffer
                check = self.inspect(accumulated, allow_pii=allow_pii, locale=locale)
                if not check.safe:
                    yield ("guardrail_replace", check.text)
                    return
                chunk_check = self.inspect(buffer, allow_pii=allow_pii, locale=locale)
                yield ("token", chunk_check.text)
                buffer = ""

        if buffer:
            accumulated += buffer
            check = self.inspect(accumulated, allow_pii=allow_pii, locale=locale)
            if not check.safe:
                yield ("guardrail_replace", check.text)
                return
            chunk_check = self.inspect(buffer, allow_pii=allow_pii, locale=locale)
            yield ("token", chunk_check.text)

    @staticmethod
    def _brand_fallback(locale: str) -> str:
        if locale.lower().startswith("vi"):
            return "Để mình hỗ trợ bạn tìm sản phẩm chính hãng phù hợp nhất tại VietWear nhé."
        return "Let me help you find the best authentic options available at VietWear."
