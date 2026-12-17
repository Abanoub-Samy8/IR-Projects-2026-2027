"""The single analyzer used on BOTH documents and queries. Owner: Mohammed Ashraf.

Study before coding:
  - formTokens() and formStems() in Section4.ipynb - Section 04.
  - Section2.ipynb - Section 02 (tokenization / stop words).
  - section_assignment01_tokenization.ipynb - Section Assignment 01.
  - Section3.ipynb - Section 03 (stemming).

Order is fixed: tokenize -> lowercase -> stopwords -> stem.
Bassant imports this one function in both the indexer and the searcher.
"""

from __future__ import annotations

import re

from src.utils import config

from .core.pipeline import preprocess

__all__ = ["preprocess", "chunk"]


def _split_sections(text: str) -> list[tuple[str, str]]:
    """Split markdown-ish text into (section, section_text) blocks."""
    lines = text.splitlines()
    sections: list[tuple[str, list[str]]] = []
    current = "Document"
    buf: list[str] = []
    for line in lines:
        heading = re.match(r"^(#{1,6})\s+(.*\S)\s*$", line)
        if heading:
            if buf:
                sections.append((current, buf))
                buf = []
            current = heading.group(2).strip()
            continue
        buf.append(line)
    if buf:
        sections.append((current, buf))
    if not sections:
        return [("Document", text)]
    return [(sec, "\n".join(b).strip()) for sec, b in sections if "\n".join(b).strip()]


def chunk(
    text: str,
    title: str,
    url: str,
    page_id: str | None = None,
    chunk_words: int = config.CHUNK_WORDS,
    overlap: int = config.CHUNK_OVERLAP,
) -> list[dict]:
    """Split clean text into 150-250 word chunks with ~30 word overlap.

    Chunk = {chunk_id, page_id, url, title, section, text}.
    Owner: Bassant Yousry; kept here because it reuses the analyzer.
    """
    chunk_words = max(50, int(chunk_words))
    overlap = max(0, min(int(overlap), chunk_words - 1))
    step = max(1, chunk_words - overlap)

    chunks: list[dict] = []
    idx = 1
    for section, section_text in _split_sections(text):
        words = section_text.split()
        if not words:
            continue
        start = 0
        while start < len(words):
            window = words[start:start + chunk_words]
            if not window:
                break
            chunk_text = " ".join(window).strip()
            if chunk_text:
                chunks.append({
                    "chunk_id": f"{page_id or 'page'}-c{idx:03d}",
                    "page_id": page_id,
                    "url": url,
                    "title": title,
                    "section": section,
                    "text": chunk_text,
                })
                idx += 1
            if start + chunk_words >= len(words):
                break
            start += step
    return chunks
