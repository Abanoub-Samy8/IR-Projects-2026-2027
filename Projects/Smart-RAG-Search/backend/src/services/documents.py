"""Persistent registry of documents that can be queried through the API."""

from __future__ import annotations

import hashlib
import json
import re
import threading
from pathlib import Path
from typing import Any

from src.utils.io import atomic_write_json, now_iso
from src.utils import config

_lock = threading.RLock()
_FRONT_MATTER_RE = re.compile(r"^---\n(.*?)\n---\n?", re.DOTALL)
_UNICODE_ESCAPE_RE = re.compile(r"\\u([0-9a-fA-F]{4})")


def _decode_escaped(text: str) -> str:
    """Decode literal ``\\uXXXX`` sequences written by json.dumps in front matter."""
    if not text:
        return text
    return _UNICODE_ESCAPE_RE.sub(lambda m: chr(int(m.group(1), 16)), text)


def _front_matter(path: Path) -> dict[str, str]:
    try:
        raw = path.read_text(encoding="utf-8", errors="ignore")
    except OSError:
        return {}
    match = _FRONT_MATTER_RE.match(raw)
    if not match:
        return {}
    meta: dict[str, str] = {}
    for line in match.group(1).splitlines():
        if ":" not in line:
            continue
        key, value = line.split(":", 1)
        value = value.strip()
        if value.startswith('"') and value.endswith('"'):
            try:
                value = json.loads(value)
            except ValueError:
                value = value.strip('"')
        meta[key.strip()] = value
    return meta


def _atomic_write(payload: dict[str, Any]) -> None:
    atomic_write_json(config.DOCUMENTS_JSON, payload)

def _read_registry_unlocked() -> dict[str, Any]:
    if not config.DOCUMENTS_JSON.exists():
        return {"version": 1, "documents": []}
    try:
        data = json.loads(config.DOCUMENTS_JSON.read_text(encoding="utf-8"))
    except (OSError, ValueError):
        return {"version": 1, "documents": []}
    if not isinstance(data.get("documents"), list):
        data["documents"] = []
    return data


def _resolve(relative: str | None) -> Path | None:
    if not relative:
        return None
    path = Path(relative)
    return path if path.is_absolute() else config.PROJECT_ROOT / path


def _size_of(relative: str | None) -> int:
    path = _resolve(relative)
    try:
        return path.stat().st_size if path and path.is_file() else 0
    except OSError:
        return 0


def _subject_for_doc(title: str, url: str) -> str:
    text = (title or "").strip()
    for sep in (" - ", " — ", " – ", " | ", ": "):
        if sep in text:
            text = text.split(sep)[0].strip()
            break
    if not text or text.lower() == "document":
        try:
            from urllib.parse import urlparse

            segs = [seg for seg in urlparse(url or "").path.split("/") if seg]
            last = segs[-1] if segs else ""
        except Exception:
            last = ""
        text = re.sub(r"\.(html?|php|aspx?)$", "", last)
        text = re.sub(r"[_-]+", " ", text).strip()
    return text or "this topic"


def suggested_questions_for(title: str, url: str, *, clean_path: str | None = None) -> list[str]:
    """Build a small set of answerable starter questions for a document.

    Heuristic and document-aware (no LLM). Uses title/url and, when available,
    a quick scan of cleaned text for prominent headings/terms.
    """
    haystack = f"{title} {url}".lower()
    if "python" in haystack or "docs.python.org" in haystack:
        return [
            "What is Python?",
            "What can Python be used for?",
            "What topics does this Python tutorial cover?",
            "How do you get started with Python?",
        ]

    subject = _subject_for_doc(title, url)
    questions: list[str] = [
        f"What is {subject}?",
        f"Give a short summary of {subject}.",
        f"What are the key points about {subject} in this document?",
    ]

    lower = subject.lower()
    if any(k in lower for k in ("guide", "tutorial", "introduction", "getting started")):
        questions.append(f"What does this guide cover about {subject}?")
    elif any(k in lower for k in ("api", "reference", "documentation", "docs")):
        questions.append(f"What important details does this documentation mention about {subject}?")
    else:
        questions.append(f"What important details does this document mention about {subject}?")

    path = _resolve(clean_path)
    if path and path.is_file():
        try:
            raw = path.read_text(encoding="utf-8", errors="ignore")
            match = _FRONT_MATTER_RE.match(raw)
            body = raw[match.end() :] if match else raw
            candidates: list[str] = []
            for line in body.splitlines():
                candidate = line.strip().lstrip("#").strip()
                if not candidate or len(candidate) < 4 or len(candidate) > 70:
                    continue
                if candidate.lower() in {
                    "contents",
                    "references",
                    "see also",
                    "external links",
                    "notes",
                }:
                    continue
                if len(candidate.split()) <= 8:
                    candidates.append(candidate)
                if len(candidates) >= 12:
                    break
            picked: list[str] = []
            subj_norm = subject.lower()
            for candidate in candidates:
                c_norm = candidate.lower()
                if c_norm == subj_norm or subj_norm in c_norm or c_norm in subj_norm:
                    continue
                if c_norm in {q.lower() for q in questions}:
                    continue
                picked.append(candidate)
                if len(picked) >= 2:
                    break
            for candidate in picked[:2]:
                questions.append(f"What does the document say about {candidate}?")
        except OSError:
            pass

    seen: set[str] = set()
    out: list[str] = []
    for question in questions:
        key = question.strip().lower()
        if key and key not in seen:
            seen.add(key)
            out.append(question.strip())
    return out[:4]


