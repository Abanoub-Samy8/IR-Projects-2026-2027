"""Shared crawl → extract → dedup → chunk → index pipeline.

Both the CLI and the HTTP API call these functions so a document added from the
app is indexed exactly like a document added from the command line.
"""

from __future__ import annotations

import json
import logging
import threading
from pathlib import Path
from typing import Any, Callable

from src.crawling.crawler import crawl_single_url
from src.utils.io import now_iso, write_jsonl
from src.crawling.dedup import dedup
from src.crawling.extract import extract_text
from src.indexing import build_index
from src.indexing.core.store import save_index
from src.preprocessing import chunk
from src.utils import config

from . import documents as document_store
from . import jobs as job_store

logger = logging.getLogger(__name__)

# Index files are replaced wholesale; serialise mutations so a reader never sees
# a half-rebuilt index and two ingestion jobs cannot clobber each other.
pipeline_lock = threading.RLock()

ProgressCallback = Callable[[str, float, str], None]


def _emit(callback: ProgressCallback | None, stage: str, progress: float, message: str) -> None:
    if callback is not None:
        callback(stage, progress, message)


def _resolve(relative: str | None) -> Path | None:
    if not relative:
        return None
    path = Path(relative)
    return path if path.is_absolute() else config.PROJECT_ROOT / path


def _safe_unlink(relative: str | None, *allowed_dirs: Path) -> bool:
    path = _resolve(relative)
    if path is None or not path.exists() or not path.is_file():
        return False
    resolved = path.resolve()
    for directory in allowed_dirs:
        if directory.resolve() in resolved.parents:
            resolved.unlink(missing_ok=True)
            return True
    return False


def _read_manifest() -> list[dict[str, Any]]:
    if not config.PAGES_JSONL.exists():
        return []
    try:
        records: list[dict[str, Any]] = []
        for line in config.PAGES_JSONL.read_text(encoding="utf-8").splitlines():
            if line.strip():
                records.append(json.loads(line))
        return records
    except (OSError, ValueError):
        return []


def _empty_index() -> dict[str, Any]:
    return {
        "version": 1,
        "doc_count": 0,
        "docs": [],
        "idf": {},
        "doc_norms": [],
        "postings": {},
        "built_at": now_iso(),
    }


def _rebuild_semantic(chunks: list[dict[str, Any]]) -> int:
    """Rebuild the ChromaDB vector store; never fail the TF-IDF rebuild.

    The vector side is optional integration, so a missing package or a download
    failure degrades hybrid retrieval to lexical instead of breaking ingestion.
    """
    try:
        from src.retrieval import semantic
    except Exception:  # noqa: BLE001 - optional dependency
        logger.warning("chromadb unavailable; skipping semantic index rebuild")
        return 0
    try:
        if not semantic.available():
            logger.warning("chromadb unavailable; skipping semantic index rebuild")
            return 0
        return semantic.rebuild(chunks)
    except Exception:  # noqa: BLE001
        logger.exception("Semantic index rebuild failed; hybrid falls back to TF-IDF")
        return 0


def collect_pages() -> list[dict[str, Any]]:
    """Turn every registered document into a page ready for chunking."""
    pages: list[dict[str, Any]] = []
    for doc in document_store.list_documents():
        if doc.get("status") == "deleted":
            continue
        raw_rel = str(doc.get("raw_path") or f"data/raw/{doc.get('page_id')}.md")
        raw_path = _resolve(raw_rel)
        if raw_path is None or not raw_path.is_file():
            continue
        extracted = extract_text(str(raw_path), str(doc.get("url") or raw_path.name))
        meta = document_store._front_matter(raw_path)
        meta_url = str(meta.get("url") or "")
        url = (
            meta_url
            if meta_url.startswith(("http://", "https://"))
            else str(doc.get("url") or raw_path.name)
        )
        title = document_store._decode_escaped(
            str(doc.get("title") or meta.get("title") or extracted.get("title") or "")
        )
        pages.append(
            {
                "page_id": str(doc.get("page_id") or doc.get("id") or ""),
                "url": url,
                "title": title or str(doc.get("id") or "Untitled"),
                "section": extracted.get("section") or title or "Document",
                "text": extracted.get("text", ""),
                "doc_path": raw_rel,
                "doc_type": str(doc.get("doc_type") or "md"),
                "registry_id": str(doc.get("id") or ""),
            }
        )
    return pages


