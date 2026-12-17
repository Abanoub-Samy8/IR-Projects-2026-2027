"""BFS crawler with robots, politeness and hard limits. Owner: Sara Ahmed.

Study before coding:
  - Section4.ipynb - Section 04: the small request/link-extraction loop.
  - Assignment 03 - Web Crawling (Part 1): host-distribution rule.

Contract: crawl(seed, max_pages, max_depth) -> list[CrawlRecord].
CrawlRecord = {"page_id", "url", "status", "fetched_at", "doc_path",
               "doc_type", "depth", "etag", "last_modified"}.
Sara saves each fetched document as .docx or .md in data/raw/ (not HTML).
"""

from __future__ import annotations

import argparse
import json
import logging

from src.utils import config
from .crawler_core.runner import crawl, crawl_single_url
from .crawler_core.parse import clean_main_content as _clean_main_content, extract_links as _extract_links
from .crawler_core.storage import save_markdown as _save_markdown, write_jsonl as _write_jsonl, write_json as _write_json, now_iso as _now_iso

__all__ = ["crawl", "crawl_single_url", "main"]


def main() -> None:
    parser = argparse.ArgumentParser(description="Crawl a seed URL into data/raw and data/meta.")
    parser.add_argument("--seed", default=config.SEED_URL)
    parser.add_argument("--max-pages", type=int, default=config.MAX_PAGES)
    parser.add_argument("--max-depth", type=int, default=config.MAX_DEPTH)
    parser.add_argument("--verbose", action="store_true")
    args = parser.parse_args()

    logging.basicConfig(
        level=logging.INFO if args.verbose else logging.WARNING,
        format="%(levelname)s %(name)s: %(message)s",
    )
    records = crawl(seed=args.seed, max_pages=args.max_pages, max_depth=args.max_depth)
    print(json.dumps({"pages_fetched": len(records), "pages_jsonl": str(config.PAGES_JSONL)}, indent=2))


if __name__ == "__main__":
    main()