def _backfill_unlocked() -> dict[str, Any]:
    """Create a registry from an existing index/raw files when none exists."""
    registry = _read_registry_unlocked()
    if registry["documents"]:
        return registry
    if not config.INDEX_JSON.exists():
        return registry

    try:
        index = json.loads(config.INDEX_JSON.read_text(encoding="utf-8"))
    except (OSError, ValueError):
        return registry

    groups: dict[str, list[dict[str, Any]]] = {}
    for item in index.get("docs", []):
        page_id = str(
            item.get("page_id")
            or str(item.get("chunk_id", "page")).split("-c")[0]
            or "page"
        )
        groups.setdefault(page_id, []).append(item)

    timestamp = now_iso()
    for page_id, chunks in groups.items():
        first = chunks[0]
        raw_rel = f"data/raw/{page_id}.md"
        clean_rel = f"data/clean/{page_id}.txt"
        meta = _front_matter(_resolve(raw_rel))
        title = _decode_escaped(meta.get("title") or str(first.get("title") or ""))
        url = meta.get("url") or str(first.get("url") or page_id)
        text = "\n".join(str(c.get("text") or "") for c in chunks)
        registry["documents"].append(
            {
                "id": page_id,
                "page_id": page_id,
                "url": url,
                "title": title or page_id,
                "raw_path": raw_rel,
                "clean_path": clean_rel,
                "doc_type": "md",
                "status": "ready",
                "created_at": meta.get("fetched_at") or timestamp,
                "updated_at": timestamp,
                "fetched_at": meta.get("fetched_at"),
                "chunk_count": len(chunks),
                "word_count": len(text.split()),
                "size_bytes": _size_of(raw_rel),
                "source": "backfill",
            }
        )
    _atomic_write(registry)
    return registry


def _sync_manifest_unlocked(registry: dict[str, Any]) -> bool:
    """Add or refresh documents listed in the crawler's pages.jsonl."""
    if not config.PAGES_JSONL.exists():
        return False
    try:
        records = [
            json.loads(line)
            for line in config.PAGES_JSONL.read_text(encoding="utf-8").splitlines()
            if line.strip()
        ]
    except (OSError, ValueError):
        return False

    by_id = {
        str(doc.get("id") or doc.get("page_id") or ""): doc
        for doc in registry["documents"]
    }
    changed = False
    timestamp = now_iso()
    for record in records:
        if not isinstance(record, dict):
            continue
        page_id = str(record.get("page_id") or "")
        if not page_id:
            continue
        doc_id = str(record.get("id") or page_id)
        raw_rel = str(record.get("doc_path") or f"data/raw/{page_id}.md")
        meta = _front_matter(_resolve(raw_rel))
        title = _decode_escaped(
            str(record.get("title") or meta.get("title") or page_id)
        )
        url = str(record.get("url") or meta.get("url") or raw_rel)
        existing = by_id.get(doc_id)
        if existing is None:
            # The registry may have an id derived from the URL while the crawl
            # manifest only carries page_id; treat them as the same document.
            existing = next(
                (
                    doc
                    for doc in registry["documents"]
                    if str(doc.get("page_id") or "") == page_id
                ),
                None,
            )
            if existing is not None:
                by_id[str(existing.get("id"))] = existing
        if existing is None:
            existing = {
                "id": doc_id,
                "page_id": page_id,
                "url": url,
                "title": title,
                "raw_path": raw_rel,
                "clean_path": f"data/clean/{page_id}.txt",
                "doc_type": str(record.get("doc_type") or "md"),
                "status": "queued",
                "created_at": str(record.get("fetched_at") or timestamp),
                "source": "crawl",
            }
            registry["documents"].append(existing)
            by_id[doc_id] = existing
            changed = True
        else:
            for key, value in {
                "page_id": page_id,
                "url": url,
                "title": title,
                "raw_path": raw_rel,
                "fetched_at": record.get("fetched_at"),
                "etag": record.get("etag"),
                "last_modified": record.get("last_modified"),
                "size_bytes": _size_of(raw_rel),
            }.items():
                if existing.get(key) != value:
                    existing[key] = value
                    changed = True
    return changed


