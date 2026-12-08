import hashlib
import json
import math
import re
from typing import Any

import redis.asyncio as redis

from app.config import settings
from app.rag.ingest import embed_query

WHITESPACE_RE = re.compile(r"\s+")
SEMANTIC_SIMILARITY_THRESHOLD = 0.94
MAX_SEMANTIC_ENTRIES_PER_BUCKET = 100


def cosine_similarity(a: list[float], b: list[float]) -> float:
    if not a or len(a) != len(b):
        return 0.0
    dot = sum(x * y for x, y in zip(a, b))
    na = math.sqrt(sum(x * x for x in a))
    nb = math.sqrt(sum(y * y for y in b))
    if na == 0.0 or nb == 0.0:
        return 0.0
    return dot / (na * nb)


class ResponseCache:
    """Redis exact response cache + Phase 2 semantic cache (cosine >= 0.94) keyed by (locale, role, prompt_version)."""

    def __init__(self, redis_url: str | None = None, ttl_seconds: int = 3600, semantic_threshold: float = SEMANTIC_SIMILARITY_THRESHOLD):
        self.redis_url = redis_url or settings.redis_url
        self.ttl_seconds = ttl_seconds
        self.semantic_threshold = semantic_threshold
        self._client: redis.Redis | None = None

    def _get_client(self) -> redis.Redis:
        if self._client is None:
            self._client = redis.from_url(self.redis_url, decode_responses=True)
        return self._client

    @staticmethod
    def build_key(locale: str, role: str, prompt_version: str, query: str) -> str:
        normalized = WHITESPACE_RE.sub(" ", query.strip().lower())
        digest = hashlib.sha256(normalized.encode("utf-8")).hexdigest()[:24]
        return f"vietwear:ai:resp:{locale}:{role}:{prompt_version}:{digest}"

    @staticmethod
    def build_semantic_bucket_key(locale: str, role: str, prompt_version: str) -> str:
        return f"vietwear:ai:sem:{locale}:{role}:{prompt_version}"

    async def get(self, locale: str, role: str, prompt_version: str, query: str) -> dict[str, Any] | None:
        try:
            client = self._get_client()
            raw = await client.get(self.build_key(locale, role, prompt_version, query))
            if raw:
                return json.loads(raw)

            # Phase 2: semantic cache lookup (cosine similarity >= 0.94)
            bucket_key = self.build_semantic_bucket_key(locale, role, prompt_version)
            entries = await client.lrange(bucket_key, 0, MAX_SEMANTIC_ENTRIES_PER_BUCKET - 1)
            if not entries:
                return None

            q_vec, _ = embed_query(query)
            best_score = 0.0
            best_payload: dict[str, Any] | None = None
            for item in entries:
                rec = json.loads(item)
                score = cosine_similarity(q_vec, rec.get("embedding", []))
                if score >= self.semantic_threshold and score > best_score:
                    best_score = score
                    best_payload = rec.get("payload")
            return best_payload
        except Exception:
            return None

    async def set(
        self, locale: str, role: str, prompt_version: str, query: str, payload: dict[str, Any]
    ) -> None:
        try:
            client = self._get_client()
            await client.set(
                self.build_key(locale, role, prompt_version, query),
                json.dumps(payload, ensure_ascii=False),
                ex=self.ttl_seconds,
            )
            q_vec, _ = embed_query(query)
            bucket_key = self.build_semantic_bucket_key(locale, role, prompt_version)
            entry = json.dumps({"embedding": q_vec, "payload": payload}, ensure_ascii=False)
            await client.lpush(bucket_key, entry)
            await client.ltrim(bucket_key, 0, MAX_SEMANTIC_ENTRIES_PER_BUCKET - 1)
            await client.expire(bucket_key, self.ttl_seconds)
        except Exception:
            pass

    async def invalidate_namespace(self, prefix: str = "vietwear:ai:") -> int:
        deleted = 0
        try:
            client = self._get_client()
            async for key in client.scan_iter(match=f"{prefix}*"):
                await client.delete(key)
                deleted += 1
        except Exception:
            return 0
        return deleted
