"""Hybrid retrieval: TF-IDF cosine fused with dense ChromaDB neighbours.

Lexical side (course baseline, Section6&7.ipynb) builds a query TF-IDF vector
with the shared ``vectorize_query`` helper and ranks by boosted cosine. Dense
side asks ChromaDB for the nearest chunk embeddings. ``RETRIEVAL_MODE`` picks
``tfidf``, ``semantic`` or ``hybrid``; hybrid merges both ranked lists with
Reciprocal Rank Fusion (RRF) so cosine similarity and vector distance never
need to be put on the same scale.
"""

from __future__ import annotations

from typing import Any

from src.indexing.core.tfidf import vectorize_query
from src.preprocessing import preprocess
from src.utils import config

from .store import load_index

VALID_MODES = {"tfidf", "semantic", "hybrid"}


def _resolve_mode(mode: str | None) -> str:
    """Use the explicit mode, otherwise the configured default."""
    configured = str(getattr(config, "RETRIEVAL_MODE", "tfidf") or "tfidf").strip().lower()
    selected = (mode or configured).strip().lower()
    return selected if selected in VALID_MODES else configured


_DEFINITION_PREFIXES = (
    "what is ",
    "what are ",
    "who is ",
    "define ",
    "definition of ",
)
_NOISY_SECTIONS = {section.lower() for section in config.NOISY_SECTIONS}
_DEFINITION_INTENT_TOKENS = {"defin", "definit", "definition", "describe"}


def _is_definitional(query: str) -> bool:
    text = " ".join((query or "").strip().lower().split())
    return text.startswith(_DEFINITION_PREFIXES)


def _relevance_boost(doc: dict, q_tokens: list[str], definitional: bool) -> float:
    boost = 1.0
    title = str(doc.get("title") or "").lower()
    section = str(doc.get("section") or "").lower()

    if any(term in title or term in section for term in q_tokens if term):
        boost *= config.FIELD_MATCH_BOOST

    if section.strip() in _NOISY_SECTIONS:
        boost *= config.NOISY_SECTION_PENALTY

    chunk_id = str(doc.get("chunk_id") or "").lower()
    if chunk_id.endswith(("-c001", "-c000")):
        boost *= (
            config.LEAD_CHUNK_BOOST
            if definitional
            else config.LEAD_CHUNK_BOOST_GENERAL
        )
    return boost


def _cosine_scores(index: dict, query: str) -> list[tuple[int, float]]:
    docs = index.get("docs", [])
    idf = index.get("idf", {})
    norms = index.get("doc_norms", [])
    postings = index.get("postings", {})

    q_tokens = preprocess(query)
    definitional = _is_definitional(query)
    if definitional:
        narrowed = [
            token for token in q_tokens if token not in _DEFINITION_INTENT_TOKENS
        ]
        if narrowed:
            q_tokens = narrowed
    q_vec, q_norm = vectorize_query(q_tokens, idf)
    if q_norm == 0.0:
        return []

    dot: dict[int, float] = {}
    for term, qw in q_vec.items():
        for doc_id_str, dw in postings.get(term, {}).items():
            doc_id = int(doc_id_str)
            dot[doc_id] = dot.get(doc_id, 0.0) + qw * float(dw)

    scores: list[tuple[int, float]] = []
    for doc_id, value in dot.items():
        denom = q_norm * float(norms[doc_id] if doc_id < len(norms) else 0.0)
        if denom <= 0:
            continue
        doc = docs[doc_id] if 0 <= doc_id < len(docs) else {}
        score = (value / denom) * _relevance_boost(doc, q_tokens, definitional)
        scores.append((doc_id, score))
    scores.sort(key=lambda x: x[1], reverse=True)
    return scores


