"""Helpers for turning chunks into indexable documents."""

from __future__ import annotations


def chunk_text(chunk: dict) -> str:
    """Build searchable text from chunk fields."""
    parts = [chunk.get("title", ""), chunk.get("section", ""), chunk.get("text", "")]
    return "\n".join(p for p in parts if p)
