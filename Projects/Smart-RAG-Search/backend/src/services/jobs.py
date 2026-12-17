"""File-backed ingestion job state for progress reporting."""

from __future__ import annotations

import json
import threading
import uuid
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

from src.utils import config
from src.utils.io import atomic_write_json, now_iso

_lock = threading.RLock()



def _atomic_write(path: Path, payload: dict[str, Any]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    tmp = path.with_suffix(path.suffix + ".tmp")
    tmp.write_text(
        json.dumps(payload, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )
    tmp.replace(path)


def _job_path(job_id: str) -> Path:
    # Job ids are generated internally; keep file access inside data/jobs.
    safe = "".join(ch for ch in job_id if ch.isalnum() or ch in {"-", "_"})
    if not safe:
        raise KeyError("Invalid job id")
    return config.JOBS_DIR / f"{safe}.json"


def create_job(url: str) -> dict[str, Any]:
    """Create a queued job and return its initial state."""
    job_id = uuid.uuid4().hex[:12]
    timestamp = now_iso()
    job = {
        "job_id": job_id,
        "url": url,
        "status": "queued",
        "stage": "queued",
        "progress": 0.0,
        "message": "Queued",
        "document_id": None,
        "error": None,
        "created_at": timestamp,
        "updated_at": timestamp,
    }
    with _lock:
        _atomic_write(_job_path(job_id), job)
    return job


def update_job(job_id: str, **fields: Any) -> dict[str, Any]:
    """Merge ``fields`` into a job and persist it."""
    with _lock:
        path = _job_path(job_id)
        if not path.exists():
            raise KeyError(job_id)
        job = json.loads(path.read_text(encoding="utf-8"))
        job.update(fields)
        job["updated_at"] = now_iso()
        _atomic_write(path, job)
        return job


def get_job(job_id: str) -> dict[str, Any]:
    with _lock:
        path = _job_path(job_id)
        if not path.exists():
            raise KeyError(job_id)
        return json.loads(path.read_text(encoding="utf-8"))


def list_jobs(limit: int = 50) -> list[dict[str, Any]]:
    with _lock:
        paths = sorted(
            config.JOBS_DIR.glob("*.json"), key=lambda p: p.stat().st_mtime, reverse=True
        )
        jobs = []
        for path in paths[: max(0, limit)]:
            try:
                jobs.append(json.loads(path.read_text(encoding="utf-8")))
            except (OSError, ValueError):
                continue
        return jobs


def prune_jobs(max_age_seconds: int = 24 * 3600) -> int:
    """Remove old completed/failed jobs. Returns the number removed."""
    removed = 0
    current = datetime.now(timezone.utc)
    with _lock:
        for path in config.JOBS_DIR.glob("*.json"):
            try:
                job = json.loads(path.read_text(encoding="utf-8"))
                updated = datetime.fromisoformat(
                    str(job.get("updated_at", "")).replace("Z", "+00:00")
                )
            except (OSError, ValueError, TypeError):
                continue
            if job.get("status") in {"completed", "failed"} and (
                current - updated
            ).total_seconds() > max_age_seconds:
                path.unlink(missing_ok=True)
                removed += 1
    return removed