def _lexical_results(index: dict, query: str, k: int) -> list[dict]:
    """Rank chunks by boosted TF-IDF cosine and return result dicts."""
    scores = _cosine_scores(index, query)[: max(k, 0)]
    docs = index.get("docs", [])
    results: list[dict] = []
    for doc_id, score in scores:
        if doc_id < 0 or doc_id >= len(docs):
            continue
        d = docs[doc_id]
        results.append(
            {
                "chunk_id": d.get("chunk_id"),
                "url": d.get("url"),
                "title": d.get("title"),
                "section": d.get("section"),
                "text": d.get("text"),
                "score": float(score),
            }
        )
    return results


def _semantic_results(query: str, k: int) -> list[dict]:
    """Query the ChromaDB store; degrade to ``[]`` when it is unavailable."""
    try:
        from src.retrieval import semantic
    except Exception:  # noqa: BLE001 - optional dependency
        return []
    try:
        if not semantic.available():
            return []
        return semantic.query(query, k=k)
    except Exception:  # noqa: BLE001 - a broken vector store must not break /ask
        return []


def _rrf_fuse(lexical: list[dict], semantic: list[dict], k: int) -> list[dict]:
    """Merge two ranked lists with Reciprocal Rank Fusion.

    ``score`` reported to callers stays a similarity in ``[0, 1]`` (the max of
    the lexical cosine and the semantic similarity) so the refusal threshold in
    ``rag.answer`` keeps its meaning. Ordering uses the RRF score instead.
    """
    lexical_by_id = {str(i.get("chunk_id")): i for i in lexical if i.get("chunk_id")}
    semantic_by_id = {str(i.get("chunk_id")): i for i in semantic if i.get("chunk_id")}

    rrf: dict[str, float] = {}
    for rank, item in enumerate(lexical):
        chunk_id = str(item.get("chunk_id") or "")
        if not chunk_id:
            continue
        rrf[chunk_id] = rrf.get(chunk_id, 0.0) + config.HYBRID_LEXICAL_WEIGHT / (
            config.RRF_K + rank + 1
        )
    for rank, item in enumerate(semantic):
        chunk_id = str(item.get("chunk_id") or "")
        if not chunk_id:
            continue
        rrf[chunk_id] = rrf.get(chunk_id, 0.0) + config.HYBRID_SEMANTIC_WEIGHT / (
            config.RRF_K + rank + 1
        )

    fused: list[dict] = []
    ordered = sorted(rrf.items(), key=lambda kv: kv[1], reverse=True)[: max(k, 0)]
    for chunk_id, rrf_score in ordered:
        lex = lexical_by_id.get(chunk_id)
        sem = semantic_by_id.get(chunk_id)
        base: dict[str, Any] = lex or sem or {}
        lexical_score = float((lex or {}).get("score", 0.0) or 0.0)
        semantic_score = float((sem or {}).get("score", 0.0) or 0.0)
        fused.append(
            {
                "chunk_id": base.get("chunk_id") or chunk_id,
                "url": base.get("url"),
                "title": base.get("title"),
                "section": base.get("section"),
                "text": base.get("text") or (sem or {}).get("text") or "",
                "score": max(lexical_score, semantic_score),
                "lexical_score": lexical_score,
                "semantic_score": semantic_score,
                "rrf_score": rrf_score,
            }
        )
    return fused


def search(query: str, k: int = 5, index_path=None, mode: str | None = None) -> list[dict]:
    """Retrieve the top ``k`` chunks using an explicit or configured mode."""
    mode = _resolve_mode(mode)

    if mode == "semantic":
        results = _semantic_results(query, k=k)
        if results:
            return results
        # Empty/unavailable vector store: fall back to the lexical index.
        mode = "tfidf"

    index = load_index(index_path)

    if mode == "tfidf":
        return _lexical_results(index, query, k=k)

    # hybrid: rank both sides, then fuse. Without a vector store this is lexical.
    lexical = _lexical_results(index, query, k=max(config.HYBRID_LEXICAL_TOP_K, k))
    semantic = _semantic_results(query, k=config.SEMANTIC_TOP_K)
    if not semantic:
        return lexical[: max(k, 0)]
    return _rrf_fuse(lexical, semantic, k=k)
