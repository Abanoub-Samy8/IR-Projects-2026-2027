"""URL canonicalisation. Owner: Sara Ahmed.

Study before coding:
  - Section4.ipynb — Section 04: extracting links from a fetched page.
Keep only document targets (.docx / .md); skip PDFs, images and archives.
"""

from __future__ import annotations

from pathlib import PurePosixPath
from urllib.parse import urljoin, urlsplit, urlunsplit

# Crawlable web pages we can fetch and convert to .md/.docx.
ALLOWED_PAGE_EXTENSIONS = {"", ".html", ".htm", ".md", ".docx"}
SKIP_EXTENSIONS = {
    ".7z",
    ".avi",
    ".css",
    ".csv",
    ".doc",
    ".gif",
    ".gz",
    ".ico",
    ".jpeg",
    ".jpg",
    ".js",
    ".json",
    ".m4a",
    ".mov",
    ".mp3",
    ".mp4",
    ".pdf",
    ".png",
    ".ppt",
    ".pptx",
    ".rar",
    ".rss",
    ".svg",
    ".tar",
    ".webm",
    ".webp",
    ".xls",
    ".xlsx",
    ".xml",
    ".zip",
}
SKIP_SCHEMES = {"data", "ftp", "javascript", "mailto", "tel"}


def _normalize_path(path: str) -> str:
    raw = path or "/"
    # PurePosixPath normalizes dot segments; we keep a leading slash.
    normalized = PurePosixPath(raw).as_posix()
    if not normalized.startswith("/"):
        normalized = "/" + normalized
    if normalized != "/" and raw.endswith("/") and not normalized.endswith("/"):
        normalized += "/"
    return normalized


def hostname(url: str) -> str:
    """Return the normalized hostname for ``url`` or an empty string."""
    try:
        return (urlsplit(url).hostname or "").lower().strip(".")
    except ValueError:
        return ""


def normalize(url: str, base: str | None = None) -> str | None:
    """Resolve and canonicalize a URL for crawling.

    Returns ``None`` for URLs that should be skipped. Allowed crawl targets are
    http/https pages or direct .md/.docx documents; binaries/assets are skipped.
    """
    if not url:
        return None

    candidate = url.strip()
    if not candidate:
        return None

    try:
        joined = urljoin(base or "", candidate)
        parts = urlsplit(joined)
    except ValueError:
        return None

    scheme = parts.scheme.lower()
    if scheme in SKIP_SCHEMES:
        return None
    if scheme not in {"http", "https"}:
        return None

    host = (parts.hostname or "").lower().strip(".")
    if not host:
        return None

    try:
        port = parts.port
    except ValueError:
        return None
    default_port = (scheme == "http" and port == 80) or (scheme == "https" and port == 443)
    netloc = host if port is None or default_port else f"{host}:{port}"

    path = _normalize_path(parts.path)
    ext = PurePosixPath(path).suffix.lower()
    if ext in SKIP_EXTENSIONS:
        return None
    if ext not in ALLOWED_PAGE_EXTENSIONS:
        return None

    # Fragments are not separate documents; query is kept because it can identify content.
    query = parts.query
    return urlunsplit((scheme, netloc, path, query, ""))


def same_host(url: str, seed_host: str) -> bool:
    """True when ``url`` stays on ``seed_host``."""
    url_host = hostname(url)
    target_host = hostname(seed_host) or seed_host.lower().strip(".")
    return bool(url_host) and url_host == target_host
