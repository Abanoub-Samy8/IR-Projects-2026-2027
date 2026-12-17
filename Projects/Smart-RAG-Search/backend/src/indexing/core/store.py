"""Index persistence."""

from __future__ import annotations

import json
from pathlib import Path
from typing import Any

from src.utils.io import atomic_write_json


def save_index(index: dict[str, Any], path: Path) -> None:
    # Human-readable (indented) and atomic so a reader never sees a half write.
    atomic_write_json(path, index)


def load_index(path: Path) -> dict[str, Any]:
    return json.loads(path.read_text(encoding="utf-8"))
