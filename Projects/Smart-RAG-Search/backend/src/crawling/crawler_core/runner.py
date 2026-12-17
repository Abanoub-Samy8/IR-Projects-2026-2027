from __future__ import annotations

import hashlib
import logging
from collections import Counter, deque
from typing import Any

import requests
from bs4 import BeautifulSoup

from src.crawling.distribution import worker_for
from src.crawling.robots import RobotsCache
from src.crawling.urlnorm import hostname, normalize, same_host
from src.utils import config

from .fetch import fetch_url, wait_for_politeness
from .parse import clean_main_content, extract_links
from .storage import now_iso, save_markdown, write_json, write_jsonl

logger = logging.getLogger(__name__)


def crawl(seed: str = config.SEED_URL, max_pages: int = config.MAX_PAGES, max_depth: int = config.MAX_DEPTH) -> list[dict]:
    normalized_seed = normalize(seed)
    if not normalized_seed:
        raise ValueError(f"Invalid seed URL: {seed}")

    raw_dir = config.RAW_DIR
    meta_dir = config.META_DIR
    raw_dir.mkdir(parents=True, exist_ok=True)
    meta_dir.mkdir(parents=True, exist_ok=True)

    seed_host = hostname(normalized_seed)
    robots = RobotsCache(user_agent=config.USER_AGENT, timeout=config.REQUEST_TIMEOUT)
    session = requests.Session()
    session.headers.update({"User-Agent": config.USER_AGENT})

    frontier: deque[tuple[str, int]] = deque([(normalized_seed, 0)])
    seen: set[str] = {normalized_seed}
    records: list[dict[str, Any]] = []
    host_last_fetch: dict[str, float] = {}
    host_counts: Counter[str] = Counter()
    depth_histogram: Counter[str] = Counter()
    errors: Counter[str] = Counter()
    blocked_by_robots = 0
    duplicates_skipped = 0

    while frontier and len(records) < max_pages:
        url, depth = frontier.popleft()
        if depth > max_depth:
            continue
        if not same_host(url, seed_host):
            continue

        host = hostname(url)
        if host_counts[host] >= config.PER_HOST_CAP:
            continue

        if not robots.can_fetch(url, config.USER_AGENT):
            blocked_by_robots += 1
            logger.info("Blocked by robots: %s", url)
            continue

        host_delay = robots.crawl_delay(url, config.USER_AGENT)
        delay = max(config.CRAWL_DELAY, host_delay or 0.0)
        wait_for_politeness(host, host_last_fetch, delay)

        response, fetch_error = fetch_url(session, url, config.REQUEST_TIMEOUT, config.MAX_RETRIES, host, host_last_fetch)
        if response is None:
            errors[fetch_error or "request_error"] += 1
            continue

        status = response.status_code
        if status >= 400:
            errors[str(status)] += 1
            logger.info("HTTP %s for %s", status, url)
            continue

        content_type = response.headers.get("Content-Type", "").lower()
        if "text/html" not in content_type and "text/markdown" not in content_type and "text/plain" not in content_type:
            errors["unsupported_content_type"] += 1
            continue

        final_url = normalize(response.url) or url
        if not same_host(final_url, seed_host):
            continue
        if final_url != url and final_url in seen:
            duplicates_skipped += 1
            continue
        seen.add(final_url)

        if "charset" not in content_type:
            response.encoding = response.apparent_encoding or response.encoding or "utf-8"
        soup = BeautifulSoup(response.text, "html.parser")
        title, body = clean_main_content(soup)
        page_id = f"p{len(records) + 1:03d}"
        doc_path = save_markdown(raw_dir, page_id, final_url, title, body, depth)
        rel_doc_path = doc_path.relative_to(config.PROJECT_ROOT).as_posix()

        record = {
            "page_id": page_id,
            "url": final_url,
            "status": status,
            "fetched_at": now_iso(),
            "doc_path": rel_doc_path,
            "doc_type": "md",
            "depth": depth,
            "etag": response.headers.get("ETag"),
            "last_modified": response.headers.get("Last-Modified"),
            "bytes": len(response.content),
            "title": title,
        }
        records.append(record)
        host_counts[hostname(final_url)] += 1
        depth_histogram[str(depth)] += 1

        if depth < max_depth:
            for link in extract_links(soup, final_url):
                if not same_host(link, seed_host):
                    continue
                if link in seen:
                    duplicates_skipped += 1
                    continue
                seen.add(link)
                frontier.append((link, depth + 1))

    write_jsonl(config.PAGES_JSONL, records)

    worker_distribution: dict[str, list[str]] = {str(i): [] for i in range(config.WORKERS_K)}
    host_worker_map: dict[str, int] = {}
    for host in sorted({hostname(r["url"]) for r in records} | {seed_host}):
        if not host:
            continue
        worker = worker_for(host, config.WORKERS_K)
        host_worker_map[host] = worker
        worker_distribution[str(worker)].append(host)

    report = {
        "seed": normalized_seed,
        "seed_host": seed_host,
        "max_pages": max_pages,
        "max_depth": max_depth,
        "pages_fetched": len(records),
        "blocked_by_robots": blocked_by_robots,
        "errors": dict(errors),
        "depth_histogram": dict(sorted(depth_histogram.items(), key=lambda x: int(x[0]))),
        "worker_distribution": worker_distribution,
        "host_worker_map": host_worker_map,
        "duplicates_skipped": duplicates_skipped,
        "frontier_remaining": len(frontier),
        "generated_at": now_iso(),
    }
    write_json(config.CRAWL_REPORT_JSON, report)

    logger.info("Crawl complete: %s pages fetched", len(records))
    return records


