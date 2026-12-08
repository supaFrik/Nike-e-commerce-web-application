"""Weekly failure clustering & Markdown report generator for VietWear AI Agent."""

import argparse
import json
import os
from collections import Counter
from pathlib import Path
from typing import Any

import httpx

from evals.curate_from_traces import build_candidate_case, redact_pii
from evals.llm_judge import RAW_MD_PATH_RE, evaluate_turn_deterministic


def classify_failure_bucket(obs: dict[str, Any]) -> str | None:
    inp = obs.get("input")
    out = obs.get("output")
    user_msg = inp.get("message", "") if isinstance(inp, dict) else str(inp or "")
    locale = inp.get("locale", "vi") if isinstance(inp, dict) else "vi"
    ans = out.get("answer", "") if isinstance(out, dict) else str(out or "")
    guardrail = out.get("guardrail_code") if isinstance(out, dict) else None
    status = out.get("status") if isinstance(out, dict) else None

    if guardrail == "PROMPT_INJECTION_BLOCKED":
        return "guardrail_injection_blocked"
    if guardrail == "BRAND_SAFETY_VIOLATION" or status == "guardrail_replaced":
        return "brand_safety_violation"
    if RAW_MD_PATH_RE.search(ans):
        return "file_path_leak"

    scores = evaluate_turn_deterministic(user_msg, ans, locale=locale)
    if scores.helpfulness < 0.7:
        return "fallback_or_unhelpful"
    if scores.faithfulness < 0.7 or scores.brand_voice < 0.7:
        return "quality_regression"
    return None


def cluster_observations(rows: list[dict[str, Any]]) -> tuple[Counter, list[dict[str, Any]]]:
    counts: Counter = Counter()
    flagged: list[dict[str, Any]] = []
    for i, obs in enumerate(rows, start=1):
        bucket = classify_failure_bucket(obs)
        if bucket:
            counts[bucket] += 1
            cand = build_candidate_case(obs, i)
            if cand:
                cand["failure_bucket"] = bucket
                flagged.append(cand)
    return counts, flagged


def write_weekly_report(
    counts: Counter, flagged: list[dict[str, Any]], report_path: Path, candidates_path: Path
) -> None:
    lines = [
        "# VietWear AI Agent — Weekly Failure Clustering Report",
        "",
        f"Total flagged observations: **{sum(counts.values())}**",
        "",
        "| Failure Bucket | Count |",
        "|---|---|",
    ]
    if counts:
        for bucket, cnt in counts.most_common():
            lines.append(f"| `{bucket}` | {cnt} |")
    else:
        lines.append("| *(none)* | 0 |")

    if flagged:
        lines.extend(["", "## Sample Flagged Inputs (PII Redacted)", ""])
        for item in flagged[:10]:
            lines.append(f"- `{item['failure_bucket']}` (`{item['trace_id']}`): {redact_pii(item['input'])}")

    report_path.parent.mkdir(parents=True, exist_ok=True)
    report_path.write_text("\n".join(lines) + "\n", encoding="utf-8")

    with candidates_path.open("w", encoding="utf-8") as fh:
        for item in flagged:
            fh.write(json.dumps(item, ensure_ascii=False) + "\n")


def run_weekly_clustering(limit: int, report_path: Path, candidates_path: Path) -> int:
    base = os.getenv("LANGFUSE_BASE_URL", "https://cloud.langfuse.com").rstrip("/")
    pub = os.getenv("LANGFUSE_PUBLIC_KEY", "")
    sec = os.getenv("LANGFUSE_SECRET_KEY", "")
    rows: list[dict[str, Any]] = []
    if pub and sec:
        r = httpx.get(
            f"{base}/api/public/v2/observations",
            params={"type": "AGENT", "limit": limit, "fields": "core,basic,io,metadata"},
            auth=(pub, sec),
            timeout=15.0,
        )
        r.raise_for_status()
        rows = r.json().get("data", [])

    counts, flagged = cluster_observations(rows)
    write_weekly_report(counts, flagged, report_path, candidates_path)
    print(f"Clustered {len(rows)} traces -> {len(flagged)} flagged cases written to {report_path}")
    return len(flagged)


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--limit", type=int, default=50)
    parser.add_argument("--report", type=Path, default=Path(__file__).parent / "weekly_failure_report.md")
    parser.add_argument("--out", type=Path, default=Path(__file__).parent / "curated_candidates.jsonl")
    args = parser.parse_args()
    run_weekly_clustering(args.limit, args.report, args.out)
