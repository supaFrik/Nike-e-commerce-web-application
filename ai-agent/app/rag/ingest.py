"""CLI & library for ingesting VietWear markdown docs into Qdrant (FastEmbed multilingual dense + BM25 IDF sparse)."""

import hashlib
import math
import re
from dataclasses import dataclass
from functools import lru_cache
from pathlib import Path
from typing import Any

import yaml
from qdrant_client import QdrantClient, models

from app.config import settings

DENSE_DIM = 384
WORD_RE = re.compile(
    r"[a-zA-Z0-9àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđ]+",
    re.IGNORECASE,
)


@dataclass
class KnowledgeChunk:
    chunk_id: str
    text: str
    metadata: dict[str, Any]


@lru_cache(maxsize=1)
def _get_fastembed_models():
    if not settings.qdrant_use_fastembed:
        return None, None
    try:
        from fastembed import SparseTextEmbedding, TextEmbedding

        dense = TextEmbedding(model_name=settings.qdrant_dense_model)
        sparse = SparseTextEmbedding(model_name=settings.qdrant_sparse_model)
        return dense, sparse
    except Exception:
        return None, None


def deterministic_dense_embedding(text: str, dim: int = DENSE_DIM) -> list[float]:
    vec = [0.0] * dim
    for token in WORD_RE.findall(text.lower()):
        h = int(hashlib.sha256(token.encode("utf-8")).hexdigest(), 16)
        idx = h % dim
        sign = 1.0 if ((h >> 8) & 1) == 0 else -1.0
        vec[idx] += sign
    norm = math.sqrt(sum(v * v for v in vec)) or 1.0
    return [v / norm for v in vec]


def bm25_sparse_vector(text: str) -> tuple[list[int], list[float]]:
    counts: dict[int, float] = {}
    for token in WORD_RE.findall(text.lower()):
        idx = int(hashlib.md5(token.encode("utf-8")).hexdigest()[:8], 16) % 50000
        counts[idx] = counts.get(idx, 0.0) + 1.0
    indices = sorted(counts.keys())
    values = [1.0 + math.log(counts[i]) for i in indices]
    return indices, values


def embed_documents(texts: list[str]) -> tuple[list[list[float]], list[models.SparseVector]]:
    dense_model, sparse_model = _get_fastembed_models()
    if dense_model is not None and sparse_model is not None:
        d_vecs = [v.tolist() for v in dense_model.embed(texts)]
        s_vecs = [
            models.SparseVector(indices=sv.indices.tolist(), values=sv.values.tolist())
            for sv in sparse_model.embed(texts)
        ]
        return d_vecs, s_vecs

    d_vecs = [deterministic_dense_embedding(t, DENSE_DIM) for t in texts]
    s_vecs = []
    for t in texts:
        idx, val = bm25_sparse_vector(t)
        s_vecs.append(models.SparseVector(indices=idx, values=val))
    return d_vecs, s_vecs


def embed_query(query: str) -> tuple[list[float], models.SparseVector]:
    dense_model, sparse_model = _get_fastembed_models()
    if dense_model is not None and sparse_model is not None:
        d_vec = next(iter(dense_model.query_embed(query))).tolist()
        sv = next(iter(sparse_model.query_embed(query)))
        return d_vec, models.SparseVector(indices=sv.indices.tolist(), values=sv.values.tolist())

    idx, val = bm25_sparse_vector(query)
    return deterministic_dense_embedding(query, DENSE_DIM), models.SparseVector(indices=idx, values=val)


def parse_markdown_with_frontmatter(path: Path) -> tuple[dict[str, Any], str]:
    raw = path.read_text(encoding="utf-8")
    if raw.startswith("---"):
        parts = raw.split("---", 2)
        if len(parts) == 3:
            meta = yaml.safe_load(parts[1]) or {}
            return meta, parts[2].strip()
    return {}, raw.strip()


def semantic_chunk_text(text: str, max_words: int = 240, overlap_words: int = 40) -> list[str]:
    paragraphs = [p.strip() for p in text.split("\n\n") if p.strip()]
    chunks: list[str] = []
    current_paras: list[str] = []
    current_count = 0
    for para in paragraphs:
        wc = len(para.split())
        if current_paras and current_count + wc > max_words:
            chunks.append("\n\n".join(current_paras))
            current_paras = [current_paras[-1], para] if overlap_words > 0 else [para]
            current_count = sum(len(p.split()) for p in current_paras)
        else:
            current_paras.append(para)
            current_count += wc
    if current_paras:
        chunks.append("\n\n".join(current_paras))
    return chunks


def load_knowledge_chunks(kb_dir: Path | None = None) -> list[KnowledgeChunk]:
    base = kb_dir or settings.knowledge_base_dir
    if not base.exists():
        return []
    result: list[KnowledgeChunk] = []
    for md_file in sorted(base.rglob("*.md")):
        meta, body = parse_markdown_with_frontmatter(md_file)
        rel_uri = str(md_file.relative_to(base)).replace("\\", "/")
        for idx, chunk_text in enumerate(semantic_chunk_text(body)):
            cid = hashlib.sha256(f"{rel_uri}:{idx}:{chunk_text}".encode("utf-8")).hexdigest()[:32]
            chunk_meta = {
                "doc_type": meta.get("doc_type", "faq"),
                "locale": meta.get("locale", "vi"),
                "audience_role": meta.get("audience_role", "PUBLIC"),
                "effective_date": str(meta.get("effective_date", "2026-01-01")),
                "version": str(meta.get("version", "1.0")),
                "source_uri": rel_uri,
                "text": chunk_text,
            }
            result.append(KnowledgeChunk(chunk_id=cid, text=chunk_text, metadata=chunk_meta))
    return result


def ingest_to_qdrant(qdrant_url: str | None = None, kb_dir: Path | None = None, recreate: bool = True) -> int:
    chunks = load_knowledge_chunks(kb_dir)
    if not chunks:
        return 0

    client = QdrantClient(url=qdrant_url or settings.qdrant_url)
    collection = settings.qdrant_collection
    dense_vecs, sparse_vecs = embed_documents([c.text for c in chunks])
    dim = len(dense_vecs[0])

    if recreate and client.collection_exists(collection):
        client.delete_collection(collection_name=collection)

    if not client.collection_exists(collection):
        client.create_collection(
            collection_name=collection,
            vectors_config={"dense": models.VectorParams(size=dim, distance=models.Distance.COSINE)},
            sparse_vectors_config={"bm25": models.SparseVectorParams(modifier=models.Modifier.IDF)},
        )
        client.create_payload_index(collection, "audience_role", models.PayloadSchemaType.KEYWORD)
        client.create_payload_index(collection, "locale", models.PayloadSchemaType.KEYWORD)
        client.create_payload_index(collection, "doc_type", models.PayloadSchemaType.KEYWORD)

    points = [
        models.PointStruct(
            id=i,
            vector={"dense": dense_vecs[i - 1], "bm25": sparse_vecs[i - 1]},
            payload=ch.metadata,
        )
        for i, ch in enumerate(chunks, start=1)
    ]
    client.upsert(collection_name=collection, points=points, wait=True)
    return len(points)


if __name__ == "__main__":
    count = ingest_to_qdrant()
    print(f"Ingested {count} VietWear knowledge chunks into Qdrant collection '{settings.qdrant_collection}'.")