def crawl_single_url(url: str, page_id: str | None = None) -> dict[str, Any]:
    """Fetch exactly one URL without overwriting the crawl manifest.

    The CLI crawler numbers pages sequentially and rewrites ``pages.jsonl`` on
    every run, which makes it unsafe for adding one document at a time from the
    app. This function produces the same crawl record with a stable, URL-derived
    id; the ingestion service merges it into the manifest itself.
    """
    normalized = normalize(url)
    if not normalized:
        raise ValueError(f"Invalid URL: {url}")

    seed_host = hostname(normalized)
    robots = RobotsCache(user_agent=config.USER_AGENT, timeout=config.REQUEST_TIMEOUT)
    if not robots.can_fetch(normalized, config.USER_AGENT):
        raise PermissionError(f"robots.txt does not allow fetching {normalized}")

    delay = robots.crawl_delay(normalized, config.USER_AGENT)
    host_last_fetch: dict[str, float] = {}
    wait_for_politeness(seed_host, host_last_fetch, max(config.CRAWL_DELAY, delay or 0.0))

    session = requests.Session()
    session.headers.update({"User-Agent": config.USER_AGENT})
    response, fetch_error = fetch_url(
        session,
        normalized,
        config.REQUEST_TIMEOUT,
        config.MAX_RETRIES,
        seed_host,
        host_last_fetch,
    )
    if response is None:
        raise RuntimeError(f"Could not fetch the URL ({fetch_error or 'request_error'})")
    if response.status_code >= 400:
        raise RuntimeError(f"Page returned HTTP {response.status_code}")

    content_type = response.headers.get("Content-Type", "").lower()
    if not any(
        kind in content_type
        for kind in ("text/html", "text/markdown", "text/plain")
    ):
        raise RuntimeError(f"Unsupported content type: {content_type or 'unknown'}")

    final_url = normalize(response.url) or normalized
    if not same_host(final_url, seed_host):
        raise RuntimeError("The URL redirected to a different host")

    if "charset" not in content_type:
        response.encoding = response.apparent_encoding or response.encoding or "utf-8"
    soup = BeautifulSoup(response.text, "html.parser")
    title, body = clean_main_content(soup)

    stable_id = hashlib.sha256(final_url.encode("utf-8")).hexdigest()[:12]
    page_id = page_id or f"d{stable_id}"
    config.RAW_DIR.mkdir(parents=True, exist_ok=True)
    doc_path = save_markdown(config.RAW_DIR, page_id, final_url, title, body, 0)

    return {
        "page_id": page_id,
        "url": final_url,
        "status": response.status_code,
        "fetched_at": now_iso(),
        "doc_path": doc_path.relative_to(config.PROJECT_ROOT).as_posix(),
        "doc_type": "md",
        "depth": 0,
        "etag": response.headers.get("ETag"),
        "last_modified": response.headers.get("Last-Modified"),
        "bytes": len(response.content),
        "title": title,
    }
