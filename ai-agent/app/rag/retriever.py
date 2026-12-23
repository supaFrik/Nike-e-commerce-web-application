from dataclasses import dataclass
from pathlib import Path

from qdrant_client import QdrantClient, models

from app.config import settings
from app.guardrails.input_guard import sanitize_retrieved_chunk
from app.rag.ingest import WORD_RE, embed_query, load_knowledge_chunks


@dataclass(frozen=True)
class RetrievedChunk:
    source_uri: str
    text: str
    score: float
    doc_type: str
    locale: str


class HybridRetriever:
    """Qdrant hybrid (FastEmbed multilingual dense + BM25 IDF RRF) retriever with role/locale filtering & reranking."""

    def __init__(self, qdrant_url: str | None = None, kb_dir: Path | None = None):
        self.qdrant_url = qdrant_url or settings.qdrant_url
        self.kb_dir = kb_dir or settings.knowledge_base_dir
        self._local_chunks = load_knowledge_chunks(self.kb_dir)

    def retrieve(self, query: str, *, locale: str, roles: list[str], top_k: int = 5) -> list[RetrievedChunk]:
        allowed_audiences = ["PUBLIC"]
        if any(r in ("ROLE_ADMIN", "ROLE_MANAGER", "ROLE_SUPPORT") for r in roles):
            allowed_audiences.append("ADMIN")

        candidates = self._query_qdrant(query, locale=locale, allowed_audiences=allowed_audiences, limit=20)
        if not candidates:
            candidates = self._query_local_fallback(query, locale=locale, allowed_audiences=allowed_audiences, limit=20)

        reranked = self._rerank(query, candidates)
        return reranked[:top_k]

    def format_context_xml(self, chunks: list[RetrievedChunk]) -> str:
        if not chunks:
            return ""
        blocks = []
        for ch in chunks:
            safe_text = sanitize_retrieved_chunk(ch.text)
            blocks.append(
                f'<retrieved_context source="{ch.source_uri}" doc_type="{ch.doc_type}">\n{safe_text}\n</retrieved_context>'
            )
        return "\n\n".join(blocks)

    def _query_qdrant(
        self, query: str, *, locale: str, allowed_audiences: list[str], limit: int
    ) -> list[RetrievedChunk]:
        try:
            client = QdrantClient(url=self.qdrant_url, timeout=2.0, check_compatibility=False)
            if not client.collection_exists(settings.qdrant_collection):
                return []
            dense_vec, sparse_vec = embed_query(query)
            if "ADMIN" in allowed_audiences:
                q_filter = models.Filter(
                    should=[
                        models.Filter(
                            must=[
                                models.FieldCondition(key="audience_role", match=models.MatchValue(value="PUBLIC")),
                                models.FieldCondition(key="locale", match=models.MatchValue(value=locale)),
                            ]
                        ),
                        models.Filter(
                            must=[
                                models.FieldCondition(key="audience_role", match=models.MatchValue(value="ADMIN")),
                            ]
                        ),
                    ]
                )
            else:
                q_filter = models.Filter(
                    must=[
                        models.FieldCondition(key="audience_role", match=models.MatchAny(any=allowed_audiences)),
                        models.FieldCondition(key="locale", match=models.MatchValue(value=locale)),
                    ]
                )
            res = client.query_points(
                collection_name=settings.qdrant_collection,
                prefetch=[
                    models.Prefetch(query=dense_vec, using="dense", filter=q_filter, limit=limit),
                    models.Prefetch(query=sparse_vec, using="bm25", filter=q_filter, limit=limit),
                ],
                query=models.FusionQuery(fusion=models.Fusion.RRF),
                limit=limit,
            )
            return [
                RetrievedChunk(
                    source_uri=str(pt.payload.get("source_uri", "unknown")),
                    text=str(pt.payload.get("text", "")),
                    score=float(pt.score or 0.0),
                    doc_type=str(pt.payload.get("doc_type", "faq")),
                    locale=str(pt.payload.get("locale", locale)),
                )
                for pt in res.points
            ]
        except Exception:
            return []

    def _query_local_fallback(
        self, query: str, *, locale: str, allowed_audiences: list[str], limit: int
    ) -> list[RetrievedChunk]:
        q_tokens = set(WORD_RE.findall(query.lower()))
        scored: list[RetrievedChunk] = []
        for ch in self._local_chunks:
            if ch.metadata["audience_role"] not in allowed_audiences:
                continue
            c_tokens = set(WORD_RE.findall(ch.text.lower()))
            overlap = len(q_tokens & c_tokens)
            locale_boost = 1.2 if ch.metadata["locale"] == locale else 0.7
            score = (overlap / (len(q_tokens) + 1.0)) * locale_boost
            if score > 0:
                scored.append(
                    RetrievedChunk(
                        source_uri=ch.metadata["source_uri"],
                        text=ch.text,
                        score=score,
                        doc_type=ch.metadata["doc_type"],
                        locale=ch.metadata["locale"],
                    )
                )
        scored.sort(key=lambda c: c.score, reverse=True)
        return scored[:limit]

    @staticmethod
    def _rerank(query: str, candidates: list[RetrievedChunk]) -> list[RetrievedChunk]:
        q_tokens = set(WORD_RE.findall(query.lower()))
        rescored = []
        for c in candidates:
            c_tokens = set(WORD_RE.findall(c.text.lower()))
            exact_ratio = len(q_tokens & c_tokens) / max(len(q_tokens), 1)
            sop_boost = 0.35 if ("sop" in q_tokens and c.doc_type == "sop") else 0.0
            combined = 0.6 * c.score + 0.4 * exact_ratio + sop_boost
            rescored.append(
                RetrievedChunk(
                    source_uri=c.source_uri,
                    text=c.text,
                    score=round(combined, 4),
                    doc_type=c.doc_type,
                    locale=c.locale,
                )
            )
        rescored.sort(key=lambda c: c.score, reverse=True)
        return rescored
