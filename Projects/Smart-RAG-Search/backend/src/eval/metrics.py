"""Compute the metrics shown on the Flutter evaluation dashboard.

Retrieval metrics are generated from the live index using each document's title
and section headings as queries: a query "hits" when the top-ranked chunks come
from the same document. Answer metrics come from anonymised ``/ask`` telemetry.
"""

from __future__ import annotations

import json
import math
import time
from pathlib import Path
from typing import Any

from src.utils.io import now_iso
from src.retrieval.core.rank import _cosine_scores
from src.services import documents as document_store
from src.utils import config

MAX_QUERIES = 40


def _read_index() -> dict[str, Any]:
    if not config.INDEX_JSON.exists():
        return {"docs": [], "doc_count": 0, "built_at": None}
    try:
        return json.loads(config.INDEX_JSON.read_text(encoding="utf-8"))
    except (OSError, ValueError):
        return {"docs": [], "doc_count": 0, "built_at": None}


def _read_events() -> list[dict[str, Any]]:
    if not config.ASK_EVENTS_JSONL.exists():
        return []
    events: list[dict[str, Any]] = []
    try:
        for line in config.ASK_EVENTS_JSONL.read_text(encoding="utf-8").splitlines():
            if line.strip():
                events.append(json.loads(line))
    except (OSError, ValueError):
        return []
    return events


def _mean(values: list[float]) -> float:
    return sum(values) / len(values) if values else 0.0


def retrieval_metrics(index: dict[str, Any], k: int = config.TOP_K) -> dict[str, Any]:
    docs: list[dict[str, Any]] = list(index.get("docs") or [])
    if not docs:
        return {
            "queries": 0,
            "hit_at_1": 0.0,
            "hit_at_k": 0,
            "mrr": 0.0,
            "ndcg_at_k": 0.0,
            "mean_top_score": 0.0,
            "mean_latency_ms": 0.0,
        }

    queries: list[tuple[str, str]] = []
    sections_by_page: dict[str, list[str]] = {}
    for item in docs:
        page_id = str(item.get("page_id") or "")
        section = str(item.get("section") or "").strip()
        if page_id and section:
            sections_by_page.setdefault(page_id, [])
            if section not in sections_by_page[page_id]:
                sections_by_page[page_id].append(section)

    for doc in document_store.list_documents():
        if len(queries) >= MAX_QUERIES:
            break
        page_id = str(doc.get("page_id") or doc.get("id") or "")
        title = document_store._decode_escaped(str(doc.get("title") or ""))
        if title:
            queries.append((title, page_id))
        for section in sections_by_page.get(page_id, [])[:2]:
            if len(queries) >= MAX_QUERIES:
                break
            if section.lower() != title.lower():
                queries.append((f"{title} — {section}", page_id))

    if not queries:
        # Fall back to chunk text when the registry is empty.
        for item in docs[:MAX_QUERIES]:
            queries.append(
                (
                    " ".join(str(item.get("text") or "").split()[:12]),
                    str(item.get("page_id") or ""),
                )
            )

    hit_one = 0
    hit_k = 0
    reciprocal = 0.0
    ndcg = 0.0
    top_scores: list[float] = []
    latencies: list[float] = []

    for query, target_page in queries:
        started = time.perf_counter()
        scores = _cosine_scores(index, query)[:k]
        latencies.append((time.perf_counter() - started) * 1000)
        ranked = [docs[doc_id] for doc_id, _ in scores if 0 <= doc_id < len(docs)]
        positions = [
            position
            for position, item in enumerate(ranked, start=1)
            if str(item.get("page_id") or "") == target_page
        ]
        if positions:
            first = positions[0]
            hit_k += 1
            if first == 1:
                hit_one += 1
            reciprocal += 1.0 / first
            ndcg += 1.0 / math.log2(first + 1)
        if scores:
            top_scores.append(float(scores[0][1]))

    count = len(queries)
    return {
        "queries": count,
        "hit_at_1": hit_one / count if count else 0.0,
        "hit_at_k": hit_k / count if count else 0,
        "mrr": reciprocal / count if count else 0.0,
        "ndcg_at_k": ndcg / count if count else 0.0,
        "mean_top_score": _mean(top_scores),
        "mean_latency_ms": _mean(latencies),
    }