def rebuild_index(progress_callback: ProgressCallback | None = None) -> dict[str, Any]:
    """Rebuild the index from all registered documents and refresh their stats."""
    with pipeline_lock:
        pages = collect_pages()
        _emit(progress_callback, "preprocessing", 0.55, "Cleaning and chunking text")

        kept_pages: list[dict[str, Any]] = []
        dedup_report: dict[str, Any] = {"kept_pages": 0}
        if pages:
            kept_pages, dedup_report = dedup(pages)

        config.CLEAN_DIR.mkdir(parents=True, exist_ok=True)
        chunks: list[dict[str, Any]] = []
        kept_ids: set[str] = set()
        for page in kept_pages:
            page_id = str(page.get("page_id") or "")
            clean_rel = f"data/clean/{page_id}.txt"
            (config.PROJECT_ROOT / clean_rel).write_text(
                str(page.get("text") or ""), encoding="utf-8"
            )
            page_chunks = chunk(
                text=str(page.get("text") or ""),
                title=str(page.get("title") or ""),
                url=str(page.get("url") or ""),
                page_id=page_id or None,
            )
            chunks.extend(page_chunks)
            registry_id = str(page.get("registry_id") or page_id)
            doc = document_store.get_document(registry_id)
            if doc is not None:
                doc.update(
                    {
                        "page_id": page_id,
                        "url": page.get("url"),
                        "title": page.get("title"),
                        "clean_path": clean_rel,
                        "status": "ready",
                        "error": None,
                        "chunk_count": len(page_chunks),
                        "word_count": len(str(page.get("text") or "").split()),
                        "size_bytes": page.get("bytes")
                        or doc.get("size_bytes")
                        or _size_of(str(page.get("doc_path") or "")),
                        "checksum": page.get("checksum"),
                        "simhash64": page.get("simhash64"),
                        "updated_at": now_iso(),
                    }
                )
                document_store.upsert_document(doc)
            kept_ids.add(registry_id)

        for doc in document_store.list_documents():
            if str(doc.get("id")) in kept_ids or doc.get("status") == "deleted":
                continue
            document_store.upsert_document(
                {
                    **doc,
                    "status": "duplicate",
                    "chunk_count": 0,
                    "error": "Duplicate content was skipped by dedup.",
                    "updated_at": now_iso(),
                }
            )

        _emit(progress_callback, "indexing", 0.82, "Building the search index")
        if chunks:
            index = build_index(chunks)
            index["built_at"] = now_iso()
            save_index(index, Path(str(index["index_path"])))
        else:
            index = _empty_index()
            config.INDEX_JSON.parent.mkdir(parents=True, exist_ok=True)
            save_index(index, config.INDEX_JSON)

        _emit(progress_callback, "embedding", 0.92, "Embedding chunks for semantic search")
        embedded = _rebuild_semantic(chunks)

        _emit(progress_callback, "completed", 1.0, "Index is ready")
        return {
            "pages_loaded": len(pages),
            "pages_kept": len(kept_pages),
            "chunks": len(chunks),
            "embedded_chunks": embedded,
            "index_path": str(index.get("index_path") or config.INDEX_JSON),
            "dedup_report": dedup_report,
        }


def _size_of(relative: str | None) -> int:
    path = _resolve(relative)
    try:
        return path.stat().st_size if path and path.is_file() else 0
    except OSError:
        return 0


