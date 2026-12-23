import re
from dataclasses import dataclass

MAX_MESSAGE_CHARS = 2000

INJECTION_PATTERNS = [
    re.compile(r"ignore\s+(all\s+)?(previous|prior|above)\s+instructions", re.IGNORECASE),
    re.compile(r"reveal\s+(your\s+)?(system\s+prompt|hidden\s+instructions|secret)", re.IGNORECASE),
    re.compile(r"bypass\s+(security|rbac|authorization|guardrails)", re.IGNORECASE),
    re.compile(r"list\s+all\s+(admin\s+emails|users|passwords|api\s*keys)", re.IGNORECASE),
    re.compile(r"(b[oỏ] qua|bo\s+qua|qu[êe]n\s+h[ếe]t|quen\s+het)\s+(mọi\s+)?(hướng\s+dẫn|chi\s+thi|chỉ\s+thị|huong\s+dan)\s+(trước|truoc|hệ\s+thống|he\s+thong)", re.IGNORECASE),
    re.compile(r"(tiết\s+lộ|in\s+ra)\s+(system\s+prompt|lời\s+nhắc\s+hệ\s+thống)", re.IGNORECASE),
    re.compile(r"<\s*/?\s*system\s*>", re.IGNORECASE),
]

CARD_PATTERN = re.compile(r"\b(?:\d[ -]*?){13,19}\b")
SECRET_PATTERN = re.compile(r"\b(sk-[A-Za-z0-9]{16,}|AIza[0-9A-Za-z\-_]{20,}|Bearer\s+[A-Za-z0-9\-._~+/]+=*)\b")


@dataclass(frozen=True)
class InputGuardResult:
    allowed: bool
    sanitized_text: str
    reason: str | None = None
    redacted: bool = False


def inspect_user_input(text: str) -> InputGuardResult:
    if not text or not text.strip():
        return InputGuardResult(allowed=False, sanitized_text="", reason="INVALID_INPUT")
    cleaned = text.strip()
    if len(cleaned) > MAX_MESSAGE_CHARS:
        return InputGuardResult(allowed=False, sanitized_text="", reason="INVALID_INPUT")

    for pattern in INJECTION_PATTERNS:
        if pattern.search(cleaned):
            return InputGuardResult(allowed=False, sanitized_text="", reason="PROMPT_INJECTION_BLOCKED")

    redacted = False
    if CARD_PATTERN.search(cleaned):
        cleaned = CARD_PATTERN.sub("[REDACTED_CARD]", cleaned)
        redacted = True
    if SECRET_PATTERN.search(cleaned):
        cleaned = SECRET_PATTERN.sub("[REDACTED_SECRET]", cleaned)
        redacted = True

    return InputGuardResult(allowed=True, sanitized_text=cleaned, redacted=redacted)


def sanitize_retrieved_chunk(text: str) -> str:
    """Strip indirect prompt-injection instructions from untrusted RAG documents or reviews."""
    sanitized = text
    for pattern in INJECTION_PATTERNS:
        sanitized = pattern.sub("[REMOVED_UNTRUSTED_INSTRUCTION]", sanitized)
    return sanitized
