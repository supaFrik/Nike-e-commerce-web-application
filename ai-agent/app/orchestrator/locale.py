"""Shared Vietnamese (accented + unaccented) / English locale detection & folding."""

from __future__ import annotations

import re
import unicodedata

VI_DIACRITIC_RE = re.compile(
    r"[àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđ]",
    re.IGNORECASE,
)

# High-confidence unaccented Vietnamese multi-word phrases
VI_ASCII_PHRASE_RE = re.compile(
    r"\b("
    r"don\s+cod|don\s+hang|don\s+huy|huy\s+don|bi\s+huy|da\s+huy|cho\s+xu\s+ly|dang\s+xu\s+ly|"
    r"doanh\s+thu|ban\s+chay|san\s+pham|khach\s+hang|bao\s+nhieu|tra\s+cuu|kiem\s+tra|"
    r"ton\s+kho|sap\s+het|het\s+hang|hoan\s+tien|doi\s+tra|chinh\s+sach|bao\s+hanh|"
    r"giao\s+hang|thanh\s+toan|tu\s+van|goi\s+y|chay\s+bo|da\s+bong|bong\s+da|bong\s+ro|"
    r"tap\s+gym|chao\s+ban|xin\s+chao|cam\s+on|tam\s+biet|lam\s+duoc\s+gi|giup\s+duoc\s+gi|"
    r"nhu\s+the\s+nao|con\s+hang|toi\s+muon|minh\s+muon|xac\s+nhan|chon\s+size|bang\s+size|"
    r"giay\s+nam|giay\s+nu|duoi\s+\d|trieu\b"
    r")",
    re.IGNORECASE,
)

# Single unaccented Vietnamese words (require >= 2 distinct tokens to avoid English collisions)
VI_ASCII_TOKEN_RE = re.compile(
    r"\b("
    r"don|hang|giay|chay|bo|nam|nu|duoi|trieu|chinh|sach|doi|tra|huy|doanh|thu|"
    r"khach|san|pham|ban|cuu|kiem|cho|xu|ly|bao|nhieu|toi|muon|tu|van|chao|"
    r"cam|lam|duoc|gi|khong|nhu|the|nao|con|het|ton|kho|hoan|tien|giao|thanh|"
    r"toan|viec|minh|shop|nhat|moi|dang|cua|voi|nhe|nha|vay|sao|xem|tim|mua"
    r")\b",
    re.IGNORECASE,
)


def fold_vi(text: str) -> str:
    """Normalize Vietnamese text to lowercase ASCII for diacritic-insensitive matching."""
    if not text:
        return ""
    s = text.replace("đ", "d").replace("Đ", "d")
    decomposed = unicodedata.normalize("NFD", s)
    stripped = "".join(ch for ch in decomposed if unicodedata.category(ch) != "Mn")
    return re.sub(r"\s+", " ", stripped).strip().lower()


def detect_locale(message: str, explicit_locale: str | None = None) -> str:
    if explicit_locale and explicit_locale.lower().startswith(("vi", "en")):
        return "vi" if explicit_locale.lower().startswith("vi") else "en"
    text = (message or "").strip()
    if not text:
        return "vi"
    if VI_DIACRITIC_RE.search(text):
        return "vi"
    if VI_ASCII_PHRASE_RE.search(text):
        return "vi"
    tokens = {m.group(1).lower() for m in VI_ASCII_TOKEN_RE.finditer(text)}
    if len(tokens) >= 2:
        return "vi"
    return "en"