def answer_metrics() -> dict[str, Any]:
    events = _read_events()
    if not events:
        return {
            "total": 0,
            "answered": 0,
            "refusals": 0,
            "refusal_rate": 0.0,
            "average_sources": 0.0,
            "average_top_score": 0.0,
            "average_latency_ms": 0.0,
        }

    refusals = sum(1 for event in events if event.get("refused") is True)
    source_counts = [float(event.get("sources_count") or 0) for event in events]
    top_scores: list[float] = []
    for event in events:
        score = event.get("top_score")
        if isinstance(score, (int, float)):
            top_scores.append(float(score))
    latencies = [float(event.get("latency_ms") or 0) for event in events]
    total = len(events)
    return {
        "total": total,
        "answered": total - refusals,
        "refusals": refusals,
        "refusal_rate": refusals / total if total else 0.0,
        "average_sources": _mean(source_counts),
        "average_top_score": _mean(top_scores),
        "average_latency_ms": _mean(latencies),
    }


def build_snapshot() -> dict[str, Any]:
    """Return the full dashboard payload expected by ``GET /evaluation``."""
    index = _read_index()
    documents = document_store.list_documents()
    index_docs: list[dict[str, Any]] = list(index.get("docs") or [])

    chunks = int(index.get("doc_count") or len(index_docs))
    words = sum(int(doc.get("word_count") or 0) for doc in documents)
    if not words:
        words = sum(len(str(item.get("text") or "").split()) for item in index_docs)

    ready_documents = sum(1 for doc in documents if doc.get("status") == "ready")
    with_chunks = {
        str(doc.get("page_id") or doc.get("id"))
        for doc in documents
        if int(doc.get("chunk_count") or 0) > 0
    }
    known_pages = {str(doc.get("page_id") or doc.get("id")) for doc in documents}
    orphan_chunks = sum(
        1
        for item in index_docs
        if str(item.get("page_id") or "") and str(item.get("page_id")) not in known_pages
    )

    built_at = str(index.get("built_at") or "")
    updated_at = max(
        (str(doc.get("updated_at") or "") for doc in documents), default=""
    )
    if not index_docs:
        freshness = "empty"
    elif not built_at:
        freshness = "unknown"
    elif updated_at and updated_at > built_at:
        freshness = "stale"
    else:
        freshness = "fresh"

    return {
        "generated_at": now_iso(),
        "corpus": {
            "documents": len(documents),
            "chunks": chunks,
            "words": words,
            "index_ready": bool(index_docs),
            "model_ready": config.LLM_MODEL_PATH.exists(),
        },
        "retrieval": retrieval_metrics(index),
        "answers": answer_metrics(),
        "quality": {
            "coverage": len(with_chunks) / len(documents) if documents else 0.0,
            "average_chunks_per_document": chunks / len(documents) if documents else 0.0,
            "orphan_chunks": orphan_chunks,
            "index_freshness": freshness,
        },
        "documents": [
            {
                "title": document_store._decode_escaped(
                    str(doc.get("title") or "Untitled")
                ),
                "chunks": int(doc.get("chunk_count") or 0),
                "words": int(doc.get("word_count") or 0),
            }
            for doc in documents
        ],
    }


def save_snapshot(snapshot: dict[str, Any], path: Path | None = None) -> Path:
    target = path or config.EVAL_METRICS_JSON
    target.parent.mkdir(parents=True, exist_ok=True)
    tmp = target.with_suffix(target.suffix + ".tmp")
    tmp.write_text(
        json.dumps(snapshot, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )
    tmp.replace(target)
    return target
