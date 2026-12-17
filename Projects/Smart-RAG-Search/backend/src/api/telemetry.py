"""Anonymised runtime telemetry for the evaluation dashboard."""

from __future__ import annotations

import hashlib
import json
from typing import Any

from src.utils.io import now_iso
from src.utils import config


def _index_doc_count() -> int:
    if not config.INDEX_JSON.exists():
        return 0
    try:
        data = json.loads(config.INDEX_JSON.read_text(encoding="utf-8"))
        return int(data.get("doc_count") or len(data.get("docs") or []))
    except (OSError, ValueError, TypeError):
        return 0


def record_ask_event(question: str, result: dict[str, Any], latency_ms: float) -> None:
    """Append one event. Never store the raw question, only its hash and size."""
    sources = result.get("sources")
    source_list = sources if isinstance(sources, list) else []
    top_score: float | None = None
    if source_list:
        first = source_list[0]
        if isinstance(first, dict):
            try:
                top_score = float(first.get("score") or 0.0)
            except (TypeError, ValueError):
                top_score = None

    event = {
        "ts": now_iso(),
        "question_hash": hashlib.sha256(question.encode("utf-8")).hexdigest()[:16],
        "question_chars": len(question),
        "top_score": top_score,
        "sources_count": len(source_list),
        "refused": str(result.get("answer") or "").strip().lower()
        == "not found in the corpus",
        "latency_ms": round(float(latency_ms), 1),
        "answer_chars": len(str(result.get("answer") or "")),
        "index_doc_count": _index_doc_count(),
        "model": config.LLM_MODEL_FILE,
    }
    config.ASK_EVENTS_JSONL.parent.mkdir(parents=True, exist_ok=True)
    with config.ASK_EVENTS_JSONL.open("a", encoding="utf-8") as handle:
        handle.write(json.dumps(event, ensure_ascii=False) + "\n")
