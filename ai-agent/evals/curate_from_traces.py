"""Weekly curation script: export sanitized traces from Langfuse into candidate golden eval JSONL."""

import argparse
import json
import os
import re
from pathlib import Path

import httpx

EMAIL_RE = re.compile(r"\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}\b")
PHONE_RE = re.compile(r"\b(?:\+84|0)(?:3|5|7|8|9)\d{8}\b")


def redact_pii(text: str) -> str:
    return PHONE_RE.sub("[REDACTED_PHONE]", EMAIL_RE.sub("[REDACTED_EMAIL]", text))


def build_candidate_case(obs: dict, idx: int) -> dict | None:
    inp = obs.get("input")
    if isinstance(inp, dict):
        msg = str(inp.get("message") or inp.get("query") or "").strip()
        locale = str(inp.get("locale") or "vi")
        channel = str(inp.get("channel") or "storefront")
    else:
        msg = str(inp or "").strip()
        locale = "vi"
        channel = "storefront"
    if not msg:
        return None
    return {
        "id": f"CURATED-{idx:03d}",
        "trace_id": obs.get("traceId", ""),
        "category": "routing",
        "locale": locale,
        "channel": channel,
        "input": redact_pii(msg),
        "needs_label_review": True,
    }


def fetch_and_curate(output_path: Path, limit: int = 20) -> int:
    base = os.getenv("LANGFUSE_BASE_URL", "https://cloud.langfuse.com").rstrip("/")
    pub = os.getenv("LANGFUSE_PUBLIC_KEY", "")
    sec = os.getenv("LANGFUSE_SECRET_KEY", "")
    if not pub or not sec:
        print("LANGFUSE_PUBLIC_KEY / LANGFUSE_SECRET_KEY not set; skipping remote fetch.")
        return 0

    r = httpx.get(
        f"{base}/api/public/v2/observations",
        params={"type": "AGENT", "limit": limit, "fields": "core,basic,io"},
        auth=(pub, sec),
        timeout=15.0,
    )
    r.raise_for_status()
    rows = r.json().get("data", [])
    candidates = []
    for i, obs in enumerate(rows, start=1):
        cand = build_candidate_case(obs, i)
        if cand:
            candidates.append(cand)

    output_path.parent.mkdir(parents=True, exist_ok=True)
    with output_path.open("w", encoding="utf-8") as fh:
        for c in candidates:
            fh.write(json.dumps(c, ensure_ascii=False) + "\n")
    print(f"Exported {len(candidates)} sanitized candidate eval cases to {output_path}")
    return len(candidates)


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--out", type=Path, default=Path(__file__).parent / "curated_candidates.jsonl")
    parser.add_argument("--limit", type=int, default=20)
    args = parser.parse_args()
    fetch_and_curate(args.out, limit=args.limit)