def ingest_url(url: str, job_id: str, progress_callback: ProgressCallback | None = None) -> dict[str, Any]:
    """Fetch one URL, register it and rebuild the index."""
    with pipeline_lock:
        _emit(progress_callback, "crawling", 0.05, "Fetching the page")
        job_store.update_job(job_id, status="running", stage="crawling")

        record = crawl_single_url(url)
        raw_rel = str(record["doc_path"])
        raw_path = _resolve(raw_rel)
        if raw_path is None or not raw_path.is_file():
            raise RuntimeError("The page was fetched but could not be saved")

        _emit(progress_callback, "extracting", 0.25, "Extracting readable text")
        job_store.update_job(job_id, stage="extracting", progress=0.25)
        extracted = extract_text(str(raw_path), str(record["url"]))
        title = document_store._decode_escaped(
            str(record.get("title") or extracted.get("title") or record["url"])
        )

        doc_id = document_store.document_id_for_url(str(record["url"]))
        existing = document_store.get_document(doc_id)
        document = {
            "id": doc_id,
            "page_id": str(record["page_id"]),
            "url": str(record["url"]),
            "title": title,
            "raw_path": raw_rel,
            "clean_path": f"data/clean/{record['page_id']}.txt",
            "doc_type": "md",
            "status": "indexing",
            "created_at": existing.get("created_at") if existing else now_iso(),
            "updated_at": now_iso(),
            "fetched_at": record.get("fetched_at"),
            "depth": record.get("depth", 0),
            "etag": record.get("etag"),
            "last_modified": record.get("last_modified"),
            "chunk_count": 0,
            "word_count": len(str(extracted.get("text") or "").split()),
            "size_bytes": _size_of(raw_rel),
            "source": "ingest",
            "error": None,
        }
        document_store.upsert_document(document)

        manifest = _read_manifest()
        manifest = [
            item
            for item in manifest
            if str(item.get("page_id")) != str(record["page_id"])
            and str(item.get("url")) != str(record["url"])
        ]
        manifest.append(record)
        write_jsonl(config.PAGES_JSONL, manifest)

        summary = rebuild_index(progress_callback)
        final_doc = document_store.get_document(doc_id) or document
        chunk_count = int(final_doc.get("chunk_count") or 0)
        message = (
            f"Indexed {chunk_count} chunks from “{title}”."
            if chunk_count
            else "The page was a duplicate; no new chunks were added."
        )
        job = job_store.update_job(
            job_id,
            status="completed",
            stage="completed",
            progress=1.0,
            message=message,
            document_id=doc_id,
            error=None,
        )
        logger.info("Ingested %s into %s chunks", record["url"], chunk_count)
        return {"job": job, "document": final_doc, "summary": summary}


def run_ingest(job_id: str, url: str) -> None:
    """Background-task wrapper that always records a terminal job state."""

    def progress(stage: str, value: float, message: str) -> None:
        try:
            job_store.update_job(job_id, stage=stage, progress=value, message=message)
        except KeyError:
            pass

    try:
        ingest_url(url, job_id, progress)
    except Exception as exc:  # noqa: BLE001 - the job record carries the error
        logger.exception("Ingestion failed for %s", url)
        job_store.update_job(
            job_id,
            status="failed",
            stage="failed",
            progress=1.0,
            message="Ingestion failed.",
            error=str(exc) or exc.__class__.__name__,
        )


def delete_document(document_id: str) -> dict[str, Any]:
    """Remove a document's files/record and rebuild the index."""
    with pipeline_lock:
        document = document_store.get_document(document_id)
        if document is None:
            raise KeyError(document_id)

        page_id = str(document.get("page_id") or "")
        _safe_unlink(str(document.get("raw_path") or ""), config.RAW_DIR)
        _safe_unlink(str(document.get("clean_path") or ""), config.CLEAN_DIR)

        manifest = [
            item
            for item in _read_manifest()
            if str(item.get("page_id")) != page_id
            and str(item.get("url")) != str(document.get("url"))
        ]
        write_jsonl(config.PAGES_JSONL, manifest)

        removed = document_store.delete_document_record(document_id)
        if removed is None:
            raise KeyError(document_id)
        summary = rebuild_index()
        return {
            "deleted_id": document_id,
            "chunks_removed": int(removed.get("chunk_count") or 0),
            "pages_remaining": len(manifest),
            "chunks_rebuilt": int(summary.get("chunks") or 0),
            "index_path": summary.get("index_path"),
        }
