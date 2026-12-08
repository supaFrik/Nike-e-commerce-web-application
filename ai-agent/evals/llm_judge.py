"""Langfuse LLM-as-a-Judge evaluator (faithfulness, brand_voice, helpfulness) with deterministic fallback."""

import argparse
import json
import os
import re
from dataclasses import dataclass
from typing import Any

import httpx

from app.guardrails.output_guard import OutputGuard

RAW_MD_PATH_RE = re.compile(r"\b(?:vi|en)/[a-z0-9_-]+\.md\b", re.IGNORECASE)


@dataclass(frozen=True)
class JudgeScores:
    faithfulness: float
    brand_voice: float
    helpfulness: float
    rationale: str


def evaluate_turn_deterministic(
    user_message: str, assistant_output: str, locale: str = "vi"
) -> JudgeScores:
    guard = OutputGuard()
    out_check = guard.inspect(assistant_output, allow_pii=False, locale=locale)

    reasons: list[str] = []
    brand_score = 1.0
    if not out_check.safe:
        brand_score = 0.0
        reasons.append(f"brand_violation:{out_check.violation_code}")
    if RAW_MD_PATH_RE.search(assistant_output):
        brand_score = min(brand_score, 0.5)
        reasons.append("raw_markdown_file_path_leaked")

    text = assistant_output.strip()
    helpfulness = 1.0 if len(text) >= 20 else 0.2
    if "tạm thời" in text.lower() or "temporarily busy" in text.lower():
        helpfulness = 0.3
        reasons.append("fallback_busy_response")

    faithfulness = 1.0 if out_check.safe and len(text) >= 20 else 0.4
    if not reasons:
        reasons.append("grounded_and_brand_safe")

    return JudgeScores(
        faithfulness=round(faithfulness, 2),
        brand_voice=round(brand_score, 2),
        helpfulness=round(helpfulness, 2),
        rationale="; ".join(reasons),
    )


def evaluate_turn_with_llm(
    user_message: str, assistant_output: str, locale: str = "vi"
) -> JudgeScores:
    if not (os.getenv("GEMINI_API_KEY") or os.getenv("OPENAI_API_KEY")):
        return evaluate_turn_deterministic(user_message, assistant_output, locale=locale)

    try:
        import litellm

        model = "gemini/gemini-2.5-flash" if os.getenv("GEMINI_API_KEY") else "openai/gpt-4o-mini"
        prompt = (
            "Score this VietWear customer-support AI turn as JSON with keys "
            "`faithfulness` (0-1), `brand_voice` (0-1, 0 if competitor mentioned or raw .md path leaked), "
            "`helpfulness` (0-1), and `rationale` (short string).\n"
            f"User: {user_message[:500]}\nAssistant: {assistant_output[:1000]}"
        )
        resp = litellm.completion(
            model=model,
            messages=[{"role": "user", "content": prompt}],
            response_format={"type": "json_object"},
            timeout=10.0,
        )
        parsed = json.loads(resp.choices[0].message.content)
        return JudgeScores(
            faithfulness=float(parsed.get("faithfulness", 0.5)),
            brand_voice=float(parsed.get("brand_voice", 0.5)),
            helpfulness=float(parsed.get("helpfulness", 0.5)),
            rationale=str(parsed.get("rationale", "llm_judged"))[:400],
        )
    except Exception:
        return evaluate_turn_deterministic(user_message, assistant_output, locale=locale)


def score_recent_langfuse_traces(limit: int = 20, dry_run: bool = False) -> list[dict[str, Any]]:
    base = os.getenv("LANGFUSE_BASE_URL", "https://cloud.langfuse.com").rstrip("/")
    pub = os.getenv("LANGFUSE_PUBLIC_KEY", "")
    sec = os.getenv("LANGFUSE_SECRET_KEY", "")
    if not pub or not sec:
        print("LANGFUSE_PUBLIC_KEY / LANGFUSE_SECRET_KEY not set; skipping remote judge run.")
        return []

    auth = (pub, sec)
    r = httpx.get(
        f"{base}/api/public/v2/observations",
        params={"type": "AGENT", "limit": limit, "fields": "core,basic,io,metadata"},
        auth=auth,
        timeout=15.0,
    )
    r.raise_for_status()
    rows = r.json().get("data", [])
    results: list[dict[str, Any]] = []

    for obs in rows:
        tid = obs.get("traceId")
        inp = obs.get("input")
        out = obs.get("output")
        user_msg = inp.get("message", "") if isinstance(inp, dict) else str(inp or "")
        locale = inp.get("locale", "vi") if isinstance(inp, dict) else "vi"
        ans = out.get("answer", "") if isinstance(out, dict) else str(out or "")
        if not tid or not user_msg:
            continue

        scores = evaluate_turn_with_llm(user_msg, ans, locale=locale)
        record = {
            "trace_id": tid,
            "faithfulness": scores.faithfulness,
            "brand_voice": scores.brand_voice,
            "helpfulness": scores.helpfulness,
            "rationale": scores.rationale,
        }
        results.append(record)

        if not dry_run:
            for metric_name, val in (
                ("judge_faithfulness", scores.faithfulness),
                ("judge_brand_voice", scores.brand_voice),
                ("judge_helpfulness", scores.helpfulness),
            ):
                httpx.post(
                    f"{base}/api/public/scores",
                    json={"traceId": tid, "name": metric_name, "value": val, "comment": scores.rationale},
                    auth=auth,
                    timeout=10.0,
                )
    print(f"Evaluated {len(results)} Langfuse AGENT traces (dry_run={dry_run}).")
    return results


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--limit", type=int, default=20)
    parser.add_argument("--dry-run", action="store_true")
    args = parser.parse_args()
    score_recent_langfuse_traces(limit=args.limit, dry_run=args.dry_run)
