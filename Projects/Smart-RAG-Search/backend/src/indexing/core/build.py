"""Index building orchestration."""

from __future__ import annotations

from pathlib import Path
from typing import Any

from src.preprocessing import preprocess
from src.utils import config

from .store import save_index
from .text import chunk_text
from .tfidf import build_tfidf


def build_index(chunks: list[dict], index_path: str | Path | None = None) -> dict[str, Any]:
    """Build and persist an inverted TF-IDF index.

    Index format (JSON-serializable):
    {
      "version": 1,
      "doc_count": N,
      "docs": [{"chunk_id", "page_id", "url", "title", "section", "text"}...],
      "idf": {"term": idf},
      "doc_norms": [norm...],
      "postings": {"term": {"doc_id": weight, ...}}
    }
    """
    docs_meta: list[dict[str, Any]] = []
    docs_tokens: list[list[str]] = []
    for i, chunk in enumerate(chunks):
        text = chunk_text(chunk)
        tokens = preprocess(text)
        docs_tokens.append(tokens)
        docs_meta.append({
            "doc_id": i,
            "chunk_id": chunk.get("chunk_id", f"chunk-{i+1}"),
            "page_id": chunk.get("page_id"),
            "url": chunk.get("url"),
            "title": chunk.get("title"),
            "section": chunk.get("section"),
            "text": chunk.get("text", ""),
        })

    postings, idf, doc_norms = build_tfidf(docs_tokens)
    # JSON keys must be strings
    postings_json = {term: {str(doc_id): w for doc_id, w in weights.items()} for term, weights in postings.items()}
    index = {
        "version": 1,
        "doc_count": len(docs_meta),
        "docs": docs_meta,
        "idf": idf,
        "doc_norms": doc_norms,
        "postings": postings_json,
    }

    out = Path(index_path) if index_path else config.INDEX_DIR / "index.json"
    save_index(index, out)
    index["index_path"] = str(out)
    return index
