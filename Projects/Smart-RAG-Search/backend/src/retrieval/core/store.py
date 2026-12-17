"""Index loading for retrieval."""

from __future__ import annotations

import json
from pathlib import Path

from src.utils import config


def load_index(index_path=None) -> dict:
    path = Path(index_path) if index_path else config.INDEX_DIR / "index.json"
    if not path.exists():
        raise FileNotFoundError(f"Index file not found: {path}. Run `python app.py build` first.")
    return json.loads(path.read_text(encoding="utf-8"))