def load_registry() -> dict[str, Any]:
    """Return the registry, backfilling/syncing from disk when necessary."""
    with _lock:
        registry = _backfill_unlocked()
        if _sync_manifest_unlocked(registry):
            _atomic_write(registry)
        return registry


def save_registry(registry: dict[str, Any]) -> None:
    with _lock:
        registry.setdefault("version", 1)
        registry.setdefault("documents", [])
        _atomic_write(registry)


def document_id_for_url(url: str) -> str:
    normalized = (url or "").strip().rstrip("/")
    return f"d{hashlib.sha256(normalized.encode('utf-8')).hexdigest()[:12]}"


def page_id_for_url(url: str) -> str:
    return document_id_for_url(url)


def get_document(document_id: str) -> dict[str, Any] | None:
    with _lock:
        registry = _backfill_unlocked()
        for doc in registry["documents"]:
            if str(doc.get("id")) == document_id:
                return dict(doc)
        return None


def upsert_document(record: dict[str, Any]) -> dict[str, Any]:
    """Insert or update a document record, preserving its original created_at."""
    with _lock:
        registry = _backfill_unlocked()
        documents = registry["documents"]
        doc_id = str(record.get("id") or "")
        for index, existing in enumerate(documents):
            if str(existing.get("id")) == doc_id:
                merged = dict(existing)
                merged.update(record)
                merged.setdefault("created_at", existing.get("created_at") or now_iso())
                documents[index] = merged
                _atomic_write(registry)
                return dict(merged)
        new_doc = dict(record)
        new_doc.setdefault("created_at", now_iso())
        new_doc.setdefault("status", "queued")
        documents.append(new_doc)
        _atomic_write(registry)
        return dict(new_doc)


def delete_document_record(document_id: str) -> dict[str, Any] | None:
    with _lock:
        registry = _backfill_unlocked()
        for index, doc in enumerate(registry["documents"]):
            if str(doc.get("id")) == document_id:
                removed = registry["documents"].pop(index)
                _atomic_write(registry)
                return dict(removed)
        return None


def list_documents() -> list[dict[str, Any]]:
    return [dict(doc) for doc in load_registry()["documents"]]


def document_payload() -> dict[str, Any]:
    """Shape consumed by the Flutter Corpus tab."""
    documents = list_documents()
    items: list[dict[str, Any]] = []
    chunks = 0
    words = 0
    ready = 0
    for doc in documents:
        status = str(doc.get("status") or "unknown")
        if status == "ready":
            ready += 1
        doc_chunks = int(doc.get("chunk_count") or 0)
        doc_words = int(doc.get("word_count") or 0)
        chunks += doc_chunks
        words += doc_words
        raw_rel = str(doc.get("raw_path") or "")
        title = _decode_escaped(str(doc.get("title") or "Untitled document"))
        url = str(doc.get("url") or raw_rel)
        clean_rel = str(doc.get("clean_path") or "")
        items.append(
            {
                "id": str(doc.get("id") or ""),
                "page_id": doc.get("page_id"),
                "url": url,
                "title": title,
                "chunk_count": doc_chunks,
                "word_count": doc_words,
                "size_bytes": int(doc.get("size_bytes") or _size_of(raw_rel)),
                "created_at": str(doc.get("created_at") or now_iso()),
                "updated_at": str(doc.get("updated_at") or doc.get("created_at") or ""),
                "status": status,
                "error": doc.get("error"),
                "suggested_questions": suggested_questions_for(
                    title, url, clean_path=clean_rel
                ),
            }
        )
    return {
        "documents": items,
        "counts": {
            "documents": len(items),
            "chunks": chunks,
            "words": words,
            "ready_documents": ready,
        },
    }

