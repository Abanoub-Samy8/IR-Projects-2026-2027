from __future__ import annotations

import json
from pathlib import Path

from src.utils.io import now_iso, write_json, write_jsonl


def save_markdown(raw_dir: Path, page_id: str, url: str, title: str, body: str, depth: int) -> Path:
    """Persist a crawled page as markdown with YAML-like front matter."""
    raw_dir.mkdir(parents=True, exist_ok=True)
    path = raw_dir / f"{page_id}.md"
    front_matter = (
        "---\n"
        f"page_id: {page_id}\n"
        f"url: {json.dumps(url)}\n"
        f"title: {json.dumps(title)}\n"
        f"depth: {depth}\n"
        f"fetched_at: {now_iso()}\n"
        "---\n\n"
    )
    path.write_text(front_matter + body, encoding="utf-8")
    return path
