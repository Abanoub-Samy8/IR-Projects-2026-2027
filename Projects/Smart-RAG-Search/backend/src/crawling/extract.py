"""Document -> clean text with noise removal. Owner: Hazem Shreif.

Study before coding:
  - Section4.ipynb - Section 04: formDocument(); keep its idea, not its bug
    (it keeps footer text). Sara's input is .docx or .md, not HTML.
Contract: extract_text(document, url) -> {"title", "text", "section"}.
"""

from __future__ import annotations

import re
from pathlib import Path


_FRONT_MATTER_RE = re.compile(r"^---\n(.*?)\n---\n?", re.DOTALL)
_NAV_FOOTER_RE = re.compile(r"^(navigation|footer|menu|sidebar)\s*:.*$", re.IGNORECASE)


def _read_document(document: str) -> tuple[str, str | None]:
    """Return (text, source_path). Supports file path or raw text."""
    path = Path(document)
    if len(document) < 500 and path.exists() and path.is_file():
        suffix = path.suffix.lower()
        if suffix == ".docx":
            try:
                import docx  # type: ignore

                doc = docx.Document(str(path))
                return "\n".join(p.text for p in doc.paragraphs), str(path)
            except Exception:
                # Fallback: unreadable docx without dependency
                return "", str(path)
        return path.read_text(encoding="utf-8", errors="ignore"), str(path)
    return document, None


def _parse_front_matter(text: str) -> tuple[dict[str, str], str]:
    m = _FRONT_MATTER_RE.match(text)
    if not m:
        return {}, text
    meta: dict[str, str] = {}
    for line in m.group(1).splitlines():
        if ":" not in line:
            continue
        k, v = line.split(":", 1)
        meta[k.strip()] = v.strip().strip('"')
    return meta, text[m.end():]


def _clean_lines(text: str) -> list[str]:
    lines: list[str] = []
    for raw in text.splitlines():
        line = raw.strip()
        if not line:
            if lines and lines[-1] != "":
                lines.append("")
            continue
        if _NAV_FOOTER_RE.match(line):
            continue
        # Common boilerplate markers seen in test dataset/crawled pages.
        lower = line.lower()
        if lower.startswith("copyright ") or lower.startswith("Â©"):
            continue
        if "all rights reserved" in lower:
            continue
        lines.append(line)
    # Trim leading/trailing blank lines
    while lines and lines[-1] == "":
        lines.pop()
    while lines and lines[0] == "":
        lines.pop(0)
    return lines


def extract_text(document: str, url: str) -> dict:
    """Read a saved .docx/.md document, drop headers/nav/footers, keep headings."""
    raw, _ = _read_document(document)
    meta, body = _parse_front_matter(raw)
    lines = _clean_lines(body)

    title = meta.get("title", "")
    if not title:
        for line in lines:
            if line.startswith("#"):
                title = line.lstrip("#").strip()
                break
    if not title:
        title = url or "Untitled"

    # Section: first h2/h3 or meta section or title.
    section = meta.get("section", "")
    if not section:
        for line in lines:
            if line.startswith("##"):
                section = line.lstrip("#").strip()
                break
    if not section:
        section = title

    clean_text = "\n".join(lines).strip()
    return {"title": title, "text": clean_text, "section": section}
