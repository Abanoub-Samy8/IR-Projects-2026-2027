"""RAG orchestration: retrieve -> prompt -> local LLM -> cite/refuse.

No course notebook covers this layer; LLM is integration, not a CS418 topic.
The returned dict is the payload consumed by the Flutter frontend.
"""

from __future__ import annotations

from src.retrieval import search
from src.utils import config

from .llm_client import generate
from .prompt_builder import REFUSAL_TEXT, build_prompt


def _refusal() -> dict:
    return {"answer": REFUSAL_TEXT, "sources": []}


def _project_source(chunk: dict) -> dict:
    score = chunk.get("score", 0.0)
    try:
        score_f = float(score)
    except Exception:
        score_f = 0.0
    return {
        "url": chunk.get("url") or "",
        "title": chunk.get("title") or "",
        "section": chunk.get("section") or "",
        "chunk_id": chunk.get("chunk_id") or "",
        "score": score_f,
    }


def answer(question: str, k: int = config.ANSWER_TOP_K, mode: str | None = None) -> dict:
    """Return {"answer", "sources"}; answer must be grounded in the chunks."""
    question = (question or "").strip()
    if not question:
        return _refusal()

    try:
        retrieved = search(question, k=k, mode=mode)
    except FileNotFoundError:
        return _refusal()
    except Exception:
        return _refusal()

    if not retrieved:
        return _refusal()

    top_score = float(retrieved[0].get("score", 0.0) or 0.0)
    if top_score < config.RETRIEVAL_MIN_SCORE:
        return _refusal()

    prompt = build_prompt(question, retrieved)
    try:
        text = (generate(prompt) or "").strip()
    except Exception:
        return _refusal()

    if not text:
        return _refusal()
    if text.lower() == REFUSAL_TEXT.lower() or REFUSAL_TEXT.lower() in text.lower():
        # Normalize any refusal-like response
        return _refusal()

    sources = [_project_source(c) for c in retrieved]
    return {"answer": text, "sources": sources}
